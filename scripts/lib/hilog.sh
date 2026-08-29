#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/hilog.sh — hilog 操作（抓取/清空/等待完成）
#
# 重构后对外仅剩 ArkTS 测试套件（Cangjie 套件已随 ArkTS-only 重构移除）。
# 故完成标记、PASS 计数、启动信号门控均只认 [TS]。
# ───────────────────────────────────────────────────────────────────

# 清空 hilog 缓冲区
clear_hilog() {
    hdc_cmd shell hilog -r 2>/dev/null || true
    sleep 1
}

# 抓取当前 hilog 快照（按 tag 过滤），返回字符串
snapshot_hilog_tag() {
    hdc_cmd shell "hilog -T ${TAG_FILTER} -x" 2>/dev/null || echo ""
}

# 按 tag 抓取 hilog 到文件（测试结果，供 analyze）
# 参数: $1 = 输出文件路径
capture_hilog_tag() {
    hdc_cmd shell "hilog -T ${TAG_FILTER} -x" > "$1" 2>/dev/null || true
}

# 抓取全量 hilog（崩溃分析备用，不限 tag）
# 参数: $1 = 输出文件路径
capture_hilog_raw() {
    hdc_cmd shell "hilog -x" > "$1" 2>/dev/null || true
}

# 统计快照中 [TS][PASS] 总数（单调递增，判活用）
count_pass_marks() {
    local snap="$1"
    echo "$snap" | grep -cE '\[TS\]\[PASS\]'
}

# 等待测试完成标记
# 参数: $1 = 最大等待秒数; $2 = 轮询间隔(默认2); $3 = 目标套件(保留兼容，仅 ts 有效)
# 全局输出: ARTS_DONE（"true"/"false"）；CJ_DONE 保留为 "true" 仅供旧调用方兼容
# 返回: 0=正常完成, 1=检测到 crash, 2=超时, 3=挂起(PASS计数停滞)
# ★ 完成判定: 等 ARTS_MARKER 出现即 return 0
# ★ 退出条件优先级: 目标完成标记 > crash签名 > faultlog新增 > 挂起 > 超时
# ★ 挂起判活: hilog -x 抓累积快照，含上一轮残留 PASS（hilog -r 清不净），
#   故不能凭"PASS 出现"判启动。本轮测试启动信号 = 快照含本轮 PAGE 启动行
#   ([TS][PAGE] 开始执行) —— 只有该信号出现后才开始 PASS 停滞计数。
#   测试正常推进时 [TS][PASS] 单调递增；启动后连续 STALL_ROUNDS 轮零增长且未完成
#   → 测试线程被系统冻结，返回 3 触发上层 force-stop + 重试。
#   冷启动期（应用加载 .so / ArkUI 初始化，真机可达 20s+）不计 stall。
wait_completion() {
    local max_wait="${1:-60}" interval="${2:-2}" target="${3:-}"
    local elapsed=0 snap cur_pass last_pass=-1 stall=0
    local test_started=false
    local stall_threshold=3  # 连续 3 轮(约 6-10s)无增长 → 挂起
    ARTS_DONE="false"; CJ_DONE="true"  # CJ 已废弃，恒 true 兼容旧调用方

    while [ $elapsed -lt $max_wait ]; do
        sleep $interval
        elapsed=$((elapsed + interval))
        snap=$(snapshot_hilog_tag)

        # 1. crash 签名 → 立即返回（优先于完成标记，崩溃更关键）
        if echo "$snap" | grep -qE "$CRASH_SIG"; then
            log "  ✗ hilog 检测到崩溃签名 (${elapsed}s)"
            return 1
        fi

        # 2. ArkTS 完成标记
        if [ "$ARTS_DONE" == "false" ] && echo "$snap" | grep -q "$ARTS_MARKER"; then
            ARTS_DONE="true"
            log "  ✓ ArkTS测试完成 (${elapsed}s)"
            return 0
        fi

        # 3. faultlog 新增（对比快照）→ 视为 crash
        if new_faultlog_exists; then
            log "  ✗ 检测到新增 faultlog (${elapsed}s)"
            return 1
        fi

        # 4. 本轮测试启动信号门控：检测到 PAGE 启动行才认为本轮测试已开始
        #    （排除上一轮残留 PASS 的干扰）
        if [ "$test_started" == "false" ] && echo "$snap" | grep -qE '\[TS\]\[PAGE\] 开始执行'; then
            test_started=true
            last_pass=$(count_pass_marks "$snap")
            log "  ♥ 测试已启动 (PASS=${last_pass} @${elapsed}s)"
        fi

        # 5. PASS 计数停滞判活（仅当本轮测试已启动）
        if [ "$test_started" == "true" ]; then
            cur_pass=$(count_pass_marks "$snap")
            if [ "$cur_pass" -gt "$last_pass" ]; then
                last_pass=$cur_pass
                stall=0
            else
                stall=$((stall + 1))
                if [ $stall -ge $stall_threshold ]; then
                    log "  ⚠ PASS 计数停滞 ${stall} 轮 (PASS=${cur_pass})，判定测试挂起（系统冻结）"
                    return 3
                fi
            fi
        fi
    done
    log "  ⚠ 超时 (${max_wait}s) 未检测到完成标记"
    return 2
}

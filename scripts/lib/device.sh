#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/device.sh — 设备操作（部署/启动/沙箱清理）
# ───────────────────────────────────────────────────────────────────

# 检查设备连接，无设备则 die；成功时回显首个设备
check_device() {
    [ -f "$HDC_EXE" ] || die "hdc.exe 不存在: $HDC_EXE"
    local targets
    # hdc list targets 无设备时输出 "[Empty]"，需过滤
    targets=$(hdc_cmd list targets 2>/dev/null | grep -v '^$' | grep -v '^\[Empty\]' || true)
    [ -n "$targets" ] || die "无设备连接，请启动模拟器或连接真机"
    echo "$(echo "$targets" | head -1)"
}

# 清理应用沙箱内测试残留目录
# 说明：bm uninstall 会清沙箱，但兜底卸载失败/不卸载重装场景
clean_sandbox() {
    log "清理应用沙箱测试残留目录..."
    local dir
    for dir in $SANDBOX_TEST_DIRS; do
        # 应用沙箱逻辑路径在 hdc shell 里可直接访问（沙箱重定向）
        hdc_cmd shell "rm -rf ${dir}" 2>/dev/null || true
    done
    log "  沙箱清理完成"
}

# 部署 HAP：卸载旧版 → 安装新版
# 参数: $1 = HAP 路径; $2 = 是否跳过卸载（"no-uninstall" 则跳过）
deploy_hap() {
    local hap="$1" skip_uninstall="${2:-}"
    [ -f "$hap" ] || die "HAP 不存在: $hap"
    if [ "$skip_uninstall" != "no-uninstall" ]; then
        log "卸载旧版本..."
        hdc_cmd shell bm uninstall -n "$BUNDLE_NAME" 2>/dev/null || true
        sleep 1
    fi
    log "安装 HAP..."
    local hap_win
    hap_win=$(cygpath -w "$hap" 2>/dev/null || echo "$hap")
    local out
    out=$(hdc_cmd install -r "$hap_win" 2>&1 || true)
    echo "$out" | tee -a "$DEPLOY_LOG"
    if echo "$out" | grep -qi "fail\|error"; then
        die "HAP 安装失败: $out"
    fi
    log "部署完成"
    hdc_cmd shell "mkdir -p /data/local/tmp" 2>/dev/null || true
}

# 停止应用 Ability（force-stop）
stop_app() {
    log "停止 ${BUNDLE_NAME}/${ABILITY_NAME}..."
    hdc_cmd shell aa force-stop "${BUNDLE_NAME}" 2>/dev/null || true
    sleep 1
}

# 启动应用 Ability（仅拉起主页 Index），返回 PID 并写入 pid.txt
# 说明：不预埋 want 参数。测试目标路由改由脚本侧 uitest 点按钮完成
#       （见 lib/uitest.sh uitest_drive_test），代码侧 aboutToAppear 全空。
# 参数: 无（保留 $1 占位以兼容旧调用，已忽略）
# 注意：内部 log 走 stderr，stdout 只留最终 PID，供 $(start_app) 干净捕获。
start_app() {
    log "启动 ${BUNDLE_NAME}/${ABILITY_NAME}..." >&2
    # aa start 输出写日志但不灌进本函数 stdout（避免 $(start_app) 捕获多行）
    hdc_cmd shell aa start -a "${ABILITY_NAME}" -b "${BUNDLE_NAME}" >> "$DEPLOY_LOG" 2>&1 || true
    sleep 2
    local pid
    pid=$(hdc_cmd shell "ps -ef" 2>/dev/null | grep "$BUNDLE_NAME" | grep -v grep | head -1 | awk '{print $2}' || echo "")
    echo "${pid:-}" > "$PID_FILE"
    log "应用 PID: ${pid:-未检测到}" >&2
    echo "$pid"
}

# 检查进程是否存活（仅供日志参考，不参与退出码判定）
# 参数: $1 = PID; 返回: 0=存活, 1=已退出/无 PID
is_app_alive() {
    local pid="$1"
    [ -n "$pid" ] || return 1
    hdc_cmd shell "ps -p $pid" 2>/dev/null | grep -q "$pid"
}

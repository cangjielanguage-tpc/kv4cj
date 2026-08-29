#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/uitest.sh — 设备 UI 模拟操作（dumpLayout 定位 + uiInput 点击）
#
# 用途：脚本端模拟"用户点按钮"，驱动测试页自动开始测试，
#       替代代码侧预埋启动参数路由的方案（代码侧 aboutToAppear 全空）。
#
# 依赖: hdc_cmd / log（由 log.sh 提供）
# 全局: LOGS_DEPLOY_DIR / BUNDLE_NAME（由 env.sh 提供）
#
# 机制:
#   1. uitest dumpLayout → JSON 布局树（设备 /data/local/tmp/layout.json）
#   2. 本地 cat 拉取，按 text + clickable:"true" 定位节点
#   3. 解析 bounds "[x1,y1][x2,y2]" → 算中心点
#   4. uitest uiInput click <cx> <cy> 模拟点击
#
# 布局格式说明:
#   单行 JSON，节点结构 {"attributes":{...},"children":[...]}
#   attributes 内值全为字符串/数字（无嵌套对象），
#   故 "attributes":\{[^}]*\} 可干净切出每个节点的属性块。
# ───────────────────────────────────────────────────────────────────

UITEST_LAYOUT_REMOTE="/data/local/tmp/layout.json"
UITEST_LAYOUT_LOCAL="${LOGS_DEPLOY_DIR}/layout.json"

# dumpLayout 到本地文件（每次覆盖）
# 参数: $1 = 可选 bundleName（传给 -b 过滤目标窗口）
# 返回: 0=成功且非空; 1=失败/空
uitest_dump_layout() {
    local bnd="${1:-}"
    local remote="$UITEST_LAYOUT_REMOTE"
    if [ -n "$bnd" ]; then
        hdc_cmd shell "uitest dumpLayout -p '$remote' -b '$bnd'" >/dev/null 2>&1 || true
    else
        hdc_cmd shell "uitest dumpLayout -p '$remote'" >/dev/null 2>&1 || true
    fi
    # 直接 cat 拉取（hdc file recv 的本地路径在 cygwin 下解析易错）
    hdc_cmd shell "cat '$remote'" > "$UITEST_LAYOUT_LOCAL" 2>/dev/null || true
    local sz
    sz=$(wc -c < "$UITEST_LAYOUT_LOCAL" 2>/dev/null || echo 0)
    if [ "${sz:-0}" -lt 100 ]; then
        log "  ⚠ dumpLayout 为空或失败 (size=${sz})"
        return 1
    fi
    return 0
}

# 按按钮文字定位并点击中心点
# 参数: $1 = 按钮文字（精确匹配 text 字段）
#       $2 = 可选 bundleName（dumpLayout 过滤）
# 返回: 0=点击成功; 1=未找到/解析失败
uitest_click_by_text() {
    local target_text="$1" bnd="${2:-}"
    if ! uitest_dump_layout "$bnd"; then
        return 1
    fi

    # 切出所有 attributes 块，逐块匹配 text + clickable:true
    local seg found=""
    while IFS= read -r seg; do
        local txt clk b
        txt=$(printf '%s' "$seg" | grep -oE '"text":"[^"]*"' | head -1 \
              | sed 's/"text":"//;s/"$//')
        clk=$(printf '%s' "$seg" | grep -oE '"clickable":"[^"]*"' | head -1 \
              | sed 's/"clickable":"//;s/"$//')
        b=$(printf '%s' "$seg" | grep -oE '"bounds":"\[[0-9,]+\]\[[0-9,]+\]"' | head -1 \
            | sed 's/"bounds":"//;s/"$//')
        if [ "$txt" = "$target_text" ] && [ "$clk" = "true" ] && [ -n "$b" ]; then
            found="$b"
            break
        fi
    done < <(grep -oE '"attributes":\{[^}]*\}' "$UITEST_LAYOUT_LOCAL" 2>/dev/null)

    if [ -z "$found" ]; then
        log "  ⚠ 未找到可点击按钮: ${target_text}"
        return 1
    fi

    # 解析 bounds "[x1,y1][x2,y2]" → 中心点
    local x1 y1 x2 y2 cx cy
    if ! [[ "$found" =~ \[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\] ]]; then
        log "  ⚠ bounds 解析失败: ${found}"
        return 1
    fi
    x1=${BASH_REMATCH[1]}; y1=${BASH_REMATCH[2]}
    x2=${BASH_REMATCH[3]}; y2=${BASH_REMATCH[4]}
    cx=$(( (x1 + x2) / 2 ))
    cy=$(( (y1 + y2) / 2 ))
    log "  ⊙ 点击「${target_text}」 @ (${cx},${cy})  bounds=${found}"
    hdc_cmd shell "uitest uiInput click ${cx} ${cy}" >/dev/null 2>&1 || true
    return 0
}

# 等待某按钮文字出现在布局里（轮询 dumpLayout）
# 参数: $1 = 按钮文字; $2 = 最大等待秒(默认 15); $3 = 轮询间隔(默认 1)
# 返回: 0=出现; 1=超时
uitest_wait_for_text() {
    local target_text="$1" max_wait="${2:-15}" interval="${3:-1}"
    local elapsed=0
    while [ $elapsed -lt $max_wait ]; do
        if uitest_dump_layout "$BUNDLE_NAME"; then
            if grep -q "\"text\":\"${target_text}\"" "$UITEST_LAYOUT_LOCAL" 2>/dev/null; then
                log "  ✓ 页面元素就绪: ${target_text} (${elapsed}s)"
                return 0
            fi
        fi
        sleep "$interval"
        elapsed=$((elapsed + interval))
    done
    log "  ⚠ 等待页面元素超时: ${target_text} (${max_wait}s)"
    return 1
}

# 驱动测试自动启动：Index → 点入口按钮 → 测试页 → 点"开始测试"
# 重构后 Index 仅剩 ArkTS 入口按钮，目标参数保留兼容但只认 ts。
# 参数: $1 = 目标（仅 ts 有效，其他值也走 ArkTS 路径）
# 返回: 0=已触发测试; 1=导航失败
uitest_drive_test() {
    local target="$1"
    local entry_btn="ArkTS API 测试"
    case "$target" in
        ts|""|cj) ;;  # cj 已废弃，兼容旧调用方，统一走 ArkTS
        *) log "  ⚠ 未知测试目标: ${target}，按 ArkTS 处理" ;;
    esac
    log "  UI 驱动: 等待主页就绪..."
    # 真机冷启动加载 .so + ArkUI 初始化较慢，给足等待
    if ! uitest_wait_for_text "$entry_btn" 30 2; then
        return 1
    fi
    uitest_click_by_text "$entry_btn" "$BUNDLE_NAME" || return 1
    log "  UI 驱动: 等待测试页就绪..."
    if ! uitest_wait_for_text "开始测试" 20 2; then
        return 1
    fi
    uitest_click_by_text "开始测试" "$BUNDLE_NAME" || return 1
    log "  UI 驱动: 测试已触发"
    return 0
}

# 返回主页 Index：用 pagePath 判断是否在 Index（勿用按钮文字——
# ArktsTest 页标题 "ArkTS API 测试" 与主页入口按钮同名，会误判）。
# 不在 Index 则用系统返回键（keyEvent 2 = Back）逐次回退，直到 pagePath=pages/Index。
# 说明：测试页"‹ 返回"用 Text+onClick，uitest 坐标点击不稳定；
#       系统返回键更可靠，且在 Index 上 Back 会直接退出 ability（故需 pagePath 探测）。
# 参数: $1 = 最大等待秒(默认 20)
# 返回: 0=已到主页; 1=超时
uitest_back_to_index() {
    local max_wait="${1:-20}" interval=2
    local elapsed=0
    # 用 pagePath 判断（主页=pages/Index）
    if uitest_dump_layout "$BUNDLE_NAME"; then
        if grep -q '"pagePath":"pages/Index"' "$UITEST_LAYOUT_LOCAL" 2>/dev/null; then
            log "  ✓ 已在主页 Index"
            return 0
        fi
    fi
    log "  UI 驱动: 返回主页..."
    while [ $elapsed -lt $max_wait ]; do
        # 系统返回键（Back），真机/模拟器通用
        hdc_cmd shell "uitest uiInput keyEvent 2" >/dev/null 2>&1 || true
        sleep "$interval"
        elapsed=$((elapsed + interval))
        if uitest_dump_layout "$BUNDLE_NAME"; then
            if grep -q '"pagePath":"pages/Index"' "$UITEST_LAYOUT_LOCAL" 2>/dev/null; then
                log "  ✓ 已返回主页 Index (${elapsed}s)"
                return 0
            fi
        fi
    done
    log "  ⚠ 返回主页超时 (${max_wait}s)"
    return 1
}

# 注：uitest_drive_both（同进程顺序跑 cj→ts 复现状态污染）已随 Cangjie 套件移除废弃。
# 重构后仅 ArkTS 单套件，不再需要跨阶段顺序驱动。

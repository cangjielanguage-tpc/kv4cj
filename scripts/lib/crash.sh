#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/crash.sh — crash 诊断（归 deploy 步）
# 检测 hilog 崩溃签名 → 下载 faultlog → 解析崩溃栈 → 生成 crash_report.md
# ★ 增强：额外抓全量 hilog 到 hilog_full.txt（不限 MMKV_TEST tag），便于定位
# ───────────────────────────────────────────────────────────────────

# 检测 hilog 是否含崩溃签名
# 参数: $1 = hilog 文件路径; 返回: 0=检测到 crash, 1=无
detect_crash_signature() {
    local f="$1"
    [ -f "$f" ] || return 1
    grep -qE "$CRASH_SIG" "$f" 2>/dev/null && return 0 || return 1
}

# 从 faultlog 提取关键信息
# 参数: $1 = faultlog 文件路径
# 输出全局: CRASH_REASON / CRASH_MSG / CRASH_STACK / CRASH_TIME
parse_faultlog() {
    local f="$1"
    CRASH_REASON=""; CRASH_MSG=""; CRASH_STACK=""; CRASH_TIME=""
    [ -f "$f" ] || return 1
    CRASH_REASON=$(grep "^Reason:" "$f" | head -1)
    CRASH_TIME=$(grep "^Timestamp:" "$f" | head -1)
    CRASH_MSG=$(grep "^LastFatalMessage:" "$f" | head -1)
    # 崩溃栈顶 6 帧（#00 ~ #05）
    CRASH_STACK=$(grep "^#0[0-5] pc" "$f" | head -6)
}

# 生成 crash_report.md（deploy 步崩溃时调用）
# 全局依赖: CRASH_REASON/CRASH_MSG/CRASH_STACK + FAULTLOG_FILE + HILOG_FULL_FILE
generate_crash_report() {
    cat > "$CRASH_REPORT" << EOF
# Crash 诊断报告（deploy 步当场生成）
- 时间: $(now)
- Bundle: ${BUNDLE_NAME}
${CRASH_TIME:+- ${CRASH_TIME}}
${CRASH_REASON:+- ${CRASH_REASON}}
${CRASH_MSG:+- ${CRASH_MSG}}

## 崩溃栈（顶部 6 帧）
\`\`\`
${CRASH_STACK:-（未解析到栈帧，见 faultlog 全文）}
\`\`\`

## faultlog 全文
见 ${FAULTLOG_FILE}

## 全量 hilog
见 ${HILOG_FULL_FILE}（不限 tag，含崩溃前后完整上下文）
EOF
    log "  Crash 报告已生成: ${CRASH_REPORT}"
}

# 完整 crash 诊断流程（deploy 检测到崩溃迹象后调用）
# 参数: $1 = hilog 文件路径（tag 过滤版，用于签名确认）
# 全局输出: CRASH_REASON / CRASH_MSG / CRASH_STACK / CRASH_TIME
# 文件副作用: 写 faultlog.txt + crash_report.md + hilog_full.txt
# 返回: 固定 2（检测到 crash）
run_crash_diagnosis() {
    local hilog_file="$1"
    log "═══════════════════════════════════════════"
    log "  检测到崩溃，开始 crash 诊断"
    log "═══════════════════════════════════════════"
    # faultlog 落盘有延迟，等待 2 秒再下载
    sleep 2
    download_new_faultlog "$FAULTLOG_FILE"
    parse_faultlog "$FAULTLOG_FILE"
    # 额外抓全量 hilog（不限 tag），供定位崩溃上下文
    log "抓取全量 hilog（不限 tag）..."
    capture_hilog_raw "$HILOG_FULL_FILE"
    if [ -s "$HILOG_FULL_FILE" ]; then
        log "  全量 hilog 已保存: ${HILOG_FULL_FILE} ($(wc -c < "$HILOG_FULL_FILE") bytes)"
    else
        log "  ⚠ 全量 hilog 为空"
    fi
    generate_crash_report
    log "  请查看 ${CRASH_REPORT} 定位崩溃原因"
    return 2
}

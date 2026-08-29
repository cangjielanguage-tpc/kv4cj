#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/build_diag.sh — 编译错误诊断（归 build 步）
# 与 crash.sh / test_analyze.sh 对称的三个领域诊断库之一
# ───────────────────────────────────────────────────────────────────

# 从构建日志提取编译错误
# 参数: $1 = build_log 文件路径; 输出全局: COMPILE_ERRORS
collect_compile_errors() {
    local f="$1"
    # 先 strip ANSI 颜色码，再匹配各类错误行，排除 UP-TO-DATE 等
    COMPILE_ERRORS=$(sed 's/\x1b\[[0-9;]*m//g' "$f" 2>/dev/null \
        | grep -E "error:|Error:|BUILD FAILED" \
        | grep -v "UP-TO-DATE" \
        | head -50)
}

# 生成编译错误摘要文件 logs/build/build_errors.txt
generate_build_errors_report() {
    [ -z "${COMPILE_ERRORS:-}" ] && return 0
    local err_count
    err_count=$(echo "$COMPILE_ERRORS" | grep -c . 2>/dev/null || echo "0")
    cat > "$BUILD_ERRORS" << EOF
# 编译错误摘要（build 步当场生成）
- 时间: $(now)
- 错误行数: ${err_count}

## 错误明细
\`\`\`
${COMPILE_ERRORS}
\`\`\`

## 完整构建日志
见 ${BUILD_LOG}
EOF
    log "  编译错误摘要: ${BUILD_ERRORS}（${err_count} 条）"
}

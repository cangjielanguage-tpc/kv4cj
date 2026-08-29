#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/faultlog.sh — faultlog 操作（快照基线/对比/下载）
#
# 快照基线通过文件传递：deploy 步把基线名写入 faultlog_snapshot.txt，
# analyze/deploy 内部均可读取。跨脚本协作时 analyze 可传 --snapshot。
# ───────────────────────────────────────────────────────────────────

# 取设备上当前最新 faultlog 文件名（快照基线）
# 返回: 文件名字符串（可能为空）
snapshot_faultlog() {
    MSYS_NO_PATHCONV=1 "$HDC_EXE" shell "ls -t ${FAULTLOG_REMOTE}/ 2>/dev/null | head -1" 2>/dev/null || echo ""
}

# 把快照基线写入文件（供跨步骤/跨脚本读取）
save_faultlog_snapshot() {
    local snap
    snap=$(snapshot_faultlog)
    echo "${snap}" > "$FAULTLOG_SNAPSHOT_FILE"
    log "Faultlog 快照基线: ${snap:-无}"
}

# 读取已保存的快照基线
# 参数: $1 = 可选的快照文件路径（默认 $FAULTLOG_SNAPSHOT_FILE）
read_faultlog_snapshot() {
    local f="${1:-$FAULTLOG_SNAPSHOT_FILE}"
    [ -f "$f" ] && cat "$f" 2>/dev/null || echo ""
}

# 判断是否有新增 faultlog（对比快照基线，且属于本应用）
# 使用 $FAULTLOG_SNAPSHOT_FILE 里的基线；返回: 0=有新增, 1=无新增
new_faultlog_exists() {
    local snapshot latest
    snapshot=$(read_faultlog_snapshot)
    latest=$(snapshot_faultlog)
    [ -n "$latest" ] || return 1
    [ "$latest" != "$snapshot" ] || return 1
    echo "$latest" | grep -q "$BUNDLE_NAME"
}

# 下载本次运行新增的、本应用的 faultlog 到指定文件
# 参数: $1 = 目标文件路径（默认 $FAULTLOG_FILE）
# 依赖: faultlog 落盘有延迟，调用方应在检测到 crash 后 sleep 2 再调用
download_new_faultlog() {
    local dest="${1:-$FAULTLOG_FILE}"
    > "$dest"  # 清空目标
    local snapshot latest
    snapshot=$(read_faultlog_snapshot)
    latest=$(snapshot_faultlog)
    if [ -n "$latest" ] && [ "$latest" != "$snapshot" ] && echo "$latest" | grep -q "$BUNDLE_NAME"; then
        log "📋 新 faultlog: ${latest}"
        local dest_win
        dest_win=$(cygpath -w "$dest" 2>/dev/null || echo "$dest")
        MSYS_NO_PATHCONV=1 "$HDC_EXE" file recv "${FAULTLOG_REMOTE}/${latest}" "$dest_win" 2>/dev/null || true
        if [ -s "$dest" ]; then
            log "  已下载 ($(wc -c < "$dest") bytes)"
        else
            log "  ⚠ 下载为空（faultlog 可能尚未落盘）"
        fi
    else
        log "  无新增 faultlog"
    fi
}

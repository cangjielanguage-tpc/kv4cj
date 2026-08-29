#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# lib/log.sh — 日志辅助函数
#
# 设计：
#   - 各步脚本设置 CURRENT_LOG 变量后，log/die 自动追加到该文件 + 终端
#   - 管道场景（如 hvigor 输出）用 tee_to 函数，避免双重 tee 导致重复行
# ───────────────────────────────────────────────────────────────────

now() { date '+%Y-%m-%d %H:%M:%S'; }

# 主日志函数：写终端 + 追加到 CURRENT_LOG
# CURRENT_LOG 必须由调用方先设置（如 build.sh 设为 $BUILD_LOG）
log() {
    local msg="[$(now)] $*"
    echo "$msg"
    [ -n "${CURRENT_LOG:-}" ] && echo "$msg" >> "$CURRENT_LOG"
}

# 致命错误：写终端+文件（stderr），退出码 3
die() {
    local msg="[$(now)] FATAL: $*"
    echo "$msg" >&2
    [ -n "${CURRENT_LOG:-}" ] && echo "$msg" >> "$CURRENT_LOG"
    exit 3
}

# 管道辅助：把 stdin 同时写终端 + 追加到指定文件
# 用于 `cmd | tee_to "$BUILD_LOG"` 避免调用方再套一层 tee
# 参数: $1 = 要追加的文件路径
tee_to() {
    local target="$1"
    tee -a "$target"
}

# hdc 命令包装：透传 stderr 与退出码（不在包装层吞掉）。
# 调用方按需用 `2>/dev/null` 屏蔽 stderr、`|| true` 容错。
# 历史教训：早期版本用 `2>&1 || true`，把设备掉线的 stderr 错误串并进
# stdout 写入 hilog 文件，analyze 见 0 FAIL 误判为全绿。
hdc_cmd() { "$HDC_EXE" "$@"; }

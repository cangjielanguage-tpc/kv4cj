#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/build-har-arm.sh — 仅构建 ARM (arm64-v8a) ABI 的 HAR 包
#
# 用途: 真机发布/分发时只需 arm64-v8a, 跳过 x86_64 (模拟器用) 可
#       显著减小 HAR 体积 + 加快编译。模拟器调试仍用全 ABI 的 build.sh。
#
# 机制: hvigor 的 abiFilters 写死在 kv4cj_hybrid/build-profile.json5,
#       无命令行覆盖入口。故本脚本临时改写该文件只留 arm64-v8a,
#       构建完无论成败都还原原文件 (trap 兜底)。
#
# 用法: bash scripts/build-har-arm.sh
#   可选: bash scripts/build-har-arm.sh --c-lib   # 同时重建 C 库 (改了 cpp 时)
#   可选: bash scripts/build-har-arm.sh --no-deps # 跳过 ohpm install
#
# 产物: kv4cj_hybrid/build/default/outputs/default/kv4cj_hybrid.har
#       (HAR 内 libs/arm64-v8a/libmmkv_core.so + libkv4cj.so, 无 x86_64)
# ───────────────────────────────────────────────────────────────────
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJ_DIR"

PROFILE="$PROJ_DIR/kv4cj_hybrid/build-profile.json5"
BACKUP="${PROFILE}.arm-bak"

# 透传给 build.sh 的额外参数
EXTRA_ARGS=()
for arg in "$@"; do
    case "$arg" in
        --c-lib|--no-deps) EXTRA_ARGS+=("$arg") ;;
        --help|-h)
            echo "用法: bash scripts/build-har-arm.sh [--c-lib] [--no-deps]"
            echo "  仅构建 arm64-v8a ABI 的 HAR (跳过 x86_64)"
            echo "  --c-lib    同时重建 C 库 (改了 cpp 时)"
            echo "  --no-deps  跳过 ohpm install"
            exit 0 ;;
        *) echo "未知参数: $arg (使用 --help 查看帮助)" >&2; exit 3 ;;
    esac
done

# ── 还原函数 (trap 兜底, 无论成败都执行) ──
restore_profile() {
    local rc=$?
    if [ -f "$BACKUP" ]; then
        mv -f "$BACKUP" "$PROFILE"
        echo "[build-har-arm] 已还原 build-profile.json5"
    fi
    exit $rc
}
trap restore_profile EXIT INT TERM

# ── 备份 + 改写 abiFilters 只留 arm64-v8a ──
if [ ! -f "$PROFILE" ]; then
    echo "错误: build-profile.json5 不存在: $PROFILE" >&2
    exit 3
fi
cp -f "$PROFILE" "$BACKUP"
echo "[build-har-arm] 已备份 build-profile.json5 → ${BACKUP}"

# 两处 abiFilters 数组 (cangjieOptions + externalNativeOptions) 都改成只含 arm64-v8a
# 用 perl 做行内替换: 匹配 "abiFilters": [ ... ] 整行替换为 arm64-v8a 单元素
# 兼容现有 ["x86_64", "arm64-v8a"] 顺序, 不依赖元素顺序
if command -v perl >/dev/null 2>&1; then
    perl -0pi -e 's/"abiFilters"\s*:\s*\[[^\]]*\]/"abiFilters": ["arm64-v8a"]/g' "$PROFILE"
else
    # 无 perl 退路: sed 逐行替换含 abiFilters 的行
    sed -i -E 's/"abiFilters"\s*:\s*\[.*\]/"abiFilters": ["arm64-v8a"]/' "$PROFILE"
fi

echo "[build-har-arm] 已改写 abiFilters → 仅 arm64-v8a:"
grep -n 'abiFilters' "$PROFILE" | sed 's/^/    /'

# ── 清理 x86_64 残留 (hvigor 增量缓存会让 abiFilters 改写失效, 必须清缓存) ──
# x86_64 的 .so / cjbins / runtime 会从这些缓存目录被 PackageHar 复用打进 HAR:
#   .cxx/.../x86_64/  (CMake/Ninja 编译缓存)
#   libs/x86_64/      (cjpm ffi 链接输入, copy_native_libs 产物)
#   build/ (intermediates + cache 含 cj/stripped_native_libs/PackageHar 的 x86_64 中间产物)
echo ""
echo "[build-har-arm] 清理 x86_64 缓存/产物..."
rm -rf "$PROJ_DIR/kv4cj_hybrid/.cxx/default/default/debug/x86_64" \
       "$PROJ_DIR/kv4cj_hybrid/.cxx/default/default/release/x86_64" \
       "$PROJ_DIR/kv4cj_hybrid/libs/x86_64"
# 清 build 缓存里所有 x86_64 目录 (intermediates + PackageHar cache)
find "$PROJ_DIR/kv4cj_hybrid/build" -type d -name "x86_64*" -prune -exec rm -rf {} + 2>/dev/null || true
find "$PROJ_DIR/kv4cj_hybrid/build" -type d -name "*x86_64*" -prune -exec rm -rf {} + 2>/dev/null || true
echo "  已清理 .cxx / libs / build 中的 x86_64"

# ── 调用 build.sh 构建 HAR (--har: 只出 HAR 不编 entry) ──
echo ""
echo "[build-har-arm] 调用 build.sh --har ${EXTRA_ARGS[*]:-} ..."
echo "═══════════════════════════════════════════"
bash "$SCRIPT_DIR/build.sh" --har "${EXTRA_ARGS[@]}"
BUILD_RC=$?
echo "═══════════════════════════════════════════"

# ── 验证产物 ABI (HAR 实为 gzip+tar 包, 解包看 libs/ 下 .so 的 ABI) ──
HAR_PATH="$PROJ_DIR/kv4cj_hybrid/build/default/outputs/default/kv4cj_hybrid.har"
if [ "$BUILD_RC" -eq 0 ] && [ -f "$HAR_PATH" ]; then
    echo ""
    echo "[build-har-arm] 验证 HAR 内 .so 的 ABI:"
    # HAR = gzip 压缩的 tar。先 gunzip 解到临时文件再 tar tf 列目录
    TMP_HAR=$(mktemp)
    if cp "$HAR_PATH" "${TMP_HAR}.gz" && gunzip -f "${TMP_HAR}.gz" 2>/dev/null; then
        # 列出所有 .so (排除 ohos/ 系统库, 只看自研产物所属 ABI)
        tar tf "$TMP_HAR" 2>/dev/null | grep -E '\.so$' | grep -v '/ohos/' \
            | grep -oE 'libs/[^/]+/' | sort -u | sed 's/^/    /'
        # 若出现非 arm64-v8a 的 ABI 目录, 警告
        LEAK=$(tar tf "$TMP_HAR" 2>/dev/null | grep -E '\.so$' | grep -v '/ohos/' \
               | grep -oE 'libs/[^/]+/' | sort -u | grep -v 'arm64-v8a' || true)
        [ -n "$LEAK" ] && echo "  ⚠ 发现非 arm64-v8a 的 .so: $LEAK"
    else
        echo "    (无法解包验证, 请人工检查)"
    fi
    rm -f "$TMP_HAR"
fi

echo ""
if [ "$BUILD_RC" -eq 0 ]; then
    echo "[build-har-arm] ✓ 完成, ARM-only HAR 已产出"
else
    echo "[build-har-arm] ✗ 构建失败 (exit $BUILD_RC)"
fi

exit $BUILD_RC

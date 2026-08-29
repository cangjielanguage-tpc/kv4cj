#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/verify.sh — 校验构建产物（独立，不参与三步流程）
# 用法: bash scripts/verify.sh
# ───────────────────────────────────────────────────────────────────
set -euo pipefail

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/lib" && pwd)"
source "$LIB_DIR/env.sh"
source "$LIB_DIR/log.sh"

CURRENT_LOG="$BUILD_LOG"  # 复用 build 日志做记录（verify 不单独建目录）

FAILED=0
pass() { echo "  [PASS] $1"; }
fail() { echo "  [FAIL] $1"; FAILED=1; }

echo "═══════════════════════════════════════════"
echo "  构建产物校验  ($(now))"
echo "═══════════════════════════════════════════"

# ── 1. kv4cj_hybrid.har ──────────────────────────────────────────
echo "── 1. kv4cj_hybrid.har ──"
if [ ! -f "$HAR_PATH" ]; then
    fail "缺少 HAR: $HAR_PATH（请先运行 scripts/build.sh）"
else
    pass "HAR 存在 ($(wc -c < "$HAR_PATH") bytes)"

    # 使用 Python 解析 gzip+tar（Git Bash 的 tar 对 Windows 路径处理有问题）
    python - "$HAR_PATH" <<'PY'
import sys, gzip, tarfile, io
p = sys.argv[1]
try:
    raw = open(p, 'rb').read()
    if raw[:2] != b'\x1f\x8b':
        print("FAIL HAR 不是 gzip 格式")
        sys.exit(0)
    t = tarfile.open(fileobj=io.BytesIO(gzip.decompress(raw)))
    names = set(t.getnames())
    for abi in ('arm64-v8a', 'x86_64'):
        c_so = f'package/libs/{abi}/libmmkv_core.so'
        # 本工程 HAR 内 cangjie .so 路径：cjbins/kv4cj/libkv4cj.so
        cj_so = f'package/libs/{abi}/cjbins/kv4cj/libkv4cj.so'
        loader_so = f'package/libs/{abi}/libark_interop_loader.so'
        print(f'PASS {abi} libmmkv_core.so' if c_so in names else f'FAIL {abi} 缺少 {c_so}')
        print(f'PASS {abi} cangjie libkv4cj.so' if cj_so in names else f'FAIL {abi} 缺少 {cj_so}')
        print(f'PASS {abi} libark_interop_loader.so' if loader_so in names else f'FAIL {abi} 缺少 {loader_so}')
    # 检查 modules.abc（ArkTS 产物）
    if 'package/ets/modules.abc' in names:
        print('PASS ArkTS modules.abc')
    else:
        print('FAIL 缺少 ArkTS modules.abc')
except Exception as e:
    print(f"FAIL HAR 解析异常: {e}")
PY
fi

# ── 2. kv4cj_hybrid/libs（C 库 .so 落地）─────────────────────────
echo ""
echo "── 2. kv4cj_hybrid/libs（C 库 .so 供 cjpm ffi 链接）──"
for ABI in "${ABIS[@]}"; do
    SO="${HYBRID_LIBS_DIR}/${ABI}/${NATIVE_LIB_NAME}"
    if [ -f "$SO" ]; then
        pass "libs/${ABI}/${NATIVE_LIB_NAME} ($(wc -c < "$SO") bytes)"
    else
        fail "libs/${ABI}/${NATIVE_LIB_NAME} 缺失（cjpm ffi 链接会失败，请跑 build.sh --c-lib）"
    fi
done

# ── 3. entry 依赖声明 ────────────────────────────────────────────
echo ""
echo "── 3. entry 依赖声明 ──"
if grep -q "kv4cj_hybrid" "${ENTRY_DIR}/oh-package.json5" 2>/dev/null; then
    pass "entry/oh-package.json5 声明了 kv4cj_hybrid 依赖"
else
    fail "entry/oh-package.json5 缺少 kv4cj_hybrid 依赖"
fi
if [ -d "${ENTRY_DIR}/oh_modules/kv4cj_hybrid" ]; then
    pass "entry/oh_modules/kv4cj_hybrid 已安装"
else
    fail "entry/oh_modules/kv4cj_hybrid 未安装（运行 ohpm install --all）"
fi

# ── 4. entry HAP ─────────────────────────────────────────────────
echo ""
echo "── 4. entry HAP ──"
if [ ! -f "$HAP_PATH" ]; then
    fail "缺少 HAP: $HAP_PATH（请先运行 scripts/build.sh）"
else
    pass "HAP 存在 ($(wc -c < "$HAP_PATH") bytes)"
    # entry 中间产物：C 库 .so（重构后 entry 不再有 Cangjie 模块，故不再检查 entry 仓颉 .so）
    for ABI in "${ABIS[@]}"; do
        SO="${ENTRY_DIR}/build/default/intermediates/libs/default/${ABI}/${NATIVE_LIB_NAME}"
        if [ -f "$SO" ]; then
            pass "entry 中间产物 ${ABI}/${NATIVE_LIB_NAME}"
        else
            fail "entry 中间产物 ${ABI}/${NATIVE_LIB_NAME} 缺失"
        fi
    done
fi

# ── 5. 关键工具存在性 ────────────────────────────────────────────
echo ""
echo "── 5. 关键工具 ──"
for tool in "$NODE_EXE" "$HVIGOR_JS" "$HDC_EXE" "$OHPM_BAT"; do
    base=$(basename "$tool")
    if [ -f "$tool" ]; then
        pass "$base"
    else
        fail "$base 不存在: $tool"
    fi
done

echo ""
echo "═══════════════════════════════════════════"
if [ $FAILED -eq 0 ]; then
    echo "  校验全部通过"
else
    echo "  校验存在失败项"
fi
echo "═══════════════════════════════════════════"
exit $FAILED

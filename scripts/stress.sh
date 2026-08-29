#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/stress.sh — 压力测试:重复部署+运行 ArkTS 测试套件
#
# 用法: bash scripts/stress.sh [轮数] [轮间间隔秒]
#   默认: 10 轮, 间隔 30s
#
# 每轮: deploy.sh --test ts (卸载重装 + uitest 点按钮驱动 + 完成标记/crash/faultlog 监控)
# 目的: 暴露偶发崩溃 / 偶发 FAIL / UBSan / 状态污染
# 产物: logs/stress/summary.md (表格汇总) + deploy_run_${i}.log + hilog_run_${i}.txt
# ───────────────────────────────────────────────────────────────────
set -uo pipefail   # 注意: 不加 -e, 单轮失败/崩溃也继续跑完, 以便统计

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJ_DIR"

ROUNDS="${1:-10}"
INTERVAL="${2:-30}"
# 用 PID 隔离目录, 避免并发 stress 实例互写同一文件 (TaskStop 在某些环境杀不掉 bash 子进程,
# 可能留下接力孤儿; 唯一目录保证各实例输出互不污染)
OUT="$PROJ_DIR/logs/stress/run_$$"
mkdir -p "$OUT"

SUM="$OUT/summary.md"
{
  echo "# 压力测试汇总"
  echo ""
  echo "- 起始: $(date +'%Y-%m-%d %H:%M:%S')"
  echo "- 配置: ${ROUNDS} 轮, 轮间间隔 ${INTERVAL}s, 每轮 deploy.sh --test ts"
  echo ""
  echo "| 轮次 | 时间 | PASS | FAIL | rc | 崩溃 | hilog字节 |"
  echo "|------|------|------|------|----|------|----------|"
} > "$SUM"

TOT_PASS=0; TOT_FAIL=0; CRASH=0; OK_ROUNDS=0

for i in $(seq 1 "$ROUNDS"); do
  T=$(date +'%H:%M:%S')
  echo "── 第 ${i}/${ROUNDS} 轮 ${T} ──"

  RLOG="$OUT/deploy_run_${i}.log"
  bash scripts/deploy.sh --test ts > "$RLOG" 2>&1
  RC=$?

  # 存档本轮 hilog
  HLOG="$OUT/hilog_run_${i}.txt"
  [ -f logs/deploy/hilog.txt ] && cp logs/deploy/hilog.txt "$HLOG"

  # 计数 (grep -c 无匹配返回非0但不退出, 因无 set -e)
  P=$(grep -cE '\[TS\]\[PASS\]' "$HLOG" 2>/dev/null); P=${P:-0}
  F=$(grep -cE '\[TS\]\[FAIL\]' "$HLOG" 2>/dev/null); F=${F:-0}
  BYTES=0; [ -f "$HLOG" ] && BYTES=$(wc -c < "$HLOG")

  # 崩溃检测: 退出码2 (deploy.sh 的 crash 码) / hilog 真实崩溃签名
  # 注意: deploy.sh 的 "FATAL: HAP 文件不存在" 是部署失败(rc=3), 不是崩溃
  SIGS=""; HAD=0
  if [ "$RC" -eq 2 ]; then SIGS="rc=2(crash码)"; HAD=1; fi
  # 只看 hilog 里的真实崩溃/UBSan 签名 (deploy 日志不算, 避免误匹配 FATAL 等部署失败信息)
  if grep -qiE 'UBSan|runtime error|undefined behavior|terminating|SIGSEGV|SIGABRT|bad_alloc|abort\(' "$HLOG" 2>/dev/null; then
    SIGS="${SIGS:+$SIGS,}hilog"; HAD=1
  fi
  # 部署失败 (rc=3/HAP缺失) 或 超时/空跑 (rc=4 或 P==0): 单独标记, 不算全过
  DEPLOY_FAIL=""
  if [ "$RC" -eq 3 ]; then DEPLOY_FAIL="部署失败"; fi
  if [ "$RC" -eq 4 ]; then DEPLOY_FAIL="超时/空跑"; fi
  if grep -qiE 'HAP 文件不存在|HAR 文件不存在' "$RLOG"; then DEPLOY_FAIL="产物缺失"; fi
  if [ "$HAD" -eq 1 ]; then C="崩溃($SIGS)"; CRASH=$((CRASH+1)); else C="否"; fi
  [ -n "$DEPLOY_FAIL" ] && C="否|${DEPLOY_FAIL}"
  [ "$F" -gt 0 ] && C="$C|FAIL=$F"
  # 全过: rc=0 且 P>0 (至少有 PASS 标记, 证明测试真跑了) 且无 FAIL 且无崩溃 且无部署失败/超时
  # P==0 而 rc==0 的情况是 deploy 超时(hilog 空)被当成功——必须排除, 否则假绿
  if [ "$RC" -eq 0 ] && [ "$P" -gt 0 ] && [ "$F" -eq 0 ] && [ "$HAD" -eq 0 ] && [ -z "$DEPLOY_FAIL" ]; then
    OK_ROUNDS=$((OK_ROUNDS+1))
  fi

  TOT_PASS=$((TOT_PASS+P)); TOT_FAIL=$((TOT_FAIL+F))
  echo "| ${i} | ${T} | ${P} | ${F} | ${RC} | ${C} | ${BYTES} |" >> "$SUM"
  echo "  PASS=${P} FAIL=${F} rc=${RC} 崩溃=${C} hilog=${BYTES}B"

  # 最后一轮不等
  if [ "$i" -lt "$ROUNDS" ]; then
    echo "  等待 ${INTERVAL}s..."
    sleep "$INTERVAL"
  fi
done

{
  echo ""
  echo "## 汇总"
  echo "- 总轮次: ${ROUNDS}"
  echo "- 全过轮次(0崩溃0FAIL): ${OK_ROUNDS}/${ROUNDS}"
  echo "- 崩溃轮次: ${CRASH}"
  echo "- 累计 PASS: ${TOT_PASS} / 累计 FAIL: ${TOT_FAIL}"
  echo "- 平均 PASS/轮: $((TOT_PASS/ROUNDS))"
  echo "- 结束: $(date +'%Y-%m-%d %H:%M:%S')"
} >> "$SUM"

# 更新 latest 指针 (覆盖式, 指向本次 run 目录)
ln -sfn "$OUT" "$PROJ_DIR/logs/stress/latest" 2>/dev/null || true

echo "═══════════════════════════════════════════"
echo "  压测完成"
echo "  全过: ${OK_ROUNDS}/${ROUNDS}  崩溃: ${CRASH}  累计PASS: ${TOT_PASS}  累计FAIL: ${TOT_FAIL}"
echo "  汇总: ${SUM}"
echo "  latest: $PROJ_DIR/logs/stress/latest/summary.md"
echo "═══════════════════════════════════════════"

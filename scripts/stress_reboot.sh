#!/usr/bin/env bash
# ───────────────────────────────────────────────────────────────────
# scripts/stress_reboot.sh — 重启压测:每轮重启进程(不重装),间隔运行 N 轮
#
# 与 stress.sh 的区别:
#   stress.sh        每轮 bm uninstall + hdc install (卸载重装,慢)
#   stress_reboot.sh  每轮 aa force-stop + aa start (只重启进程不重装,快)
#                    重启进程即拿到干净 _exited=false + 全新内存态,
#                    C 层 g_instanceDic 随进程退出整体回收,效果等同重装
#                    仅清沙箱残留(clean_sandbox),不做 install
#
# 符合 onExit 契约: 套件末尾真调 MMKV.onExit() → _exited=true →
#   同进程无法二次启动。故「常驻连跑」不可行,必须每轮重启进程。
#
# 用法: bash scripts/stress_reboot.sh [轮数] [轮间间隔秒]
#   默认: 10 轮, 间隔 30s
#
# 流程: 部署一次(deploy.sh --no-uninstall) → 之后每轮:
#   清沙箱 → force-stop → start_app → uitest驱动 → wait_completion → 抓hilog统计
# 产物: logs/stress/run_$$/summary.md + reboot_run_${i}.log + hilog_run_${i}.txt
# ───────────────────────────────────────────────────────────────────
set -uo pipefail   # 注意: 不加 -e。wait_completion/ps 判活等条件命令非零返回会被 set -e 误杀, 全程手动判错

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJ_DIR"

LIB_DIR="$SCRIPT_DIR/lib"
source "$LIB_DIR/env.sh"
source "$LIB_DIR/log.sh"
source "$LIB_DIR/device.sh"
source "$LIB_DIR/hilog.sh"
source "$LIB_DIR/faultlog.sh"
source "$LIB_DIR/uitest.sh"

ROUNDS="${1:-10}"
INTERVAL="${2:-30}"

OUT="$PROJ_DIR/logs/stress/run_$$"
mkdir -p "$OUT"
SUM="$OUT/summary.md"
{
  echo "# 重启压测汇总 (每轮重启进程, 不重装)"
  echo ""
  echo "- 起始: $(date +'%Y-%m-%d %H:%M:%S')"
  echo "- 配置: ${ROUNDS} 轮, 轮间间隔 ${INTERVAL}s, 每轮 force-stop+start"
  echo ""
  echo "| 轮次 | 时间 | PASS | FAIL | 耗时s | PID | 崩溃 | hilog字节 |"
  echo "|------|------|------|------|-------|-----|------|----------|"
} > "$SUM"

TOT_PASS=0; TOT_FAIL=0; CRASH=0; OK_ROUNDS=0
MAX_RETRY=2

# ── 初始部署: 只装一次 (不卸载旧版, 用 --no-uninstall) ──
# 若已装则 install -r 覆盖更新; 部署后进入每轮重启循环
log "初始部署 HAP (仅一次)..."
bash scripts/deploy.sh --no-uninstall > "$OUT/initial_deploy.log" 2>&1 || true

# ── 第 1..N 轮: 每轮重启进程 (不重装) ──
# 首轮前停掉 deploy 拉起的实例, 保证 1~N 轮逻辑一致
stop_app

for i in $(seq 1 "$ROUNDS"); do
  echo "── 第 ${i}/${ROUNDS} 轮 $(date +'%H:%M:%S') [重启进程] ──"
  T1=$(date +%s)

  # 清沙箱残留 (不卸载, 仅清测试数据目录, 保证干净态)
  clean_sandbox
  # 清 hilog 保证本轮独立统计
  clear_hilog
  # 重启进程: force-stop → start_app
  stop_app
  APP_PID=$(start_app)

  # 驱动测试 (Index → ArkTS API 测试 → 开始测试)
  if ! uitest_drive_test ts; then
    log "  ⚠ UI 驱动失败, 转交 wait_completion 兜底"
  fi

  # 等完成 (含挂起重试, 复用 deploy.sh 同款逻辑)
  WRC=-1; attempt=0
  while [ $attempt -le $MAX_RETRY ]; do
    if [ $attempt -gt 0 ]; then
      log "  ↻ 挂起重试 #${attempt}/${MAX_RETRY}"
      stop_app; sleep 2; clear_hilog
      APP_PID=$(start_app)
      uitest_drive_test ts || true
    fi
    set +e
    wait_completion 60 2 ts
    WRC=$?
    set +e   # 保持不 -e, 条件判活命令返回非零不应退出
    [ $WRC -ne 3 ] && break
    [ $attempt -eq $MAX_RETRY ] && { WRC=2; break; }
    attempt=$((attempt + 1))
  done

  # 抓本轮 hilog
  HLOG="$OUT/hilog_run_${i}.txt"
  capture_hilog_tag "$HLOG"
  T2=$(date +%s); EL=$((T2-T1))

  P=$(grep -cE '\[TS\]\[PASS\]' "$HLOG" 2>/dev/null); P=${P:-0}
  F=$(grep -cE '\[TS\]\[FAIL\]' "$HLOG" 2>/dev/null); F=${F:-0}
  BYTES=0; [ -f "$HLOG" ] && BYTES=$(wc -c < "$HLOG")

  SIGS=""; HAD=0
  [ "$WRC" -eq 1 ] && { SIGS="wait_rc=1"; HAD=1; }
  if grep -qiE 'UBSan|runtime error|undefined behavior|terminating|SIGSEGV|SIGABRT|bad_alloc|abort\(' "$HLOG" 2>/dev/null; then SIGS="${SIGS:+$SIGS,}hilog"; HAD=1; fi
  if [ -n "$APP_PID" ] && ! hdc_cmd shell "ps -p $APP_PID" 2>/dev/null | grep -q "$APP_PID"; then
    SIGS="${SIGS:+$SIGS,}进程退出"; HAD=1
  fi
  C="否"
  [ "$HAD" -eq 1 ] && { C="崩溃($SIGS)"; CRASH=$((CRASH+1)); }
  [ "$F" -gt 0 ] && C="$C|FAIL=$F"
  if [ "$WRC" -eq 0 ] && [ "$P" -gt 0 ] && [ "$F" -eq 0 ] && [ "$HAD" -eq 0 ]; then
    OK_ROUNDS=$((OK_ROUNDS+1))
  fi
  TOT_PASS=$((TOT_PASS+P)); TOT_FAIL=$((TOT_FAIL+F))
  echo "| ${i} | $(date +'%H:%M:%S') | ${P} | ${F} | ${EL} | ${APP_PID:-无} | ${C} | ${BYTES} |" >> "$SUM"
  echo "  PASS=${P} FAIL=${F} 耗时=${EL}s wrc=${WRC} PID=${APP_PID:-无} 崩溃=${C} hilog=${BYTES}B"

  if [ "$HAD" -eq 1 ]; then
    echo "  ✗ 第 ${i} 轮崩溃, 终止"
    break
  fi
  [ "$i" -lt "$ROUNDS" ] && { echo "  纯等待 ${INTERVAL}s..."; sleep "$INTERVAL"; }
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
ln -sfn "$OUT" "$PROJ_DIR/logs/stress/latest" 2>/dev/null || true
echo "═══════════════════════════════════════════"
echo "  重启压测完成"
echo "  全过: ${OK_ROUNDS}/${ROUNDS}  崩溃: ${CRASH}  累计PASS: ${TOT_PASS}  累计FAIL: ${TOT_FAIL}"
echo "  汇总: ${SUM}"
echo "  latest: $PROJ_DIR/logs/stress/latest/summary.md"
echo "═══════════════════════════════════════════"

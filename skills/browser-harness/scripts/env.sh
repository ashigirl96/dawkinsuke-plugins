# 使い方: source <このスキルの置き場>/scripts/env.sh
_bh_state="$HOME/.browser-harness"
export BH_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")" && pwd)"
export BH_HOME="$_bh_state/home"
export BH_TELEMETRY=0
export BH_PRESET_INSPECT_TOGGLE=0
export BH_RECORD=0
export PATH="$_bh_state/.venv/bin:$PATH"
export BROWSER_USE_OFFLINE=1
export BH_RUNTIME_DIR="$BH_HOME/runtime"   # 通信口は固定する。BH_TMP_DIR だけ指定すると通信口もそちらへ動き、動いている daemon を見失う
export BH_TMP_DIR=/tmp/browser-harness     # 写しと記録は macOS の /tmp の掃除に任せる

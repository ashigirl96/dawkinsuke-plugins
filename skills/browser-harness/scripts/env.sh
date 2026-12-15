# 使い方: source <このスキルの置き場>/scripts/env.sh
_bh_state="$HOME/.browser-harness"
export BH_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")" && pwd)"
export BH_HOME="$_bh_state/home"
export BH_TELEMETRY=0
export BH_PRESET_INSPECT_TOGGLE=0
export BH_RECORD=0
export PATH="$_bh_state/.venv/bin:$PATH"
export BROWSER_USE_OFFLINE=1
export BH_AGENT_PROFILE="$_bh_state/brave-agent"   # エージェント専用の Brave のデータの置き場。利用者がここにログインしておく
export BU_CDP_URL=http://127.0.0.1:9333
export BU_NAME=agent   # 利用者の Brave に繋ぐ既定の daemon（default）と分ける
# 並ぶセッションが同じ持ち主名を選ぶとタブが混ざるので、既定はセッションごとに変える。Claude Code は親のセッションでも CLAUDE_CODE_CHILD_SESSION=1 を立て、持ち主名が無いと close_tab と release_tabs が断られる
[ -n "${BH_OWNER:-}" ] || [ -z "${CLAUDE_CODE_SESSION_ID:-}" ] || export BH_OWNER="cc-${CLAUDE_CODE_SESSION_ID%%-*}"
export BH_CLOSE_IDLE_TABS=1   # daemon を使い回すので、片付けずに消えた持ち主のタブを放置で閉じさせる
export BH_UPDATE_CHECK=0   # 更新のお知らせはエージェントに `--update -y` を促して install.sh の版の固定を外させ、確認の通信は BROWSER_USE_OFFLINE では止まらない
export BH_RUNTIME_DIR="$BH_HOME/runtime"   # 通信口は固定する。BH_TMP_DIR だけ指定すると通信口もそちらへ動き、動いている daemon を見失う
export BH_TMP_DIR="$(getconf DARWIN_USER_TEMP_DIR)browser-harness"   # 写しはログイン中の画面を含むので、誰でも作れる /tmp でなく利用者だけの一時ディレクトリに置き、掃除は macOS に任せる

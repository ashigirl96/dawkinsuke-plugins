# 前面のアプリと、Brave の窓ごとの選択中のタブを出す（URL は出さない）
echo "front app: $(lsappinfo info -only name "$(lsappinfo front)" | head -1 | cut -d'"' -f2)"
osascript -e 'tell application "Brave Browser"
set out to ""
repeat with w in windows
set out to out & "window " & (id of w) & " index=" & (index of w) & " active tab id=" & (id of active tab of w) & " tabs=" & (count of tabs of w) & linefeed
end repeat
return out
end tell'

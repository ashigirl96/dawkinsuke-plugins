-- mac-approve は英語表記でしか探さないので、日本語表示の Brave の確認シートも押す
set titles to {"Allow remote debugging?", "リモート デバッグを許可しますか？"}
set allowLabels to {"Allow", "許可する"}

using terms from application "System Events"
	on hasTitle(n, titles)
		try
			if (role of n as text) is "AXHeading" and (name of n as text) is in titles then return true
		end try
		try
			repeat with c in UI elements of n
				if my hasTitle(c, titles) then return true
			end repeat
		end try
		return false
	end hasTitle

	on isApprovalSheet(s, titles)
		-- Chromium 153 以降はシートの名前が空で、題名は中の見出しにある
		try
			if (name of s as text) is in titles then return true
		end try
		return my hasTitle(s, titles)
	end isApprovalSheet

	on pressAllow(n, allowLabels)
		try
			if (role of n as text) is "AXButton" and (description of n as text) is in allowLabels then
				perform action "AXPress" of n
				return true
			end if
		end try
		try
			repeat with c in UI elements of n
				if my pressAllow(c, allowLabels) then return true
			end repeat
		end try
		return false
	end pressAllow
end using terms from

tell application "System Events"
	if not (exists process "Brave Browser") then return "not-running"
	tell process "Brave Browser"
		repeat with w in windows
			repeat with s in sheets of w
				if my isApprovalSheet(s, titles) then
					if my pressAllow(s, allowLabels) then return "ready"
				end if
			end repeat
		end repeat
	end tell
end tell
return "not-found"

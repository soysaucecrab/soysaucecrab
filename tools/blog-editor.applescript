-- Blog Editor — one-click launcher for the Keystatic blog editor (zinu.kim).
-- Starts the local Astro dev server (if needed) and opens the editor in a
-- standalone Chrome app window. Quitting this app stops the server.
--
-- Build:  osacompile -o "Blog Editor.app" tools/blog-editor.applescript
-- (run from the repo root; see tools/build-editor-app.sh)

property repoPath : "/Users/zinu/Zinu/Project/Profile/zinukim"
property nodeBin : "/usr/local/bin"
property editorURL : "http://localhost:4321/keystatic"
property chromeBin : "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
-- Persistent Chrome profile so Keystatic's auto-saved drafts survive reboots.
property chromeProfile : "/Users/zinu/Library/Application Support/BlogEditor"
-- Content-script extension that makes Cmd/Ctrl+S save the current entry.
property extPath : "/Users/zinu/Zinu/Project/Profile/zinukim/tools/save-shortcut-extension"

on run
	my launchEditor()
end run

on reopen
	my launchEditor()
end reopen

on idle
	return 3600
end idle

on quit
	-- stop the dev server and the dedicated editor window we started
	do shell script "/usr/bin/pkill -f " & quoted form of chromeProfile & " 2>/dev/null; /usr/sbin/lsof -ti:4321 | /usr/bin/xargs kill 2>/dev/null; true"
	continue quit
end quit

on launchEditor()
	set pathPrefix to "export PATH=" & quoted form of (nodeBin & ":/usr/bin:/bin:/usr/sbin:/sbin") & "; "
	set isRunning to (do shell script "/usr/sbin/lsof -ti:4321 >/dev/null 2>&1 && echo yes || echo no")
	if isRunning is "no" then
		do shell script pathPrefix & "cd " & quoted form of repoPath & " && (npm run dev > /tmp/blog-editor.log 2>&1 &)"
		-- wait up to ~30s for the editor route to come up
		set ready to false
		repeat 60 times
			set code to (do shell script "/usr/bin/curl -s -o /dev/null -w '%{http_code}' " & quoted form of editorURL & " 2>/dev/null || echo 000")
			if code is "200" then
				set ready to true
				exit repeat
			end if
			delay 0.5
		end repeat
		if not ready then
			display dialog "The blog editor did not start in time. Check /tmp/blog-editor.log." buttons {"OK"} default button "OK" with icon caution
			return
		end if
	end if
	-- open a standalone app-style window; fall back to the default browser
	try
		do shell script quoted form of chromeBin & " --app=" & quoted form of editorURL & " --user-data-dir=" & quoted form of chromeProfile & " --load-extension=" & quoted form of extPath & " --no-first-run --no-default-browser-check >/dev/null 2>&1 &"
	on error
		do shell script "open " & quoted form of editorURL
	end try
end launchEditor

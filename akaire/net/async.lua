-- Work that waits without blocking mpv: each flow is a coroutine, suspended while a subprocess
-- runs and resumed when it ends.

local mp = require("mp")
local msg = require("mp.msg")

local M = {}

local function report(co, ok, err)
	if not ok then
		msg.error(debug.traceback(co, err))
	end
end

-- Starts `fn(...)` as a flow.
function M.run(fn, ...)
	local co = coroutine.create(fn)
	report(co, coroutine.resume(co, ...))
end

-- Runs the command `args` from inside a flow; returns (ok, stdout, stderr).
function M.subprocess(args)
	local co = coroutine.running()
	mp.command_native_async({
		name = "subprocess",
		args = args,
		capture_stdout = true,
		capture_stderr = true,
		playback_only = false,
	}, function(success, result, err)
		local ok = success and result and result.status == 0
		local stdout = result and result.stdout or ""
		local stderr = (result and result.stderr) or err or ""
		report(co, coroutine.resume(co, ok, stdout, stderr))
	end)
	return coroutine.yield()
end

return M

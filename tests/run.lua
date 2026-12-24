-- luajit tests/run.lua (from the repository's root): the modules that don't need mpv.
package.path = "./akaire/?.lua;./tests/?.lua;" .. package.path

local t = require("check")
for _, name in ipairs({ "filename_test", "text_test", "releases_test" }) do
	require(name)
end

if t.failures > 0 then
	print(t.failures .. " failed")
	os.exit(1)
end
print("all passed")

-- String helpers. No mpv in here, so tests run them with plain Lua.

local M = {}

-- `text` for a URL's query.
function M.urlencode(text)
	return (tostring(text):gsub("[^%w%-_%.~]", function(c)
		return string.format("%%%02X", c:byte())
	end))
end

-- A number as people write it: 5, 12.5.
function M.number(n)
	if n == math.floor(n) then
		return string.format("%d", n)
	end
	return tostring(n)
end

-- `text` as a file name: without the characters file systems refuse, spaces squeezed.
function M.safe_name(text)
	return (text:gsub('[\\/:*?"<>|%c]', " "):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""))
end

return M

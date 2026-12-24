-- The fonts a release draws with, put where mpv's libass reads them.

local mp = require("mp")
local msg = require("mp.msg")
local utils = require("mp.utils")
local api = require("net.api")
local config = require("state.config")
local player = require("player.mpv")

local M = {}

local function folder()
	if config.fonts_dir ~= "" then
		return player.expand(config.fonts_dir)
	end
	local configured = mp.get_property("sub-fonts-dir", "")
	return player.expand(configured ~= "" and configured or "~~home/fonts")
end

-- Downloads the release's fonts that are not there yet; a file already there stays. Runs inside a
-- flow.
function M.install(release)
	if not config.fonts or type(release.fonts) ~= "table" or #release.fonts == 0 then
		return
	end
	local dir = folder()
	for _, font in ipairs(release.fonts) do
		local name = type(font.name) == "string" and font.name:match("[^/\\]+$")
		if name and type(font.url) == "string" then
			local path = utils.join_path(dir, name)
			if not utils.file_info(path) then
				local ok, err = api.download(font.url, path)
				if not ok then
					msg.warn("font " .. name .. ": " .. err)
				end
			end
		end
	end
end

return M

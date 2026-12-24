-- Putting a release on screen: its file downloaded to the cache, its fonts installed, a track of
-- its own; and taking it off again.

local utils = require("mp.utils")
local api = require("net.api")
local config = require("state.config")
local fonts = require("player.fonts")
local player = require("player.mpv")
local releases = require("core.releases")
local session = require("state.session")
local text = require("core.text")

local M = {}

-- A folder of our own for downloaded subtitles: mpv's cache folder, else the system's temp.
local function cache_dir()
	local dir = player.expand("~~cache/akaire")
	if player.resolves(dir) then
		return dir
	end
	return utils.join_path(os.getenv("TEMP") or os.getenv("TMPDIR") or "/tmp", "akaire")
end

-- Where a release's file goes: one folder per release and version, so a new version is fetched.
local function path_of(release, format)
	local folder = release.id .. "-v" .. text.number(release.version or 1)
	return utils.join_path(utils.join_path(cache_dir(), folder), releases.file_name(release, format))
end

-- Takes akaire's track of the file off, if one is loaded.
function M.unload()
	local current = session.current
	if not (current and current.loaded) then
		return
	end
	player.remove_subtitle(current.loaded.path)
	current.loaded = nil
end

-- Loads `release` in place of the one loaded before. Runs inside a flow started for the file of
-- generation `mine`.
function M.load(release, mine)
	local format = config.format == "srt" and "srt" or "ass"
	local url = type(release.files) == "table" and release.files[format]
	if not url then
		return player.osd("у релізу немає файлу " .. format)
	end

	local path = path_of(release, format)
	if not utils.file_info(path) then
		local ok, err = api.download(url, path)
		if session.stale(mine) then
			return
		end
		if not ok then
			return player.osd("не вдалося завантажити субтитри: " .. err)
		end
	end
	if format == "ass" then
		fonts.install(release)
	end
	if session.stale(mine) then
		return
	end

	M.unload()
	local title = releases.describe(release)
	player.add_subtitle(path, title)
	session.current.loaded = { path = path, release = release }
	player.osd(title, 3)
end

return M

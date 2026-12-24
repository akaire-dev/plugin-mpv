-- akaire for mpv: Ukrainian anime subtitles from akaire, found by the file's name.
--
-- When a file starts, the script reads the title, season and episode from its name, finds the
-- anime among akaire's cards and loads the most downloaded release of the episode (or the team
-- picked before for this anime). Alt+a opens a menu of every release of the episode, and a
-- search for another anime when the name was misread. Settings: script-opts/akaire.conf.
--
-- The modules, by folder:
--   core/      no mpv in them (tested with plain Lua): file names (filename), releases, text
--   net/       akaire's API through curl (api); flows that wait without blocking mpv (async)
--   player/    what happens in mpv: tracks and messages (mpv), a release on screen (subtitles), fonts
--   features/  finding the file's anime and releases (lookup); the Alt+a menu (menu)
--   state/     settings (config), the file playing (session), what is remembered between files (memory)

local mp = require("mp")
local msg = require("mp.msg")
local async = require("net.async")
local config = require("state.config")
local filename = require("core.filename")
local lookup = require("features.lookup")
local menu = require("features.menu")
local player = require("player.mpv")
local session = require("state.session")
local subtitles = require("player.subtitles")

local function on_file()
	local parsed = filename.parse(player.media_name())
	local mine = session.start(parsed)
	msg.verbose(string.format("%q season %s episode %s", parsed.title, tostring(parsed.season), tostring(parsed.episode)))
	if not config.auto or parsed.title == "" then
		return
	end
	if config.skip_if_ukrainian and player.has_ukrainian_track() then
		msg.info("the file has Ukrainian subtitles; Alt+a to load akaire's")
		return
	end
	async.run(function()
		if lookup.find(mine, true) then
			subtitles.load(session.current.releases[1], mine)
		end
	end)
end

mp.register_event("file-loaded", on_file)
mp.add_key_binding("Alt+a", "menu", menu.open)

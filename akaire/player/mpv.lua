-- What the script asks of mpv itself: messages on screen, paths and subtitle tracks.

local mp = require("mp")

local M = {}

function M.osd(text, seconds)
	mp.osd_message("akaire: " .. text, seconds or 4)
end

-- `path` with mpv's prefixes (`~~home/`, `~~cache/`) resolved.
function M.expand(path)
	return mp.command_native({ "expand-path", path })
end

-- Whether `expand` resolved `path` (mpv before 0.38 leaves `~~cache/` and `~~state/` as they are).
function M.resolves(path)
	return path ~= nil and not path:find("^~~")
end

-- The name to read the anime from: the file's path, or a stream's title.
function M.media_name()
	local path = mp.get_property("path", "")
	if path:find("^%a[%w+.-]*://") then
		return mp.get_property("media-title", path)
	end
	return path
end

function M.has_ukrainian_track()
	for _, track in ipairs(mp.get_property_native("track-list", {})) do
		local lang = (track.lang or ""):lower()
		if track.type == "sub" and (lang == "uk" or lang == "ukr" or lang == "ukrainian") then
			return true
		end
	end
	return false
end

-- Adds the subtitle file at `path` as a Ukrainian track named `title` and selects it.
function M.add_subtitle(path, title)
	mp.commandv("sub-add", path, "select", title, "uk")
end

-- Removes the tracks loaded from the file at `path`.
function M.remove_subtitle(path)
	for _, track in ipairs(mp.get_property_native("track-list", {})) do
		if track.type == "sub" and track["external-filename"] == path then
			mp.commandv("sub-remove", tostring(track.id))
		end
	end
end

return M

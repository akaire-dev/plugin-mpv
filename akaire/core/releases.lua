-- What the script says and decides about akaire's releases. No mpv in here, so tests run it with
-- plain Lua.

local text = require("core.text")

local M = {}

local function part(release, field)
	local value = release[field]
	return type(value) == "table" and value or nil
end

-- Who made a release: its team, else its uploader.
function M.author(release)
	local team, uploader = part(release, "team"), part(release, "uploader")
	return (team and team.name) or (uploader and (uploader.name or uploader.username)) or "akaire"
end

-- The same author across releases, to remember whose release was picked for an anime.
function M.author_key(release)
	local team, uploader = part(release, "team"), part(release, "uploader")
	return (team and ("team:" .. team.id)) or (uploader and ("user:" .. uploader.id)) or nil
end

-- One line for the OSD and the menu: «Команда · BD · v2».
function M.describe(release)
	local parts = { M.author(release) }
	if type(release.label) == "string" then
		parts[#parts + 1] = release.label
	end
	if (release.version or 1) > 1 then
		parts[#parts + 1] = "v" .. text.number(release.version)
	end
	return table.concat(parts, " · ")
end

-- Sorts `releases` in place: the author `preferred` (an `author_key`) first, then the most
-- downloaded, then the newest.
function M.sort(releases, preferred)
	table.sort(releases, function(a, b)
		local pa, pb = preferred ~= nil and M.author_key(a) == preferred, preferred ~= nil and M.author_key(b) == preferred
		if pa ~= pb then
			return pa
		end
		if (a.downloadCount or 0) ~= (b.downloadCount or 0) then
			return (a.downloadCount or 0) > (b.downloadCount or 0)
		end
		return (a.publishedAt or "") > (b.publishedAt or "")
	end)
	return releases
end

-- A film's releases are filed without an episode: those, when there are any, else all.
function M.films(releases)
	local films = {}
	for _, release in ipairs(releases) do
		if release.episode == nil then
			films[#films + 1] = release
		end
	end
	return #films > 0 and films or releases
end

-- The name the subtitle file is saved under: «Аніме - 05 [Команда].uk.ass».
function M.file_name(release, format)
	local name = part(release, "anime") and release.anime.title or "akaire"
	if type(release.episode) == "number" then
		local episode = text.number(release.episode)
		name = name .. " - " .. (#episode < 2 and ("0" .. episode) or episode)
	end
	return text.safe_name(name .. " [" .. M.author(release) .. "]") .. ".uk." .. format
end

return M

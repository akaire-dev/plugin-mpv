-- What the script remembers between files, in mpv's state folder: the card a title turned out to
-- be (picked in the menu) and whose release was picked for an anime.

local utils = require("mp.utils")
local filename = require("core.filename")
local player = require("player.mpv")

local M = {}

local function file()
	local path = player.expand("~~state/akaire.json")
	return player.resolves(path) and path or player.expand("~~/akaire.json")
end

local function read()
	local handle = io.open(file(), "r")
	if not handle then
		return { cards = {}, teams = {} }
	end
	local data = utils.parse_json(handle:read("*a") or "") or {}
	handle:close()
	data.cards = type(data.cards) == "table" and data.cards or {}
	data.teams = type(data.teams) == "table" and data.teams or {}
	return data
end

local function write(change)
	local data = read()
	change(data)
	local text = utils.format_json(data)
	local handle = text and io.open(file(), "w")
	if handle then
		handle:write(text)
		handle:close()
	end
end

local function title_key(title, season)
	return filename.normalize(title) .. "|" .. tostring(season or 1)
end

-- The card picked before for this title and season: { id, title }, or nil.
function M.card(title, season)
	local card = read().cards[title_key(title, season)]
	return type(card) == "table" and card.id and card or nil
end

function M.remember_card(title, season, card)
	write(function(data)
		data.cards[title_key(title, season)] = { id = card.id, title = card.title }
	end)
end

-- The author (`releases.author_key`) picked before for an anime, or nil.
function M.team(anime_id)
	return read().teams[anime_id]
end

function M.remember_team(anime_id, author_key)
	write(function(data)
		data.teams[anime_id] = author_key
	end)
end

return M

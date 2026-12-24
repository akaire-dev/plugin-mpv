-- Finding what the playing file is on akaire: its card, and the releases of its episode. Every
-- function here runs inside a flow started for the file of generation `mine`, and fills
-- `session.current` unless another file has started meanwhile.

local msg = require("mp.msg")
local api = require("net.api")
local filename = require("core.filename")
local player = require("player.mpv")
local releases = require("core.releases")
local session = require("state.session")
local memory = require("state.memory")

local M = {}

-- The card a title is: the one picked before for it, else the best answer of a search.
local function find_card(title, season)
	local remembered = memory.card(title, season)
	if remembered then
		return remembered
	end
	local cards, problem = api.search_anime(title)
	if not cards then
		return nil, problem
	end
	return filename.pick_card(cards, title, season)
end

-- The card's releases of the file's episode (of the film without one), the usual pick first.
local function releases_of(card)
	local episode = session.current.episode
	local list, problem = api.releases(card.id, episode)
	if not list then
		return nil, problem
	end
	if not episode then
		list = releases.films(list)
	end
	return releases.sort(list, memory.team(card.id))
end

-- Takes `card` as the file's anime and gets its releases; true when there are some. Says why not
-- unless `quiet`.
function M.use_card(mine, card, quiet)
	session.current.card = card
	local list, problem = releases_of(card)
	if session.stale(mine) then
		return false
	end
	if not list then
		player.osd(problem)
		return false
	end
	session.current.releases = list
	if #list == 0 then
		if not quiet then
			player.osd("до цієї серії ще немає субтитрів")
		end
		return false
	end
	return true
end

-- Finds the file's card by its title, then its releases; true when there are some. Says why not
-- unless `quiet`.
function M.find(mine, quiet)
	local current = session.current
	local card, problem = find_card(current.title, current.season)
	if session.stale(mine) then
		return false
	end
	if not card then
		if not quiet then
			player.osd(problem or ("не знайшли «" .. current.title .. "»; Alt+a — пошук"))
		elseif problem then
			msg.warn(problem)
		end
		return false
	end
	return M.use_card(mine, card, quiet)
end

return M

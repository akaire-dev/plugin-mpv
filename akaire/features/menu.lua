-- The Alt+a menu (mpv 0.39+, mp.input): the episode's releases, and a search for another anime
-- when the file's name was misread.

local has_input, input = pcall(require, "mp.input")
local api = require("net.api")
local async = require("net.async")
local lookup = require("features.lookup")
local player = require("player.mpv")
local releases = require("core.releases")
local session = require("state.session")
local memory = require("state.memory")
local subtitles = require("player.subtitles")
local text = require("core.text")

local M = {}

local search

-- «Фрірен  (Sousou no Frieren, 2023)»
local function card_label(card)
	local extra = {}
	if type(card.titleOriginal) == "string" then
		extra[#extra + 1] = card.titleOriginal
	end
	if type(card.year) == "number" then
		extra[#extra + 1] = text.number(card.year)
	end
	return card.title .. (#extra > 0 and ("  (" .. table.concat(extra, ", ") .. ")") or "")
end

local function heading()
	local current = session.current
	local anime = current.card and (current.card.title or "") or current.title
	return anime .. (current.episode and (", серія " .. text.number(current.episode)) or "") .. ":"
end

-- The episode's releases, the loaded one marked; then another anime, or taking akaire's off.
local function choose_release(mine)
	local current = session.current
	local list = current.releases or {}
	local items, default = {}, nil
	for i, release in ipairs(list) do
		local line = releases.describe(release)
		if current.loaded and current.loaded.release.id == release.id then
			line = "● " .. line
			default = i
		end
		items[#items + 1] = line .. string.format("  (%s ↓)", text.number(release.downloadCount or 0))
	end
	local search_item = #items + 1
	items[search_item] = "Шукати інше аніме…"
	if current.loaded then
		items[#items + 1] = "Прибрати субтитри akaire"
	end

	input.select({
		prompt = heading(),
		items = items,
		default_item = default,
		submit = function(index)
			if index < search_item then
				local release = list[index]
				if current.card then
					memory.remember_team(current.card.id, releases.author_key(release))
				end
				async.run(subtitles.load, release, mine)
			elseif index == search_item then
				search(mine)
			else
				subtitles.unload()
			end
		end,
	})
end

-- The cards found: the one picked is this file's title from now on.
local function choose_card(mine, cards)
	local labels = {}
	for i, card in ipairs(cards) do
		labels[i] = card_label(card)
	end
	input.select({
		prompt = "Яке аніме?",
		items = labels,
		submit = function(index)
			local card = cards[index]
			local current = session.current
			memory.remember_card(current.title, current.season, card)
			async.run(function()
				if lookup.use_card(mine, card, false) then
					choose_release(mine)
				end
			end)
		end,
	})
end

-- Asks for a title and lists the cards that answer to it.
search = function(mine)
	input.get({
		prompt = "Аніме:",
		default_text = session.current.title,
		submit = function(query)
			input.terminate()
			async.run(function()
				local cards, problem = api.search_anime(query)
				if session.stale(mine) then
					return
				end
				if not cards then
					return player.osd(problem)
				end
				if #cards == 0 then
					return player.osd("нічого не знайшли за «" .. query .. "»")
				end
				choose_card(mine, cards)
			end)
		end,
	})
end

-- Opens the menu for the file playing, finding its releases first if that hasn't happened yet.
function M.open()
	local current = session.current
	if not current then
		return
	end
	if not has_input then
		return player.osd("меню потребує mpv 0.39 або новішого", 5)
	end
	local mine = session.generation
	if current.releases then
		return choose_release(mine)
	end
	if current.title == "" then
		return search(mine)
	end
	async.run(function()
		lookup.find(mine, false)
		if session.stale(mine) then
			return
		end
		if current.releases then
			choose_release(mine)
		else
			search(mine)
		end
	end)
end

return M

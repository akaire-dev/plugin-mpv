-- The title, season and episode a release file's name carries, as fansub and encode groups name
-- them: `[Group] Title - 05 (1080p) [ABCD1234].mkv`, `Title.S02E05.1080p.WEB-DL.mkv`,
-- `Title 2nd Season - 05v2.mkv`; and which of akaire's cards such a title is.
-- Plain Lua 5.1, no mpv: tests run it with luajit.

local M = {}

local EXTENSIONS = {
	mkv = true, mp4 = true, avi = true, m4v = true, webm = true, ts = true,
	m2ts = true, mov = true, wmv = true, flv = true, ogm = true,
}

-- Words of encodes and releases, never of titles (compared lowercased, one word at a time).
local NOISE = {
	["4k"] = true, uhd = true, hdr = true, hdr10 = true, dv = true, hevc = true, avc = true,
	av1 = true, hi10 = true, hi10p = true, aac = true, ["aac2.0"] = true, flac = true, opus = true,
	ac3 = true, eac3 = true, ["e-ac-3"] = true, dd = true, ddp = true, ["ddp5.1"] = true,
	["ddp2.0"] = true, dts = true, truehd = true, bd = true, bdrip = true, bluray = true,
	["blu-ray"] = true, web = true, webdl = true, ["web-dl"] = true, webrip = true, ["web-rip"] = true,
	hdtv = true, tvrip = true, dvd = true, dvdrip = true, remux = true, dual = true, audio = true,
	multi = true, multisub = true, multisubs = true, ["multi-subs"] = true, uncensored = true,
	batch = true, complete = true,
}
local NOISE_PATTERNS = {
	"^%d%d%d%d?p$", "^[xh]%.?26[45]$", "^%d+%-?bit$",
}

local ROMAN = { II = 2, III = 3, IV = 4, V = 5, VI = 6 }

local function trim(s)
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function is_noise(word)
	local lower = word:lower()
	if NOISE[lower] then
		return true
	end
	for _, pattern in ipairs(NOISE_PATTERNS) do
		if lower:find(pattern) then
			return true
		end
	end
	return false
end

local function number(text)
	return tonumber(text)
end

-- Where the episode is said: returns (start of the match, season or nil, episode).
local function find_episode(name)
	local lower = name:lower()
	-- S02E05, S2 E5
	local s, _, season, episode = lower:find("%f[%w]s(%d%d?) ?e(%d+%.?%d*)")
	if s then
		return s, tonumber(season), number(episode)
	end
	-- 2x05
	s, _, season, episode = lower:find("%f[%w](%d%d?)x(%d%d%d?)%f[%W]")
	if s then
		return s, tonumber(season), number(episode)
	end
	-- " - 05", " - 05v2", " - 12.5"
	local from = 1
	while true do
		local a, b, ep = name:find(" %- (%d+%.?%d*)", from)
		if not a then
			break
		end
		local rest = name:sub(b + 1)
		if rest == "" or rest:find("^v%d") or rest:find("^ ") then
			if #ep <= 6 then
				return a, nil, number(ep)
			end
		end
		from = b + 1
	end
	-- E05, EP05, Ep.05, Episode 5
	for _, pattern in ipairs({
		"%f[%a]episode ?(%d+%.?%d*)",
		"%f[%a]ep%.? ?(%d+%.?%d*)",
		"%f[%a]e(%d+%.?%d*)%f[%W]",
	}) do
		s, _, episode = lower:find(pattern)
		if s then
			return s, nil, number(episode)
		end
	end
	-- 第05話, 第05话, 第05集
	for _, mark in ipairs({ "\232\169\177", "\232\175\157", "\233\155\134" }) do
		s, _, episode = name:find("\231\172\172(%d+)" .. mark)
		if s then
			return s, nil, number(episode)
		end
	end
	-- A trailing number, but not a year.
	s, _, episode = name:find(" #?(%d%d?%d?%d?)v?%d?$")
	if s and not (#episode == 4 and episode:find("^[12][09]")) then
		return s, nil, number(episode)
	end
	return nil
end

-- {title, season, episode} of a file name; season and episode may be nil.
function M.parse(path)
	local name = path:match("[^/\\]+$") or path
	local ext = name:match("%.([%w]+)$")
	if ext and EXTENSIONS[ext:lower()] then
		name = name:sub(1, -(#ext + 2))
	end
	-- Dots and underscores stand for spaces in scene names, but not inside numbers (12.5).
	if not name:find(" ") then
		name = name:gsub("(%d)%.(%d)%f[%D]", "%1\1%2"):gsub("%.", " "):gsub("\1", ".")
	end
	name = name:gsub("_", " ")
	-- Groups, hashes, years and encode notes in brackets.
	name = name:gsub("%b[]", " "):gsub("%b()", " ")
	name = name:gsub("\227\128\144.-\227\128\145", " ") -- 【…】
	local words = {}
	for word in name:gmatch("%S+") do
		if not is_noise(word) then
			words[#words + 1] = word
		end
	end
	name = table.concat(words, " ")

	local title_end, season, episode = find_episode(name)
	local title = title_end and name:sub(1, title_end - 1) or name
	title = trim(title:gsub("%s[%-~]%s*$", ""))

	local function cut(a, b)
		title = trim(title:sub(1, a - 1) .. " " .. title:sub(b + 1))
	end
	local lower = title:lower()
	local a, b, n = lower:find("%f[%w](%d%d?)[snrt][tdh] +season%f[%W]")
	if a then
		season = season or tonumber(n)
		cut(a, b)
	end
	lower = title:lower()
	a, b, n = lower:find("%f[%w]season ?(%d%d?)%f[%W]")
	if a then
		season = season or tonumber(n)
		cut(a, b)
	end
	a, _, n = title:find(" [Ss](%d%d?)$")
	if a then
		season = season or tonumber(n)
		title = trim(title:sub(1, a - 1))
	end
	a, _, n = title:find(" ([IV]+)$")
	if a and ROMAN[n] then
		season = season or ROMAN[n]
		title = trim(title:sub(1, a - 1))
	end
	title = title:gsub(" [12][09]%d%d$", ""):gsub("[%s%-:%.]+$", "")
	return { title = trim(title), season = season, episode = episode }
end

-- Lowercase letters and digits only: titles compared loosely (bytes above ASCII are kept).
function M.normalize(text)
	return (text:lower():gsub("[%s%p]", ""))
end

-- The season a card's title names (`2nd Season`, `Season 2`, `II`, a trailing `2`); else 1.
function M.season_of_title(title)
	local lower = title:lower()
	local n = lower:match("%f[%w](%d%d?)[snrt][tdh] +season%f[%W]")
		or lower:match("%f[%w]season ?(%d%d?)%f[%W]")
		or title:match("%f[%w]S(%d%d?)%f[%W]")
		or title:match(" (%d)$")
		or title:match("(%d%d?) ?\209\129\208\181\208\183\208\190\208\189") -- N сезон
		or title:match("\209\129\208\181\208\183\208\190\208\189 ?(%d%d?)") -- сезон N
	if n then
		return tonumber(n)
	end
	local roman = title:match(" ([IV]+)$")
	return ROMAN[roman or ""] or 1
end

-- The card among `cards` (a search's answers, best first) that a file of `title` and `season`
-- most likely is: a card of the right season first, then one whose title is the file's.
function M.pick_card(cards, title, season)
	local wanted = M.normalize(title)
	local best, best_score
	for rank, card in ipairs(cards) do
		local titles = {}
		for _, t in ipairs({ card.title, card.titleOriginal, card.titleEnglish }) do
			if type(t) == "string" and t ~= "" then
				titles[#titles + 1] = t
			end
		end
		local season_ok, exact, starts = false, false, false
		for _, t in ipairs(titles) do
			local n = M.normalize(t)
			if M.season_of_title(t) == (season or 1) then
				season_ok = true
			end
			if n == wanted then
				exact = true
			elseif #wanted > 2 and n:sub(1, #wanted) == wanted then
				starts = true
			end
		end
		local score = (season_ok and 4 or 0) + (exact and 2 or starts and 1 or 0) - (rank - 1) * 0.1
		if not best_score or score > best_score then
			best, best_score = card, score
		end
	end
	return best
end

return M

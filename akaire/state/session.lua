-- The file playing and what is known about it so far. Every file starts a new generation: work
-- begun for an earlier file holds its generation (`mine`) and drops its answer once it is stale.

local M = {
	-- { title, season, episode, card, releases, loaded = { path, release } }
	current = nil,
	generation = 0,
}

-- A new file, read from its name; returns its generation.
function M.start(parsed)
	M.generation = M.generation + 1
	M.current = { title = parsed.title, season = parsed.season, episode = parsed.episode }
	return M.generation
end

-- Whether another file has started since the generation `mine`.
function M.stale(mine)
	return mine ~= M.generation
end

return M

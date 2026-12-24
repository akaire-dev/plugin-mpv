-- akaire's public API, asked through curl. Every function here runs inside a flow (`async.run`)
-- and returns its answer, or nil and a problem to show.

local utils = require("mp.utils")
local async = require("net.async")
local config = require("state.config")
local text = require("core.text")

local VERSION = "1.0.0"
local API_URL = "https://api.akaire.pp.ua/v1"
local USER_AGENT = "akaire-mpv/" .. VERSION
-- An episode never has more releases than a few pages hold.
local MAX_PAGES = 4

local M = {}

local function curl(args)
    local command = { config.curl, "-sS", "-L", "--max-time", "30", "-A", USER_AGENT }
    for _, arg in ipairs(args) do
        command[#command + 1] = arg
    end
    return async.subprocess(command)
end

local function get(path)
    local args = { "-H", "Accept: application/json", "-w", "\n%{http_code}" }
    if config.api_key ~= "" then
        args[#args + 1] = "-H"
        args[#args + 1] = "X-API-Key: " .. config.api_key
    end
    args[#args + 1] = API_URL .. path

    local ok, out, err = curl(args)
    if not ok then
        return nil, "akaire не відповідає (" .. (err:gsub("%s+$", "")) .. ")"
    end
    local body, status = out:match("^(.*)\n(%d+)$")
    status = tonumber(status)
    local data = body and utils.parse_json(body)
    if status == 404 then
        return { data = {} }
    end
    if status == 401 then
        return nil, "akaire не прийняв ключ API: перевірте api_key у script-opts/akaire.conf"
    end
    if status ~= 200 or not data then
        local problem = data and data.error and data.error.message
        return nil, problem or ("akaire відповів " .. tostring(status))
    end
    return data
end

-- Every page of a list.
local function get_all(path)
    local items = {}
    local cursor = nil
    for _ = 1, MAX_PAGES do
        local page, problem = get(path .. (cursor and ("&cursor=" .. text.urlencode(cursor)) or ""))
        if not page then
            return nil, problem
        end
        for _, item in ipairs(page.data or {}) do
            items[#items + 1] = item
        end
        cursor = page.pagination and page.pagination.nextCursor
        if type(cursor) ~= "string" then
            break
        end
    end
    return items
end

-- The anime cards that answer to `query`.
function M.search_anime(query)
    local found, problem = get("/anime?q=" .. text.urlencode(query))
    if not found then
        return nil, problem
    end
    return found.data or {}
end

-- A card's releases of `episode`, or all of them when `episode` is nil.
function M.releases(card_id, episode)
    local path = "/anime/" .. text.urlencode(card_id) .. "/releases?limit=50"
    if episode then
        path = path .. "&episode=" .. text.number(episode)
    end
    return get_all(path)
end

-- Saves `url` (a subtitle or font file) to `path`, making its folders; returns (ok, problem).
function M.download(url, path)
    local ok, _, err = curl({ "--fail", "--create-dirs", "-o", path, url })
    return ok, err
end

return M

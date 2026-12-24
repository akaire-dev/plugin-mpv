-- A tiny test helper: `check` compares deeply and counts failures, `done` reports them.

local M = { failures = 0 }

local function same(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in pairs(a) do
		if not same(v, b[k]) then
			return false
		end
	end
	for k in pairs(b) do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local function show(value)
	if type(value) ~= "table" then
		return string.format("%q", tostring(value))
	end
	local keys = {}
	for k in pairs(value) do
		keys[#keys + 1] = tostring(k)
	end
	table.sort(keys)
	local parts = {}
	for _, k in ipairs(keys) do
		local v = value[k] ~= nil and value[k] or value[tonumber(k)]
		parts[#parts + 1] = k .. "=" .. show(v)
	end
	return "{" .. table.concat(parts, ", ") .. "}"
end

function M.check(name, got, want)
	if not same(got, want) then
		M.failures = M.failures + 1
		print("FAIL " .. name .. ": got " .. show(got) .. ", want " .. show(want))
	end
end

return M

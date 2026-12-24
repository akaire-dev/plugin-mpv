local releases = require("core.releases")
local check = require("check").check

local team = { id = "r1", team = { id = "t1", name = "Шістнадцять кадрів" }, downloadCount = 3, publishedAt = "2" }
local person = { id = "r2", uploader = { id = "u1", username = "oksana" }, label = "BD", version = 2, downloadCount = 30, publishedAt = "1" }
local newer = { id = "r3", team = { id = "t2", name = "Інші" }, downloadCount = 3, publishedAt = "3" }
local nobody = { id = "r4" }

check("author team", releases.author(team), "Шістнадцять кадрів")
check("author uploader", releases.author(person), "oksana")
check("author none", releases.author(nobody), "akaire")
check("key team", releases.author_key(team), "team:t1")
check("key uploader", releases.author_key(person), "user:u1")
check("key none", releases.author_key(nobody), nil)
check("describe", releases.describe(person), "oksana · BD · v2")
check("describe plain", releases.describe(team), "Шістнадцять кадрів")

local function ids(list)
	local out = {}
	for i, r in ipairs(list) do
		out[i] = r.id
	end
	return out
end
check("sort downloads then newest", ids(releases.sort({ team, nobody, person, newer })), { "r2", "r3", "r1", "r4" })
check("sort preferred first", ids(releases.sort({ team, person, newer }, "team:t1")), { "r1", "r2", "r3" })

local film = { id = "f1" }
local short = { id = "f2", episode = 1 }
check("films kept", ids(releases.films({ short, film })), { "f1" })
check("films none", ids(releases.films({ short })), { "f2" })

local named = { id = "r5", episode = 5, anime = { title = "Фрірен: Та, що проводжає" }, team = { id = "t", name = "Команда" } }
check("file name", releases.file_name(named, "ass"), "Фрірен Та, що проводжає - 05 [Команда].uk.ass")
check("file name film", releases.file_name({ id = "x", anime = { title = "Твоє ім'я" } }, "srt"), "Твоє ім'я [akaire].uk.srt")
check("file name long episode", releases.file_name({ id = "x", episode = 1100, anime = { title = "One Piece" } }, "ass"), "One Piece - 1100 [akaire].uk.ass")

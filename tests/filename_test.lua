local f = require("core.filename")
local check = require("check").check

check("fansub", f.parse("[SubsPlease] Sousou no Frieren - 05 (1080p) [ABCD1234].mkv"), { title = "Sousou no Frieren", episode = 5 })
check("season words", f.parse("/media/[Erai-raws] Kusuriya no Hitorigoto 2nd Season - 03v2 [1080p][HEVC].mkv"), { title = "Kusuriya no Hitorigoto", season = 2, episode = 3 })
check("half episode", f.parse("[Group] Kimetsu no Yaiba - 12.5 [BD 1080p].mkv"), { title = "Kimetsu no Yaiba", episode = 12.5 })
check("scene", f.parse("Frieren.Beyond.Journeys.End.S01E05.1080p.WEB-DL.mkv"), { title = "Frieren Beyond Journeys End", season = 1, episode = 5 })
check("underscores", f.parse("Spy_x_Family_Season_2_EP07.mp4"), { title = "Spy x Family", season = 2, episode = 7 })
check("roman", f.parse("Mob Psycho 100 III - 01.mkv"), { title = "Mob Psycho 100", season = 3, episode = 1 })
check("japanese", f.parse("C:\\Anime\\Shingeki no Kyojin 第05話.mkv"), { title = "Shingeki no Kyojin", episode = 5 })
check("film", f.parse("[Group] Kimi no Na wa. (2016) [BD 1080p].mkv"), { title = "Kimi no Na wa" })
check("trailing", f.parse("One Piece 1100.mkv"), { title = "One Piece", episode = 1100 })
check("hyphen title", f.parse("[Group] Re-Zero kara Hajimeru - 03.mkv"), { title = "Re-Zero kara Hajimeru", episode = 3 })

check("season of 2nd", f.season_of_title("Kusuriya no Hitorigoto 2nd Season"), 2)
check("season of ua", f.season_of_title("Монолог травниці - 2 сезон"), 2)
check("season of word", f.season_of_title("Spy x Family Season 2"), 2)
check("season of roman", f.season_of_title("Mob Psycho 100 III"), 3)
check("season of none", f.season_of_title("Sousou no Frieren"), 1)

local cards = {
	{ id = "a", title = "Монолог травниці", titleOriginal = "Kusuriya no Hitorigoto" },
	{ id = "b", title = "Монолог травниці - 2 сезон", titleOriginal = "Kusuriya no Hitorigoto 2nd Season" },
}
check("pick 2", f.pick_card(cards, "Kusuriya no Hitorigoto", 2).id, "b")
check("pick 1", f.pick_card(cards, "Kusuriya no Hitorigoto", nil).id, "a")
check("pick none", f.pick_card({}, "x", nil), nil)

-- The script's settings, read from script-opts/akaire.conf.

local options = require("mp.options")

local config = {
	-- Optional (akaire → Налаштування → Ключі API): requests then count against the account
	-- (600 a minute) instead of the address (60).
	api_key = "",
	-- Look subtitles up when a file starts.
	auto = true,
	-- Leave files that already have a Ukrainian subtitle track alone.
	skip_if_ukrainian = true,
	-- ass (styled, with signs) or srt.
	format = "ass",
	-- Put the release's fonts where mpv's libass reads them (sub-fonts-dir, else ~~/fonts).
	fonts = true,
	-- Where fonts go instead, if set.
	fonts_dir = "",
	-- The command for HTTP requests.
	curl = "curl",
}

options.read_options(config, "akaire")

return config

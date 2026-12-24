local text = require("core.text")
local check = require("check").check

check("urlencode", text.urlencode("Фрірен & co/2"), "%D0%A4%D1%80%D1%96%D1%80%D0%B5%D0%BD%20%26%20co%2F2")
check("urlencode plain", text.urlencode("abc-_.~"), "abc-_.~")
check("whole number", text.number(5), "5")
check("half number", text.number(12.5), "12.5")
check("safe name", text.safe_name(' Re:Zero / "Ep" 5? '), "Re Zero Ep 5")

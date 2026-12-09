local tools = require("tools")
local data = dofile("data.lua")

local template_char = [[
(CHARACTER H %s
    (MAP
        (SELECTFONT D 0)
        (SETCHAR H %s)
        )
    )
]]

local CODESPACE = [[
    (CTRANGE H 3041 H 3096)
    (CTRANGE H 30A1 H 30F6)
    (CTRANGE H 220000 H 25E6E5)]]

local output = {}
local function make_zvp(tfm_prefix, zvp_name)
    local unicode
    local internal_code

    for _, dir in ipairs({"yoko", "tate"}) do
        output = tools.zvp_header(dir, tfm_prefix, zvp_name, CODESPACE)

        if     dir == "yoko" then
            dir = "-h"
        elseif dir == "tate" then
            dir = "-v"
        end

        for _, item in ipairs(data.kana_data) do
            unicode = tools.utf8_to_unicode(item.char)
            if item.nigori ~= "@" then
                internal_code = ((0x3099 - 0x3099) << 17) + 0x220000 + unicode
                table.insert(output, string.format(template_char, string.format("%04X", internal_code), item.nigori))
            end
            if item.hannigori ~= "@" then
                internal_code = ((0x309A - 0x3099) << 17) + 0x220000 + unicode
                table.insert(output, string.format(template_char, string.format("%04X", internal_code), item.hannigori))
            end
        end

        tools.write_file(zvp_name .. dir .. ".zvp", output)
    end
end




make_zvp("uprml", "uprml-PUA")

-- tools.copy_tfm("")

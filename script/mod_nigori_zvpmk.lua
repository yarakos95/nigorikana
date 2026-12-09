
local tools = require("tools")
local data = require("data")

local template_char = [[
(CHARACTER H %s
    (MAP
        (SELECTFONT D 0)
        (PUSH)%s
        (SETCHAR H %s)
        (POP)%s
        (MOVERIGHT R %s)
        (MOVEDOWN R %s)
        (SETCHAR H %s)
        )
    )
]]

local CODESPACE = [[
    (CTRANGE H 3041 H 3096)
    (CTRANGE H 30A1 H 30F6)
    (CTRANGE H 220000 H 25E6E5)]]

local function make_zvp(tfm_prefix, zvp_name)
    local dir
    local MOVERIGHT
    local MOVEDOWN
    local MOVEDIR
    local combine_char
    local output = {}
    local hex_unicode
    local char_unicode
    local internal_code
    local shift_prop
    local kogaki_scale_prop

    for _, dir_name in ipairs({"yoko", "tate"}) do
        output = tools.zvp_header(dir_name, tfm_prefix, zvp_name, CODESPACE, data.kogaki.shrink_ratio)

        if     dir_name == "yoko" then
            dir = "-h"
            MOVEDIR = "MOVELEFT"
        elseif dir_name == "tate" then
            dir = "-v"
            MOVEDIR = "MOVEDOWN"
        end

        if     string.find(zvp_name, "nigorikana") then
            combine_char = "3099"
            function Calc_internal_code(unicode)
                unicode = tonumber(unicode)
                return ((0x3099 - 0x3099) << 17) + 0x220000 + unicode
            end
        elseif string.find(zvp_name, "hannigorikana") then
            combine_char = "309A"
            function Calc_internal_code(unicode)
                unicode = tonumber(unicode)
                return ((0x309A - 0x3099) << 17) + 0x220000 + unicode
            end
        end

        for _, item in ipairs(data.kana_data) do
            hex_unicode   = tools.utf8_to_unicode(item.char)
            char_unicode  = string.format("%04X", hex_unicode)
            internal_code = Calc_internal_code(hex_unicode)

            if item.shift ~= 0 then
                shift_prop = string.format("\n        (%s R %s)", MOVEDIR, item.shift)
            else
                shift_prop = ""
            end

            if dir_name == "tate" then
                item.mark.xshift, item.mark.yshift = -item.mark.yshift, item.mark.xshift
            end
            MOVERIGHT = tostring(data.default[dir_name].MOVERIGHT - item.mark.xshift)
            MOVEDOWN  = tostring(data.default[dir_name].MOVEDOWN  + item.mark.yshift)

            if data.small_char[item.char] then
                kogaki_scale_prop = "\n        (SELECTFONT D 1)"
            else
                kogaki_scale_prop = ""
            end

            table.insert(
                output,
                string.format(
                    template_char,
                    string.format("%04X", internal_code),
                    shift_prop,
                    char_unicode,
                    kogaki_scale_prop,
                    MOVERIGHT,
                    MOVEDOWN,
                    combine_char
                )
            )
        end

        tools.write_file(zvp_name .. dir .. ".zvp", output)
    end
end


local tfm_prefix = "uprml"
for _, zvp_name in ipairs({"mod-nigorikana", "mod-hannigorikana"}) do
    make_zvp(tfm_prefix, zvp_name)
end

-- tools.copy_tfm(tfm_prefix)

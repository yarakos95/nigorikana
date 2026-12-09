local template_header = [[
(VTITLE )
(FAMILY %s)
(FACE F MRR)
(CODINGSCHEME TEX KANJI TEXT)
(DESIGNSIZE R 10.0)
(CHECKSUM O 0)
(CODESPACE
%s
    )
(MAPFONT D 0
    (FONTNAME %s)
    (FONTCHECKSUM O 0)
    (FONTAT R 1.0)
    (FONTDSIZE R 10.0)
    )
(MAPFONT D 1
    (FONTNAME %s)
    (FONTCHECKSUM O 0)
    (FONTAT R %s)
    (FONTDSIZE R 10.0)
    )
(TYPE D 0
    (CHARWD R 1.0)
    (CHARHT R %s)
    (CHARDP R %s)
    (MAP
        (SELECTFONT D 0)
        (SETCHAR)
        )
    )
]]


local tools = {}

---@param dir string  組方向： "yoko" or "tate"
---@param tfm_prefix string  参照する TFM のプレフィックス
---@param zvp_name string  書き出す ZVP の名前
---@param CODESPACE string
---@return table
function tools.zvp_header(dir, tfm_prefix, zvp_name, CODESPACE, kogaki_scale_prop)
    local header = {}
    local CHARHT
    local CHARDP
    local FAMILY
    FAMILY = string.upper(string.gsub(zvp_name .. " " .. dir, "[_-]", " "))
    if dir == "yoko" then
        dir = "-h"
        CHARHT = "0.88"
        CHARDP = "0.12"
    elseif dir == "tate" then
        dir = "-v"
        CHARHT = "0.5"
        CHARDP = "0.5"
        table.insert(header, "(DIRECTION TATE)\n")
    end
    table.insert(header, string.format(template_header, FAMILY, CODESPACE, tfm_prefix .. dir, tfm_prefix .. dir, kogaki_scale_prop, CHARHT, CHARDP))
    return header
end

---
---@param filename string
---@param content table
---@return boolean|string?, nil
function tools.write_file(filename, content)
    local zvp_content
    local file, err = io.open(filename, "w")
    if not file then
        return nil, err
    end

    zvp_content = table.concat(content, "")
    local success, write_err = file:write(zvp_content)
    if not success then
        file:close()
        return nil, write_err
    end

    local close_success, close_err = file:close()
    if not close_success then
        return nil, close_err
    end

    return true
end

---文字から Unicode 値の変換
---@param char string  1 文字のみ
---@return string
---@return nil
function tools.utf8_to_unicode(char)
    local b1, b2, b3, b4 = char:byte(1, 4)
    local codepoint

    if b1 < 0x80 then
        codepoint =  b1
    elseif b1 < 0xE0 then
        codepoint =  (b1 - 0xC0) * 0x40
            + (b2 - 0x80)
    elseif b1 < 0xF0 then
        codepoint =  (b1 - 0xE0) * 0x1000
            + (b2 - 0x80) * 0x40
            + (b3 - 0x80)
    elseif b1 < 0xF8 then
        codepoint =  (b1 - 0xF0) * 0x40000
            + (b2 - 0x80) * 0x1000
            + (b3 - 0x80) * 0x40
            + (b4 - 0x80)
    else
        return nil
    end
    return "0x" .. string.format("%04X", codepoint)
end

---uprml.tfm のコピー
---@param prefix string  コピー先のファイル名（組方向なし）
---@return boolean|nil
---@return string?
function tools.copy_tfm(prefix)
    print("Copy tfm file:")
    for _, dir in ipairs({"-h", "-v"}) do
        local pipe = io.popen("kpsewhich uprml" .. dir .. ".tfm")
        if not pipe then
            return nil, "Failed to execute kpsewhich"
        end

        local source = pipe:read("*l")
        pipe:close()
        if not source or source == "" then
            return nil, "TFM file not found: " .. prefix
        end

        local input = io.open(source, "rb")
        if not input then
            return nil, "Failed to open: " .. source
        end

        print(" * uprml" .. dir .. ".tfm" .. " (" .. source .. ")")

        local destination = prefix .. dir .. ".tfm"
        local output = io.open(destination, "wb")
        if not output then
            input:close()
            return nil, "Failed to create: " .. destination
        end

        output:write(input:read("*a"))

        input:close()
        output:close()
        print("     --> " .. prefix .. dir .. ".tfm")
    end
    return true
end


-- function tools.make_map(prefix)
--     local map_line = {}
--     for _, dir in ipairs({"-h", "-v"}) do
--         table.insert(map_line, prefix .. dir .. "    " .. "UniJIS-UTF16" .. dir:upper() .. "    HaranoAjiGothic-regular.otf")
--     end
--     tools.write_file(prefix .. ".map", table.concat(map_line, "\n"))
-- end

return tools

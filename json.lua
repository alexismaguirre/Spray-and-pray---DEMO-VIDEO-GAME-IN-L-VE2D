local json = {}

function json.encode(tbl)
    local result = "{"
    for k,v in pairs(tbl) do
        local key = string.format("%q", k)
        local value = ""
        if type(v) == "boolean" then
            value = tostring(v)
        elseif type(v) == "string" then
            value = string.format("%q", v)
        elseif type(v) == "number" then
            value = tostring(v)
        else
            error("Unsupported value type: " .. type(v))
        end
        result = result .. key .. ":" .. value .. ","
    end
    if result:sub(-1) == "," then
        result = result:sub(1, -2)
    end
    result = result .. "}"
    return result
end

function json.decode(str)
    local tbl = {}
    for k, v in string.gmatch(str, '"(.-)":(.-)[,}]') do
        if v == "true" then
            tbl[k] = true
        elseif v == "false" then
            tbl[k] = false
        elseif tonumber(v) then
            tbl[k] = tonumber(v)
        elseif v:match('^".-"$') then
            tbl[k] = v:sub(2, -2)
        end
    end
    return tbl
end

return json


local M = {}

function M.trim(str)
    return str:gsub("^%s+", ""):gsub("%s+$", "")
end

function M.is_white_space(str)
    return str:gsub("%s", "") == ""
end

return M

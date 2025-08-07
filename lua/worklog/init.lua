local Path = require('plenary.path')
local Scandir = require('plenary.scandir')
local Ui = require('worklog.ui')
-- local List = require('worklog.list')

-- local WorklogGroup = vim.api.nvim_create_augroup("Worklog", {})

local Worklog = {}

Worklog.__index = Worklog


M.setup = function(config)
    local worklog_path = config.dir or vim.fn.stdpath('data') .. '/worklog'
    local path = Path:new(worklog_path)

    if not path:exists() then
        path:mkdir({mode = 493})
    end
    M._path = path

    -- TODO JH scan files in the worklog directory

    return M
end

M.list = function(opts)
    return Scandir.scan_dir(string.format("%s/", M._path), {hidden=false, add_dirs=false, depth=0})
end

M.daily_log = function(opts)
    local cur_time = os.time()
    if opts.date == 'today' then
        return M._path:joinpath('wl-' .. os.date("%y-%m-%d", cur_time) .. '.md')
    end
end

M._todays_log = function()
    local cur_time = os.time()
    return M._path:joinpath('wl-' .. os.date("%y-%m-%d", cur_time) .. '.md')
end

---@param opts any
M.open = function(opts)
    if opts.create == true then
        local cur_time = os.time()
        local wl_filename = 'wl-' .. os.date("%y-%m-%d", cur_time) .. '.md'
        local wl_fullpath = string.format("%s/%s", M._path, wl_filename)
        local wl_file = Path:new(wl_fullpath)

        if not wl_file:exists() then
            wl_file:write("# TEST WORKLOG", "w")
        else
            -- TODO JH figure out what all these functions do
            local bufnr = vim.fn.bufnr(wl_fullpath)
            if bufnr == -1 then
                bufnr = vim.fn.bufnr(wl_fullpath, true)
            end
            if not vim.api.nvim_buf_is_loaded(bufnr) then
                vim.fn.bufload(bufnr)
                vim.api.nvim_set_option_value("buflisted", true, {
                    buf = bufnr,
                })
            end
            vim.cmd("vsplit")
            vim.api.nvim_set_current_buf(bufnr)
        end

    else
        return M.open_latest()
    end
end

M.open_daily = function(log, opts)
    log = log or M._todays_log()

    local log_path = nil
    if type(log) == string then
        log_path = M._path:joinpath(log)
    elseif Path.is_path(log) then
        log_path = log
    end

    if not log_path:exists() then
        log_path:write("# WORKLOG", "w")
    end

    -- TODO JH figure out what all these functions do
    local bufnr = vim.fn.bufnr(log_path.filename)
    if bufnr == -1 then
        bufnr = vim.fn.bufnr(log_path.filename, true)
    end
    if not vim.api.nvim_buf_is_loaded(bufnr) then
        vim.fn.bufload(bufnr)
        vim.api.nvim_set_option_value("buflisted", true, {
            buf = bufnr,
        })
    end
    vim.cmd("vsplit")
    vim.api.nvim_set_current_buf(bufnr)
end


M.open_latest = function(opts)

end

----------- LIST ---------------------------

local WorklogList = {}

WorklogList.__index = WorklogList
function WorklogList:new(config, name, items)
    return setmetatable({
        items = items,
        config = config,
        name = name,
        _index = 1,
    }, self)
end

function WorklogList:select(index, options)
    local item = self.items[index]
    if item or self.config.select_with_nil then
        self.config.select(item, self, options)
    end
end

function WorklogList:display()
    local out = {}
    for _, v in ipairs(self.items) do
        table.insert(out, self.config.display(v))
    end

    return out
end


-- M.setup({}).open({create = true})
-- M.setup({}).list({})

-- TODO JH remove this
-- M.setup({}).open_daily()

M = M.setup({})

local worklist = WorklogList:new({}, "test", M.list())

local ui = Ui:new()
ui:toggle(worklist)

M.ui = ui

return M

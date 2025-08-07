local Buffer = require("worklog.buffer")

local function toggle_config(config)
    return vim.tbl_extend("force", {
        ui_fallback_width = 69,
        ui_width_ratio = 0.6,
    }, config or {})
end

local WorklogUI = {}

-- what is the purpose of this??
WorklogUI.__index = WorklogUI

function WorklogUI:new(settings)
    return setmetatable({
        win_id = nil,
        bufnr = nil,
        active_list = nil,
        settings = settings
    }, self)
end

function WorklogUI:close_menu()
    print("close_menu")
    if self.closing then
        print("already closing")
        return
    end

    P(self)

    self.closing = true

    if self.bufnr ~= nil and vim.api.nvim_buf_is_valid(self.bufnr) then
        vim.api.nvim_buf_delete(self.bufnr, { force = true })
    end

    if self.wind_id ~= nil and vim.api.nvim_win_is_valid(self.win_id) then
        vim.api.nvim_win_close(self.win_id, true)
    end

    self.active_list = nil
    self.win_id = nil
    self.bufnr = nil
    self.closing = false
end

function WorklogUI:_create_window(toggle_opts)
    local win = vim.api.nvim_list_uis()

    local width = toggle_opts.ui_fallback_width

    if #win > 0 then
        width = math.floor(win[1].width * toggle_opts.ui_width_ratio)
    end

    if toggle_opts.ui_max_width and width > toggle_opts.ui_max_width then
        width = toggle_opts.ui_max_width
    end

    local height = 8
    local bufnr = vim.api.nvim_create_buf(false, true) -- WHAT is false, true doing?
    local win_id = vim.api.nvim_open_win(bufnr, true, {
        relative = "editor", -- what are the other options
        title = toggle_opts.title or "Worklog",
        title_pos = toggle_opts.title_pos or "left",
        row = math.floor(((vim.o.lines - height) / 2) - 1),
        col = math.floor((vim.o.columns - width) / 2),
        width = width,
        height = height,
        style = "minimal",
        border = toggle_opts.border or "single",
    })

    if win_id == 0 then
        self.bufnr = bufnr
        self:close_menu()
        error("Failed to create window")
    end

    Buffer.setup_autocmds_and_keymaps(bufnr)

    self.win_id = win_id
    vim.api.nvim_set_option_value("number", true, {
        win = win_id,
    })

    return win_id, bufnr
end

function WorklogUI:toggle(files, opts)
    opts = toggle_config(opts)
    if files == nil or self.win_id ~= nil then
        self:close_menu()
        return
    end

    -- useful for logging/extensions
    -- local current_file = vim.api.nvim_buf_get_name(0)

    local win_id, bufnr = self:_create_window(opts)

    self.win_id = win_id
    self.bufnr = bufnr
    self.active_list = files

    local contents = {}
    -- TODO JH move this into the list object??
    -- List object should be some sort of worklog initialized 
    -- from the files in the directory
    for _, v in ipairs(self.active_list.items) do
        table.insert(contents, v)
    end
    vim.api.nvim_buf_set_lines(self.bufnr, 0, -1, false, contents)
end

function WorklogUI:select_menu_item(options)
    local idx = vim.fn.line(".")

    local list = Buffer.get_contents(self.bufnr)
--    self.active_list:resolve_displayed(list)

    list = self.active_list
    self:close_menu()
    list:select(idx, options)
end

function WorklogUI:configure(settings)
    self.settings = settings
end

return WorklogUI

local utils = require("worklog.utils")

local M = {}

local WorklogGroup = vim.api.nvim_create_augroup("Worklog", {})

local WORKLOG_MENU = "__worklog-menu__"
local worklog_menu_id = math.random(10000000)

local function get_worklog_menu_name()
    worklog_menu_id = worklog_menu_id + 1
    return WORKLOG_MENU .. worklog_menu_id
end

function M.run_select_command()
    print("run_select_command")
    local worklog = require("worklog")
    worklog.ui:select_menu_item()
end

function M.run_toggle_command(key)
    print("run_toggle_command - " .. key)
    local worklog = require("worklog")
    worklog.ui:toggle()
end

function M.get_contents(bufnr)
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, true)
    local indices = {}

    for _, line in pairs(lines) do
        if not utils.is_white_space(line) then
            table.insert(indices, line)
        end
    end

    return indices
end

function M.set_contents(bufnr, contents)
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, true, contents)
end

function M.setup_autocmds_and_keymaps(bufnr)
    local curr_file = vim.api.nvim_buf_get_name(0)
    local cmd = string.format(
        "autocmd Filetype worklog "
            .. "let path = '%s' | call clearmatches() | "
            -- move the cursor to the line containing the current filename
            .. "call search('\\V'.path.'\\$') | "
            -- add a hl group to that line
            .. "call matchadd('WorklogCurrentFile', '\\V'.path.'\\$')",
        curr_file:gsub("\\", "\\\\")
    )
    vim.cmd(cmd)

    if vim.api.nvim_buf_get_name(bufnr) == "" then
        vim.api.nvim_buf_set_name(bufnr, get_worklog_menu_name())
    end

    vim.api.nvim_set_option_value("filetype", "worklog", {
        buf = bufnr,
    })
    vim.api.nvim_set_option_value("buftype", "acwrite", { buf = bufnr })
    vim.keymap.set("n", "q", function()
        M.run_toggle_command("q")
    end, { buffer = bufnr, silent = true })

    vim.keymap.set("n", "<Esc>", function()
        M.run_toggle_command("Esc")
    end, { buffer = bufnr, silent = true })

    vim.keymap.set("n", "<CR>", function()
        M.run_select_command()
    end, { buffer = bufnr, silent = true })

    vim.api.nvim_create_autocmd({ "BufLeave" }, {
        group = WorklogGroup,
        buffer = bufnr,
        callback = function()
            vim.schedule(function()
                require('worklog').ui:toggle()
            end)
        end,
    })

end

return M

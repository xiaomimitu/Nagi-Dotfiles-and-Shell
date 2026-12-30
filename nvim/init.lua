-- nagi Neovim rice, no plugins
vim.g.mapleader = " "
local o = vim.opt
o.number, o.relativenumber, o.cursorline = true, true, true
o.expandtab, o.shiftwidth, o.tabstop = true, 4, 4
o.ignorecase, o.smartcase = true, true
o.termguicolors, o.undofile = true, true
o.scrolloff, o.signcolumn = 6, "yes"
o.clipboard = "unnamedplus"
o.laststatus, o.showmode = 3, false
o.splitright, o.splitbelow = true, true
o.fillchars = { eob = " " }

vim.cmd.colorscheme("nagi")

local modes = { n = "NORMAL", i = "INSERT", v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK", c = "COMMAND", R = "REPLACE", t = "TERM" }
function _G.nagi_mode()
    local m = vim.fn.mode()
    return modes[m] or m
end
o.statusline = "%#NagiMode# ><> %{v:lua.nagi_mode()} %#StatusLine#  %f %m%=%y  %l:%c  %p%% "

local map = vim.keymap.set
map("n", "<leader>w", "<cmd>write<cr>")
map("n", "<leader>q", "<cmd>quit<cr>")
map("n", "<leader>e", "<cmd>Explore<cr>")
map("n", "<leader>/", "<cmd>nohlsearch<cr>")
for _, k in ipairs({ "h", "j", "k", "l" }) do
    map("n", "<C-" .. k .. ">", "<C-w>" .. k)
end

vim.api.nvim_create_autocmd("TextYankPost", { callback = function() vim.hl.on_yank() end })
-- pick up a theme change when you come back to the window
vim.api.nvim_create_autocmd("FocusGained", { callback = function() vim.cmd.colorscheme("nagi") end })

-- start screen
vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        if vim.fn.argc() > 0 or vim.api.nvim_buf_get_name(0) ~= "" or vim.api.nvim_buf_line_count(0) > 1 then
            return
        end
        local art = { "><(((º>", "~~~~~~~~~~~", "n a g i", "", "space e  files      :q  quit" }
        local lines = {}
        for _ = 1, math.max(0, math.floor((vim.o.lines - #art) / 2) - 2) do
            table.insert(lines, "")
        end
        for _, l in ipairs(art) do
            local pad = math.max(0, math.floor((vim.o.columns - vim.fn.strdisplaywidth(l)) / 2))
            table.insert(lines, string.rep(" ", pad) .. l)
        end
        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.bo[buf].modifiable, vim.bo[buf].bufhidden = false, "wipe"
        vim.api.nvim_set_current_buf(buf)
        vim.wo.number, vim.wo.relativenumber, vim.wo.cursorline = false, false, false
        vim.api.nvim_create_autocmd("BufLeave", {
            buffer = buf,
            once = true,
            callback = function() vim.wo.number, vim.wo.relativenumber, vim.wo.cursorline = true, true, true end,
        })
    end,
})

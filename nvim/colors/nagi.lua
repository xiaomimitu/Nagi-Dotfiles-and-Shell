-- colours come from the current nagi theme
local state = (vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")) .. "/nagi/theme.json"
local c = {
    background = "#1d1511", surface = "#32231b", foreground = "#f1e9e4", muted = "#bba89c",
    accent = "#f49f71", accent2 = "#e2ea86", error = "#ff7b7b", onAccent = "#1d1511",
}
local mode = "dark"
local f = io.open(state)
if f then
    local ok, data = pcall(vim.json.decode, f:read("*a"))
    f:close()
    if ok and data.colors then
        c, mode = data.colors, data.mode or "dark"
    end
end

vim.o.background = mode
vim.cmd("highlight clear")
vim.g.colors_name = "nagi"

local function hi(group, spec)
    vim.api.nvim_set_hl(0, group, spec)
end
-- no background on Normal so kitty's transparency and blur show through
hi("Normal", { fg = c.foreground })
hi("NormalFloat", { fg = c.foreground, bg = c.surface })
hi("FloatBorder", { fg = c.accent, bg = c.surface })
hi("Comment", { fg = c.muted, italic = true })
hi("Constant", { fg = c.accent2 })
hi("String", { fg = c.accent2 })
hi("Identifier", { fg = c.foreground })
hi("Function", { fg = c.accent, bold = true })
hi("Statement", { fg = c.accent })
hi("Operator", { fg = c.muted })
hi("PreProc", { fg = c.accent })
hi("Type", { fg = c.accent2, bold = true })
hi("Special", { fg = c.accent })
hi("Title", { fg = c.accent, bold = true })
hi("Directory", { fg = c.accent })
hi("LineNr", { fg = c.muted })
hi("CursorLineNr", { fg = c.accent, bold = true })
hi("CursorLine", { bg = c.surface })
hi("Visual", { fg = c.onAccent, bg = c.accent })
hi("Search", { fg = c.onAccent, bg = c.accent2 })
hi("IncSearch", { fg = c.onAccent, bg = c.accent })
hi("Pmenu", { fg = c.foreground, bg = c.surface })
hi("PmenuSel", { fg = c.onAccent, bg = c.accent })
hi("StatusLine", { fg = c.foreground, bg = c.surface })
hi("StatusLineNC", { fg = c.muted, bg = c.surface })
hi("NagiMode", { fg = c.onAccent, bg = c.accent, bold = true })
hi("WinSeparator", { fg = c.surface })
hi("MatchParen", { fg = c.accent2, bold = true, underline = true })
hi("NonText", { fg = c.muted })
hi("EndOfBuffer", { fg = c.muted })
hi("ErrorMsg", { fg = c.error })
hi("DiagnosticError", { fg = c.error })
hi("DiagnosticWarn", { fg = c.accent2 })
hi("DiagnosticInfo", { fg = c.accent })

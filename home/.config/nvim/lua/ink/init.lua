-- Ink colorscheme: every color comes from lua/ink/palette.lua, which Noctalia
-- regenerates from ~/.config/noctalia/palettes/<active>.json. Edit the palette,
-- not this file. Running nvim instances reload on palette change (fs watcher)
-- and on FocusGained.
local M = {}

M.palette_path = vim.fn.stdpath("config") .. "/lua/ink/palette.lua"

local function hex2rgb(h)
  h = h:gsub("#", "")
  return tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16)
end

-- mix(a, b, t): t=0 -> a, t=1 -> b
local function mix(a, b, t)
  local r1, g1, b1 = hex2rgb(a)
  local r2, g2, b2 = hex2rgb(b)
  local function ch(x, y) return math.floor(x + (y - x) * t + 0.5) end
  return string.format("#%02x%02x%02x", ch(r1, r2), ch(g1, g2), ch(b1, b2))
end

function M.palette()
  local ok, p = pcall(dofile, M.palette_path)
  if ok and type(p) == "table" then return p end
  vim.notify("ink: cannot read " .. M.palette_path, vim.log.levels.WARN)
  return nil
end

function M.highlights(p)
  local t = p.term
  local c = {
    bg = p.surface, bg_alt = p.surface_low, bg_float = p.surface_container,
    bg_hl = p.surface_high, bg_sel = t.selection_bg, border = p.outline_variant,
    fg = p.on_surface, fg_dim = p.on_surface_variant, fg_mute = t.bright_black,
    accent = p.primary, accent2 = p.tertiary, neutral = p.secondary,
    red = t.red, green = t.green, yellow = t.yellow, blue = t.blue,
    magenta = t.magenta, cyan = t.cyan, orange = t.bright_yellow,
    err = p.error, warn = t.yellow, info = t.blue, hint = t.cyan, ok = t.green,
  }
  local function tint(col, amt) return mix(c.bg, col, amt or 0.18) end

  local h = {
    -- editor UI
    Normal = { fg = c.fg, bg = c.bg },
    NormalNC = { fg = c.fg, bg = c.bg },
    NormalFloat = { fg = c.fg, bg = c.bg_float },
    FloatBorder = { fg = c.border, bg = c.bg_float },
    FloatTitle = { fg = c.accent, bg = c.bg_float, bold = true },
    ColorColumn = { bg = c.bg_alt },
    Conceal = { fg = c.fg_mute },
    Cursor = { fg = c.bg, bg = c.accent },
    lCursor = { link = "Cursor" },
    CursorIM = { link = "Cursor" },
    CursorLine = { bg = c.bg_alt },
    CursorColumn = { bg = c.bg_alt },
    CursorLineNr = { fg = c.accent, bold = true },
    LineNr = { fg = c.fg_mute },
    LineNrAbove = { link = "LineNr" },
    LineNrBelow = { link = "LineNr" },
    SignColumn = { bg = c.bg },
    FoldColumn = { fg = c.fg_mute, bg = c.bg },
    Folded = { fg = c.fg_dim, bg = c.bg_float },
    VertSplit = { fg = c.border },
    WinSeparator = { fg = c.border },
    EndOfBuffer = { fg = c.bg },
    NonText = { fg = c.border },
    Whitespace = { fg = c.border },
    SpecialKey = { fg = c.fg_mute },
    Visual = { bg = c.bg_sel },
    VisualNOS = { bg = c.bg_sel },
    Search = { fg = c.bg, bg = c.accent2 },
    IncSearch = { fg = c.bg, bg = c.accent },
    CurSearch = { link = "IncSearch" },
    Substitute = { fg = c.bg, bg = c.red },
    MatchParen = { fg = c.accent, bold = true, underline = true },
    Pmenu = { fg = c.fg, bg = c.bg_float },
    PmenuSel = { fg = c.fg, bg = c.bg_hl, bold = true },
    PmenuSbar = { bg = c.bg_float },
    PmenuThumb = { bg = c.border },
    PmenuKind = { fg = c.accent, bg = c.bg_float },
    PmenuExtra = { fg = c.fg_dim, bg = c.bg_float },
    WildMenu = { link = "PmenuSel" },
    StatusLine = { fg = c.fg_dim, bg = c.bg_alt },
    StatusLineNC = { fg = c.fg_mute, bg = c.bg_alt },
    TabLine = { fg = c.fg_dim, bg = c.bg_alt },
    TabLineFill = { bg = c.bg_alt },
    TabLineSel = { fg = c.fg, bg = c.bg, bold = true },
    WinBar = { fg = c.fg_dim, bg = c.bg },
    WinBarNC = { fg = c.fg_mute, bg = c.bg },
    Title = { fg = c.accent, bold = true },
    Directory = { fg = c.accent },
    Question = { fg = c.accent },
    MoreMsg = { fg = c.accent },
    ModeMsg = { fg = c.fg_dim, bold = true },
    MsgArea = { fg = c.fg },
    ErrorMsg = { fg = c.err },
    WarningMsg = { fg = c.warn },
    QuickFixLine = { bg = c.bg_hl, bold = true },
    SpellBad = { sp = c.err, undercurl = true },
    SpellCap = { sp = c.warn, undercurl = true },
    SpellLocal = { sp = c.info, undercurl = true },
    SpellRare = { sp = c.hint, undercurl = true },
    DiffAdd = { bg = tint(c.green) },
    DiffChange = { bg = tint(c.blue, 0.14) },
    DiffDelete = { bg = tint(c.red) },
    DiffText = { bg = tint(c.blue, 0.32) },
    Added = { fg = c.green },
    Changed = { fg = c.blue },
    Removed = { fg = c.red },

    -- syntax (calm: few hues, accent on functions/keywords)
    Comment = { fg = c.fg_mute, italic = true },
    Constant = { fg = c.orange },
    String = { fg = c.green },
    Character = { fg = c.green },
    Number = { fg = c.orange },
    Boolean = { fg = c.orange },
    Float = { fg = c.orange },
    Identifier = { fg = c.fg },
    Function = { fg = c.accent },
    Statement = { fg = c.magenta },
    Conditional = { fg = c.magenta },
    Repeat = { fg = c.magenta },
    Label = { fg = c.magenta },
    Operator = { fg = c.fg_dim },
    Keyword = { fg = c.magenta, italic = true },
    Exception = { fg = c.magenta },
    PreProc = { fg = c.cyan },
    Include = { fg = c.magenta },
    Define = { fg = c.magenta },
    Macro = { fg = c.cyan },
    PreCondit = { fg = c.cyan },
    Type = { fg = c.cyan },
    StorageClass = { fg = c.magenta },
    Structure = { fg = c.cyan },
    Typedef = { fg = c.cyan },
    Special = { fg = c.accent2 },
    SpecialChar = { fg = c.accent2 },
    Tag = { fg = c.accent },
    Delimiter = { fg = c.fg_dim },
    SpecialComment = { fg = c.fg_dim, italic = true },
    Debug = { fg = c.red },
    Underlined = { underline = true },
    Bold = { bold = true },
    Italic = { italic = true },
    Ignore = { fg = c.fg_mute },
    Error = { fg = c.err },
    Todo = { fg = c.bg, bg = c.accent, bold = true },

    -- treesitter
    ["@variable"] = { fg = c.fg },
    ["@variable.builtin"] = { fg = c.red, italic = true },
    ["@variable.parameter"] = { fg = c.neutral, italic = true },
    ["@variable.member"] = { fg = c.neutral },
    ["@property"] = { fg = c.neutral },
    ["@constant"] = { link = "Constant" },
    ["@constant.builtin"] = { fg = c.orange, italic = true },
    ["@module"] = { fg = c.cyan },
    ["@string"] = { link = "String" },
    ["@string.escape"] = { fg = c.accent2 },
    ["@string.regexp"] = { fg = c.accent2 },
    ["@string.special.url"] = { fg = c.accent, underline = true },
    ["@function"] = { link = "Function" },
    ["@function.builtin"] = { fg = c.accent, italic = true },
    ["@function.call"] = { link = "Function" },
    ["@function.method"] = { link = "Function" },
    ["@constructor"] = { fg = c.cyan },
    ["@keyword"] = { link = "Keyword" },
    ["@keyword.function"] = { fg = c.magenta, italic = true },
    ["@keyword.return"] = { fg = c.magenta, italic = true },
    ["@keyword.operator"] = { fg = c.magenta },
    ["@operator"] = { link = "Operator" },
    ["@punctuation"] = { fg = c.fg_dim },
    ["@punctuation.bracket"] = { fg = c.fg_dim },
    ["@punctuation.delimiter"] = { fg = c.fg_dim },
    ["@punctuation.special"] = { fg = c.accent2 },
    ["@type"] = { link = "Type" },
    ["@type.builtin"] = { fg = c.cyan, italic = true },
    ["@tag"] = { fg = c.accent },
    ["@tag.attribute"] = { fg = c.neutral, italic = true },
    ["@tag.delimiter"] = { fg = c.fg_dim },
    ["@comment"] = { link = "Comment" },
    ["@comment.todo"] = { link = "Todo" },
    ["@comment.error"] = { fg = c.bg, bg = c.err },
    ["@comment.warning"] = { fg = c.bg, bg = c.warn },
    ["@comment.note"] = { fg = c.bg, bg = c.info },
    ["@markup.heading"] = { fg = c.accent, bold = true },
    ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true },
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.link"] = { fg = c.accent2 },
    ["@markup.link.url"] = { fg = c.accent, underline = true },
    ["@markup.raw"] = { fg = c.green },
    ["@markup.list"] = { fg = c.magenta },
    ["@markup.quote"] = { fg = c.fg_dim, italic = true },
    ["@diff.plus"] = { fg = c.green },
    ["@diff.minus"] = { fg = c.red },
    ["@diff.delta"] = { fg = c.blue },
    ["@lsp.type.namespace"] = { link = "@module" },
    ["@lsp.type.parameter"] = { link = "@variable.parameter" },
    ["@lsp.type.property"] = { link = "@property" },
    ["@lsp.type.variable"] = {},
    ["@lsp.mod.deprecated"] = { strikethrough = true },

    -- diagnostics / LSP
    DiagnosticError = { fg = c.err },
    DiagnosticWarn = { fg = c.warn },
    DiagnosticInfo = { fg = c.info },
    DiagnosticHint = { fg = c.hint },
    DiagnosticOk = { fg = c.ok },
    DiagnosticVirtualTextError = { fg = c.err, bg = tint(c.err, 0.10) },
    DiagnosticVirtualTextWarn = { fg = c.warn, bg = tint(c.warn, 0.10) },
    DiagnosticVirtualTextInfo = { fg = c.info, bg = tint(c.info, 0.10) },
    DiagnosticVirtualTextHint = { fg = c.hint, bg = tint(c.hint, 0.10) },
    DiagnosticUnderlineError = { sp = c.err, undercurl = true },
    DiagnosticUnderlineWarn = { sp = c.warn, undercurl = true },
    DiagnosticUnderlineInfo = { sp = c.info, undercurl = true },
    DiagnosticUnderlineHint = { sp = c.hint, undercurl = true },
    DiagnosticUnnecessary = { fg = c.fg_mute },
    LspReferenceText = { bg = c.bg_hl },
    LspReferenceRead = { bg = c.bg_hl },
    LspReferenceWrite = { bg = c.bg_hl, underline = true },
    LspInlayHint = { fg = c.fg_mute, bg = c.bg_alt, italic = true },
    LspSignatureActiveParameter = { fg = c.accent, bold = true },
    LspInfoBorder = { link = "FloatBorder" },

    -- git signs
    GitSignsAdd = { fg = c.green },
    GitSignsChange = { fg = c.blue },
    GitSignsDelete = { fg = c.red },
    MiniDiffSignAdd = { fg = c.green },
    MiniDiffSignChange = { fg = c.blue },
    MiniDiffSignDelete = { fg = c.red },

    -- telescope / fzf-lua / snacks picker
    TelescopeNormal = { fg = c.fg, bg = c.bg_float },
    TelescopeBorder = { fg = c.border, bg = c.bg_float },
    TelescopeTitle = { fg = c.bg, bg = c.accent, bold = true },
    TelescopePromptPrefix = { fg = c.accent },
    TelescopeSelection = { bg = c.bg_hl, bold = true },
    TelescopeMatching = { fg = c.accent, bold = true },
    FzfLuaBorder = { link = "FloatBorder" },
    FzfLuaTitle = { link = "FloatTitle" },
    SnacksPickerMatch = { fg = c.accent, bold = true },
    SnacksPickerDir = { fg = c.fg_mute },
    SnacksPickerTitle = { link = "FloatTitle" },
    SnacksPickerBorder = { link = "FloatBorder" },
    SnacksDashboardHeader = { fg = c.accent },
    SnacksDashboardKey = { fg = c.accent2 },
    SnacksDashboardDesc = { fg = c.fg },
    SnacksDashboardIcon = { fg = c.accent },
    SnacksDashboardFooter = { fg = c.fg_dim },
    SnacksIndent = { fg = c.border },
    SnacksIndentScope = { fg = c.fg_mute },
    SnacksNotifierBorderInfo = { fg = c.info },
    SnacksNotifierBorderWarn = { fg = c.warn },
    SnacksNotifierBorderError = { fg = c.err },

    -- neo-tree
    NeoTreeNormal = { fg = c.fg, bg = c.bg_alt },
    NeoTreeNormalNC = { fg = c.fg, bg = c.bg_alt },
    NeoTreeWinSeparator = { fg = c.bg, bg = c.bg },
    NeoTreeRootName = { fg = c.accent, bold = true },
    NeoTreeDirectoryName = { fg = c.fg },
    NeoTreeDirectoryIcon = { fg = c.accent },
    NeoTreeFileName = { fg = c.fg },
    NeoTreeIndentMarker = { fg = c.border },
    NeoTreeGitAdded = { fg = c.green },
    NeoTreeGitModified = { fg = c.blue },
    NeoTreeGitDeleted = { fg = c.red },
    NeoTreeGitUntracked = { fg = c.accent2 },
    NeoTreeDimText = { fg = c.fg_mute },

    -- bufferline
    BufferLineFill = { bg = c.bg_alt },
    BufferLineBackground = { fg = c.fg_mute, bg = c.bg_alt },
    BufferLineBufferSelected = { fg = c.fg, bg = c.bg, bold = true },
    BufferLineBufferVisible = { fg = c.fg_dim, bg = c.bg_alt },
    BufferLineIndicatorSelected = { fg = c.accent, bg = c.bg },
    BufferLineSeparator = { fg = c.bg_alt, bg = c.bg_alt },
    BufferLineModifiedSelected = { fg = c.accent2, bg = c.bg },

    -- which-key
    WhichKey = { fg = c.accent },
    WhichKeyGroup = { fg = c.magenta },
    WhichKeyDesc = { fg = c.fg },
    WhichKeySeparator = { fg = c.fg_mute },
    WhichKeyNormal = { bg = c.bg_float },
    WhichKeyBorder = { link = "FloatBorder" },
    WhichKeyValue = { fg = c.fg_dim },

    -- misc plugins
    FlashLabel = { fg = c.bg, bg = c.accent, bold = true },
    FlashMatch = { fg = c.fg, bg = c.bg_hl },
    FlashCurrent = { fg = c.bg, bg = c.accent2 },
    BlinkCmpMenu = { link = "Pmenu" },
    BlinkCmpMenuBorder = { link = "FloatBorder" },
    BlinkCmpMenuSelection = { link = "PmenuSel" },
    BlinkCmpLabelMatch = { fg = c.accent, bold = true },
    BlinkCmpKind = { fg = c.accent2 },
    BlinkCmpDoc = { link = "NormalFloat" },
    BlinkCmpDocBorder = { link = "FloatBorder" },
    TroubleNormal = { fg = c.fg, bg = c.bg_alt },
    NoiceCmdlinePopupBorder = { link = "FloatBorder" },
    NoiceCmdlineIcon = { fg = c.accent },
    TodoBgTODO = { fg = c.bg, bg = c.accent, bold = true },
    TodoFgTODO = { fg = c.accent },
    MiniIconsAzure = { fg = c.blue },
    MiniIconsBlue = { fg = c.blue },
    MiniIconsCyan = { fg = c.cyan },
    MiniIconsGreen = { fg = c.green },
    MiniIconsGrey = { fg = c.fg_dim },
    MiniIconsOrange = { fg = c.orange },
    MiniIconsPurple = { fg = c.magenta },
    MiniIconsRed = { fg = c.red },
    MiniIconsYellow = { fg = c.yellow },
  }
  return h, c
end

-- lualine theme built from the same palette (used by LazyVim's lualine via "auto")
function M.lualine()
  local p = M.palette()
  if not p then return "auto" end
  local _, c = M.highlights(p)
  local function mode(col)
    return {
      a = { fg = c.bg, bg = col, gui = "bold" },
      b = { fg = c.fg, bg = c.bg_hl },
      c = { fg = c.fg_dim, bg = c.bg_alt },
    }
  end
  return {
    normal = mode(c.accent),
    insert = mode(c.green),
    visual = mode(c.magenta),
    replace = mode(c.red),
    command = mode(c.yellow),
    terminal = mode(c.cyan),
    inactive = {
      a = { fg = c.fg_mute, bg = c.bg_alt },
      b = { fg = c.fg_mute, bg = c.bg_alt },
      c = { fg = c.fg_mute, bg = c.bg_alt },
    },
  }
end

function M.load()
  local p = M.palette()
  if not p then return end
  if vim.g.colors_name then vim.cmd("highlight clear") end
  vim.o.termguicolors = true
  vim.o.background = "dark"
  vim.g.colors_name = "ink"
  local h = M.highlights(p)
  for group, spec in pairs(h) do
    vim.api.nvim_set_hl(0, group, spec)
  end
  local t = p.term
  local term = { t.black, t.red, t.green, t.yellow, t.blue, t.magenta, t.cyan, t.white,
    t.bright_black, t.bright_red, t.bright_green, t.bright_yellow, t.bright_blue,
    t.bright_magenta, t.bright_cyan, t.bright_white }
  for i, col in ipairs(term) do
    vim.g["terminal_color_" .. (i - 1)] = col
  end
  M.watch()
end

-- Reload while "ink" is active: on FocusGained and when Noctalia rewrites the
-- palette (it writes atomically, so watch the directory, not the file).
local watcher
local pending = false
local function reload()
  if vim.g.colors_name ~= "ink" then return end
  vim.cmd.colorscheme("ink")
  -- rebuild lualine with the new colors, keeping the rest of its config
  local ok, lualine = pcall(require, "lualine")
  if ok and lualine.get_config then
    local cfg = lualine.get_config()
    cfg.options.theme = M.lualine()
    pcall(lualine.setup, cfg)
  end
end

function M.watch()
  if watcher then return end
  local uv = vim.uv or vim.loop
  local group = vim.api.nvim_create_augroup("ink_colorscheme_reload", { clear = true })
  vim.api.nvim_create_autocmd("FocusGained", { group = group, callback = reload })
  watcher = uv.new_fs_event()
  if not watcher then return end
  local dir = vim.fn.fnamemodify(M.palette_path, ":h")
  watcher:start(dir, {}, function(_, fname)
    if fname and not fname:match("^palette%.lua") then return end
    if pending then return end
    pending = true
    vim.defer_fn(function()
      pending = false
      reload()
    end, 150)
  end)
end

return M

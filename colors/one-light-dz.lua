vim.cmd("highlight clear")
vim.o.background = "light"
vim.g.colors_name = "one-light-dz"

local background = "#fafafa"
local surface = "#f0f0f1"
local selection = "#e5e5e6"
local muted = "#a0a1a7"
local subtle = "#696c77"
local black = "#000000"
local red = "#ca1243"
local orange = "#d75f00"
local yellow = "#c18401"
local green = "#50a14f"
local cyan = "#0184bc"
local blue = "#4078f2"
local purple = "#a626a4"
local brown = "#986801"

local terminal_colors =
  { background, red, green, yellow, blue, purple, cyan, black, muted, red, green, yellow, blue, purple, cyan, black }
for position, color in ipairs(terminal_colors) do
  vim.g["terminal_color_" .. position - 1] = color
end

local groups = {
  Normal = { fg = black, bg = background },
  NormalFloat = { fg = black, bg = surface },
  FloatBorder = { fg = muted, bg = surface },
  SignColumn = { fg = black, bg = background },
  FoldColumn = { fg = black, bg = surface },
  Folded = { fg = black, bg = surface },
  ColorColumn = { bg = surface },
  CursorColumn = { bg = surface },
  CursorLine = { bg = surface },
  CursorLineNr = { fg = black },
  LineNr = { fg = muted },
  EndOfBuffer = { fg = background },
  NonText = { fg = muted },
  SpecialKey = { fg = muted },
  Conceal = { fg = muted },
  WinSeparator = { fg = selection },
  WinBar = { fg = black, bg = surface, bold = true },
  WinBarNC = { fg = muted, bg = surface },
  StatusLine = { fg = black, bg = selection },
  StatusLineNC = { fg = muted, bg = surface },
  TabLine = { fg = black, bg = surface },
  TabLineSel = { fg = background, bg = black },
  Visual = { bg = selection },
  MatchParen = { bg = selection },
  Search = { fg = black, bg = yellow },
  CurSearch = { fg = background, bg = orange },
  Substitute = { fg = background, bg = green },
  Pmenu = { fg = black, bg = surface },
  PmenuSel = { fg = black, bg = blue },
  PmenuThumb = { bg = muted },
  QuickFixLine = { fg = blue, underline = true },
  Directory = { fg = blue },
  Title = { fg = cyan },
  ErrorMsg = { fg = red, bold = true },
  WarningMsg = { fg = yellow, bold = true },
  MoreMsg = { fg = blue, bold = true },
  ModeMsg = { fg = green },
  OkMsg = { fg = green },
  Question = { fg = yellow },
  SpellBad = { sp = red, undercurl = true },
  SpellCap = { sp = yellow, undercurl = true },
  SpellLocal = { sp = blue, undercurl = true },
  SpellRare = { sp = purple, undercurl = true },

  DiffAdd = { bg = "#e2fbe4" },
  DiffChange = { bg = "#e2ecfb" },
  DiffDelete = { bg = "#fce2e5" },
  DiffText = { bg = "#cad3e0" },
  Added = { fg = green },
  Changed = { fg = blue },
  Removed = { fg = red },

  Comment = { fg = muted, italic = true },
  Constant = { fg = cyan },
  String = { fg = green },
  Character = { fg = orange },
  Number = { fg = orange },
  Boolean = { fg = orange },
  Identifier = { fg = red },
  Function = { fg = blue },
  Statement = { fg = purple },
  Operator = { fg = purple },
  PreProc = { fg = purple },
  Macro = { fg = red },
  Type = { fg = yellow },
  Special = { fg = red },
  SpecialComment = { link = "Comment" },
  Tag = { fg = green },
  Debug = { fg = yellow },
  Delimiter = { fg = subtle },
  Error = { fg = purple },
  Todo = { fg = red, italic = true },

  ["@variable"] = { fg = black },
  ["@variable.member"] = { fg = cyan },
  ["@variable.parameter"] = { fg = red },
  ["@variable.parameter.builtin"] = { fg = orange },
  ["@property"] = { fg = cyan },
  ["@constant"] = { fg = orange },
  ["@constant.builtin"] = { fg = orange },
  ["@module.builtin"] = { fg = orange },
  ["@type.builtin"] = { fg = orange },
  ["@constructor"] = { fg = yellow, bold = true },
  ["@function.builtin"] = { fg = cyan },
  ["@function.macro"] = { fg = cyan },
  ["@attribute"] = { fg = cyan },
  ["@attribute.builtin"] = { fg = blue },
  ["@operator"] = { fg = black },
  ["@label"] = { fg = red },
  ["@keyword.debug"] = { fg = red },
  ["@string.escape"] = { fg = red },
  ["@string.regexp"] = { fg = orange },
  ["@string.special"] = { fg = cyan },
  ["@string.special.path"] = { fg = green },
  ["@string.special.url"] = { fg = cyan, underline = true },
  ["@tag"] = { fg = purple },
  ["@tag.builtin"] = { fg = purple },
  ["@tag.attribute"] = { fg = yellow },
  ["@markup.heading"] = { fg = orange, bold = true },
  ["@markup.heading.1"] = { fg = red, bold = true },
  ["@markup.heading.2"] = { fg = purple, bold = true },
  ["@markup.heading.4"] = { fg = red, bold = true },
  ["@markup.heading.5"] = { fg = purple, bold = true },
  ["@markup.link"] = { fg = blue },
  ["@markup.link.label"] = { fg = cyan },
  ["@markup.link.url"] = { fg = cyan, underline = true },
  ["@markup.list.checked"] = { fg = green, italic = true },
  ["@markup.list.unchecked"] = { fg = red, italic = true },
  ["@markup.math"] = { fg = black },
  ["@markup.quote"] = { fg = muted, italic = true },
  ["@markup.raw"] = { fg = green },
  ["@lsp.type.macro"] = { fg = cyan },

  DiagnosticError = { fg = red },
  DiagnosticWarn = { fg = yellow },
  DiagnosticInfo = { fg = cyan },
  DiagnosticHint = { fg = purple },
  DiagnosticOk = { fg = green },
  DiagnosticVirtualTextError = { fg = red, bg = "#f5e3e8" },
  DiagnosticVirtualTextWarn = { fg = brown, bg = "#f0ebe1" },
  DiagnosticVirtualTextInfo = { fg = cyan, bg = "#e1eef4" },
  DiagnosticVirtualTextHint = { fg = purple, bg = "#f2e5f1" },
  DiagnosticVirtualTextOk = { fg = green, bg = "#e9f1e9" },
  DiagnosticUnderlineError = { sp = red, undercurl = true },
  DiagnosticUnderlineWarn = { sp = yellow, undercurl = true },
  DiagnosticUnderlineInfo = { sp = blue, undercurl = true },
  DiagnosticUnderlineHint = { sp = purple, undercurl = true },
  DiagnosticUnderlineOk = { sp = green, undercurl = true },
  DiagnosticUnnecessary = { fg = muted },
  DiagnosticDeprecated = { fg = orange, strikethrough = true },

  NvimTreeNormal = { fg = black, bg = surface },
  NvimTreeEndOfBuffer = { fg = surface, bg = surface },
  NvimTreeWinSeparator = { fg = selection, bg = surface },
  NvimTreeRootFolder = { fg = orange, bold = true },
  NvimTreeFolderIcon = { fg = blue },
  NvimTreeIndentMarker = { fg = black },
  NvimTreeSpecialFile = { fg = yellow, underline = true },
  NvimTreeExecFile = { fg = yellow },
  NvimTreeImageFile = { fg = purple },
  NvimTreeSymlink = { fg = purple },
  NvimTreeGitNewIcon = { fg = green },
  NvimTreeGitDirtyIcon = { fg = yellow },
  NvimTreeGitDeletedIcon = { fg = red },
  NvimTreeWindowPicker = { fg = background, bg = blue, bold = true },
}

for name, style in pairs(groups) do
  vim.api.nvim_set_hl(0, name, style)
end

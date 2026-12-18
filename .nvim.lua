-- Neovim-instellingen voor deze repo (via 'exrc'). Spellingcontrole in het
-- Nederlands met LanguageTool (ltex-ls-plus, via Mason), dat ook samenstellingen
-- en grammatica kent. De regels staan in .ltex.json, gedeeld met `make spell`.
-- Eigen woorden staan in .spell/nl.utf-8.add; zg zet er een woord bij,
-- :LspRestart laat ltex het oppikken.
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
local words = root .. "/.spell/nl.utf-8.add"
vim.opt.spellfile = words

local settings = vim.json.decode(table.concat(vim.fn.readfile(root .. "/.ltex.json"), "\n"))
settings.ltex.dictionary = { nl = vim.fn.filereadable(words) == 1 and vim.fn.readfile(words) or {} }
vim.lsp.config("ltex_plus", { filetypes = { "markdown" }, settings = settings })
vim.lsp.enable("ltex_plus")

-- De ingebouwde controle (LazyVim zet die aan voor Markdown) zou dubbel markeren.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.schedule(function() vim.wo.spell = false end)
  end,
})

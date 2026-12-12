vim.g.netrw_banner = 0
vim.g.editorconfig = true

vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0

local o = vim.o
local opt = vim.opt

o.relativenumber = true
o.number = true

o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4
o.expandtab = true
o.autoindent = true
o.smartindent = true
o.wrap = true

o.swapfile = false
o.backup = false
o.undofile = true
o.autoread = true
o.updatetime = 50

o.incsearch = true
o.hlsearch = true
o.inccommand = "split"
o.ignorecase = true
o.smartcase = true

o.termguicolors = true
o.background = "dark"
o.scrolloff = 8
o.signcolumn = "yes"
o.mouse = "a"

o.splitright = true
o.splitbelow = true
o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"

opt.clipboard:append("unnamedplus")
opt.isfname:append("@-@")

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	desc = "Check if file changed on disk",
	group = vim.api.nvim_create_augroup("checktime", { clear = true }),
	callback = function()
		if vim.fn.mode() ~= "c" then
			vim.cmd("checktime")
		end
	end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.hl_op({ higroup = "IncSearch", timeout = 150 })
	end,
})

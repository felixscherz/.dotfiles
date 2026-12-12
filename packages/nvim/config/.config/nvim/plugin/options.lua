local options = {
	number = true,
	relativenumber = true,
	swapfile = false,
	backup = false,
	updatetime = 250,
	smartindent = true,
	tabstop = 4,
	softtabstop = 4,
	shiftwidth = 4,
	expandtab = true,
	scrolloff = 8,
	sidescrolloff = 8,
	cursorline = true,
	wrap = false,
	colorcolumn = "120",
	conceallevel = 0,
	ignorecase = true,
	smartcase = true,
	winminwidth = 5,
	splitright = true,
	splitbelow = true,
	showmatch = true,
	modeline = true,
	winborder = "rounded",
	listchars = "eol:¬,tab:>·,trail:~,extends:>,precedes:<,space:␣",
}

for k, v in pairs(options) do
	vim.opt[k] = v
end

vim.g.mapleader = " "

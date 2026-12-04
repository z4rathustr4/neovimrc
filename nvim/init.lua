require("vim._core.ui2").enable({
	enable = true,
	msg = { targets = "msg" },
})

vim.g.minibuffer = {
	dynamic_window_resize = false,
	cmd = {
		enabled = false,
		-- autotrigger = true,
		-- dynamic_height = false,
		-- max_height = 1,
	},
}

vim.o.wildmenu = true
vim.o.wildoptions = "fuzzy"
vim.o.wildmode = "noselect:lastused"

vim.pack.add({
	{ src = "https://github.com/simifalaye/minibuffer.nvim" },
})

vim.ui.select = require("minibuffer.builtin.ui_select")
vim.ui.input = require("minibuffer.builtin.ui_input")

require("z4rathustr4")

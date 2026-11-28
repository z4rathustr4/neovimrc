-- [[ keymaps.lua ]]

vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

-- move lines up/down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- basic shit
vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- window navigation (nvim < 0.13)
-- vim.keymap.set("n", "<C-h>", "<C-w>h")
-- vim.keymap.set("n", "<C-l>", "<C-w>l")

-- more window navigation, :mcursor fucked up my C-l map for windowing :(
vim.keymap.set("n", "<leader>h", "<C-w>h")
vim.keymap.set("n", "<leader>j", "<C-w>j")
vim.keymap.set("n", "<leader>k", "<C-w>k")
vim.keymap.set("n", "<leader>l", "<C-w>l")

-- yanking, deleting and pasting stuff
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])
vim.keymap.set("x", "<leader>p", [["_dP]])

-- hello, this is the General Carpal Tunnel Syndrome Care Center, who am i talking to?
vim.keymap.set("i", "<C-c>", "<Esc>")

-- tabs
vim.keymap.set("n", "<leader>tn", "<cmd>tabNext<CR>")
vim.keymap.set("n", "<leader>tp", "<cmd>tabprevious<CR>")
vim.keymap.set("n", "<leader>te", "<cmd>tabe<CR>")

-- buffers
vim.keymap.set("n", "<leader>w", "<cmd>bd<CR>")
vim.keymap.set("n", "<leader>bn", "<cmd>bnext<CR>")
vim.keymap.set("n", "<leader>bp", "<cmd>bprevious<CR>")

-- vim.keymap.set("n", "Q", "") -- multicursor support (nvim >= 0.13)

vim.keymap.set("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
vim.keymap.set("n", "<leader>f", function()
	vim.lsp.buf.format()
end)

-- show quickfix list from diagnostics
vim.keymap.set("n", "<leader>q", vim.diagnostic.setqflist)

-- jump through diagnostics with C-k and C-j

-- deprecated in neovim nightly:
--- vim.keymap.set("n", "<C-j>", function()
--- 	vim.diagnostic.jump({ count = 1, float = true })
--- 	vim.cmd("normal! zz")
--- end)
--- vim.keymap.set("n", "<C-k>", function()
--- 	vim.diagnostic.jump({ count = -1, float = true })
--- 	vim.cmd("normal! zz")
--- end)

--- new:
vim.keymap.set("n", "<C-j>", function()
	vim.diagnostic.jump({ count = 1, on_jump = function() vim.diagnostic.open_float() end })
	vim.cmd("normal! zz")
end)

vim.keymap.set("n", "<C-k>", function()
	vim.diagnostic.jump({ count = -1, on_jump = function() vim.diagnostic.open_float() end })
	vim.cmd("normal! zz")
end)

-- don't use 'em anyways so...
-- vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")
-- vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")

-- old bullcrap: vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
-- new rename bullcrap:
vim.keymap.set("n", "<leader>s", function()
	local word = vim.fn.expand("<cword>")
	if word == "" then return end

	vim.ui.input({ prompt = "Rename " .. word .. ": ", default = word }, function(new)
		if not new or new == "" or new == word then return end

		local pat = vim.fn.escape(word, [[/\.*$^~[]])
		local rep = vim.fn.escape(new, [[/\&~]])
		vim.cmd(("%%s/\\<%s\\>/%s/gI"):format(pat, rep))
	end)
end, { desc = "Rename word under cursor in buffer" })

vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

vim.keymap.set("n", "]f", function()
	vim.diagnostic.jump({ count = 1 })
end)
vim.keymap.set("n", "[d", function()
	vim.diagnostic.jump({ count = -1 })
end)

--[[
-- bufferin.nvim
--]]
vim.keymap.set('n', '<A-e>', '<C-e>', { desc = 'Scroll down, keep cursor line' })
vim.keymap.set('n', '<C-e>', '<cmd>Bufferin<cr>', { desc = 'Bufferin', silent = true })

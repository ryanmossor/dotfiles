vim.pack.add({ "https://github.com/Wansmer/treesj" })

local treesj = require("treesj")
treesj.setup({
	max_join_length = 140,
	use_default_keymaps = false,
})

vim.keymap.set("n", "<leader>m", treesj.toggle, { desc = "TreeSJ toggle" })
vim.keymap.set("n", "<leader>M", function()
	treesj.toggle({ both = { recursive = true } })
end, { desc = "TreeSJ recursive toggle" })

vim.keymap.set("n", "<leader>s", treesj.split, { desc = "TreeSJ split" })
vim.keymap.set("n", "<leader>S", function()
	treesj.split({ split = { recursive = true } })
end, { desc = "TreeSJ recursive split" })

vim.keymap.set("n", "<leader>j", treesj.join, { desc = "TreeSJ join" })
vim.keymap.set("n", "<leader>J", function()
	treesj.join({ join = { recursive = true } })
end, { desc = "TreeSJ recursive join" })

vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })
require("lualine").setup({
	options = {
		section_separators = "",
		component_separators = "|",
	},
	sections = {
		lualine_b = {
			{ "branch", icon = "󰘬" },
			"diff",
			{
				"diagnostics",
				symbols = { error = " ", warn = " ", hint = " ", info = " " },
			},
		},
		lualine_c = {
			-- 0: Just the filename
			-- 1: Relative path
			-- 2: Absolute path
			-- 3: Absolute path, with tilde as the home directory
			-- 4: Filename and parent dir, with tilde as the home directory
			{ "filename", path = 4 },
		},
		lualine_x = {
			"selectioncount",
			"searchcount",
			-- "encoding",
			"filetype",
		},
		lualine_y = {
			-- "progress"
		},
		lualine_z = {
			"location",
		},
	},
})

vim.keymap.set("n", "<leader>%", function()
	local lualine = require("lualine")
	local config = lualine.get_config()
	for _, component in ipairs(config.sections.lualine_c) do
		if type(component) == "table" and component[1] == "filename" then
			component.path = component.path == 4 and 3 or 4
		end
	end
	lualine.setup(config)
end, { desc = "Toggle lualine filename between parent dir and full path" })

local keymap = vim.keymap

-- Centered scrolling and search navigation
keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down half page and center", silent = true })
keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up half page and center", silent = true })
keymap.set("n", "n", "nzzzv", { desc = "Next search result (centered)", silent = true })
keymap.set("n", "N", "Nzzzv", { desc = "Previous search result (centered)", silent = true })

-- Stay in visual mode when indenting
keymap.set("x", "<", "<gv", { desc = "Indent left and reselect", silent = true })
keymap.set("x", ">", ">gv", { desc = "Indent right and reselect", silent = true })

-- Escape and highlight clearing
keymap.set("i", "<C-[>", "<Esc>", { desc = "Exit insert mode", silent = true })
keymap.set("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight", silent = true })

-- Disable Ex mode and prevent 'x' from polluting register
keymap.set("n", "Q", "<nop>", { silent = true })
keymap.set("n", "x", '"_x', { desc = "Delete character without yanking", silent = true })

-- Insert empty lines without entering insert mode
keymap.set("n", "gO", "O<Esc>", { desc = "Put empty line above", silent = true })
keymap.set("n", "go", "o<Esc>", { desc = "Put empty line below", silent = true })

-- Select entire buffer
keymap.set("n", "<C-a>", "ggVG", { desc = "Select all", silent = true })

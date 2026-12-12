vim.g.mapleader = " "
vim.g.maplocalleader = " "

local keymap = vim.keymap

-- Config & file utilities
keymap.set("n", "<leader>ond", function()
    vim.cmd.cd(vim.fn.stdpath("config"))
    vim.notify("Changed directory to Neovim config")
end, { desc = "[O]pen [N]eovim config [D]irectory", silent = true })

keymap.set("n", "<leader>cfp", function()
    local file_path = vim.fn.expand("%:~")
    vim.fn.setreg("+", file_path)
    vim.notify("File path copied to clipboard: " .. file_path)
end, { desc = "[C]opy [F]ile [P]ath", silent = true })

-- Save & quit
keymap.set("n", "<leader>S", "<Cmd>silent! update | redraw<CR>", { desc = "Save", silent = true })
keymap.set(
    { "i", "x" },
    "<C-s>",
    "<Esc><Cmd>silent! update | redraw<CR>",
    { desc = "Save and go to Normal mode", silent = true }
)
keymap.set("n", "<leader>x", "<Cmd>q<CR>", { desc = "Close current buffer", silent = true })
keymap.set("n", "<leader>wq", "<Cmd>wq<CR>", { desc = "[W]rite & [Q]uit", silent = true })
keymap.set("n", "<leader>qa", "<Cmd>wqa<CR>", { desc = "[W]rite and [Q]uit [A]ll", silent = true })
keymap.set("n", "<leader>qc", "<Cmd>cclose | lclose<CR>", { desc = "[Q]uickfix [C]lose", silent = true })

-- Clipboard & search/replace
keymap.set("x", "<leader>p", [["_dP]], { desc = "Paste without overwriting register", silent = true })
keymap.set("x", "g/", "<Esc>/\\%V", { desc = "Search inside visual selection" })
keymap.set("n", "<leader>sr", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "[S]tring [R]eplace" })
keymap.set(
    "n",
    "<leader>sR",
    [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gc<Left><Left><Left>]],
    { desc = "[S]tring [R]eplace with Confirmation" }
)

-- Window splits & resizing
keymap.set("n", "<leader>sh", "<C-w>v", { desc = "[S]plit window [H]orizontally", silent = true })
keymap.set("n", "<leader>sv", "<C-w>s", { desc = "[S]plit window [V]ertically", silent = true })
keymap.set(
    "n",
    "<C-Right>",
    '"<Cmd>vertical resize -" . v:count1 . "<CR>"',
    { expr = true, replace_keycodes = false, desc = "Decrease window width" }
)
keymap.set(
    "n",
    "<C-Left>",
    '"<Cmd>vertical resize +" . v:count1 . "<CR>"',
    { expr = true, replace_keycodes = false, desc = "Increase window width" }
)
keymap.set(
    "n",
    "<C-Down>",
    '"<Cmd>resize -" . v:count1 . "<CR>"',
    { expr = true, replace_keycodes = false, desc = "Decrease window height" }
)
keymap.set(
    "n",
    "<C-Up>",
    '"<Cmd>resize +" . v:count1 . "<CR>"',
    { expr = true, replace_keycodes = false, desc = "Increase window height" }
)

-- Navigation in Insert, Command, and Terminal modes
keymap.set({ "i", "t", "c" }, "<M-h>", "<Left>", { desc = "Move left", silent = true })
keymap.set({ "i", "t", "c" }, "<M-l>", "<Right>", { desc = "Move right", silent = true })
keymap.set({ "i", "t" }, "<M-j>", "<Down>", { desc = "Move down", silent = true })
keymap.set({ "i", "t" }, "<M-k>", "<Up>", { desc = "Move up", silent = true })
keymap.set("t", "<C-[>", "<C-\\><C-n>", { desc = "Exit terminal insert mode", silent = true })

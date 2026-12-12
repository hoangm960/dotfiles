local M = {}

local DEFAULT_VAULT = "/run/media/meng/Data/meng_notes"

local function find_vault_root(bufnr)
    local buf_path = vim.api.nvim_buf_get_name(bufnr or 0)
    local start_dir = buf_path ~= "" and vim.fs.dirname(buf_path) or vim.fn.getcwd()
    local obsidian_dir = vim.fs.find(".obsidian", {
        path = start_dir,
        upward = true,
        type = "directory",
    })[1]

    if obsidian_dir then
        return vim.fs.dirname(obsidian_dir)
    end
    if vim.fn.isdirectory(DEFAULT_VAULT) == 1 then
        return DEFAULT_VAULT
    end
    return vim.fn.getcwd()
end

local function find_templates_dir(bufnr)
    local vault_root = find_vault_root(bufnr)
    local folder = "Templates"
    local config_path = vault_root .. "/.obsidian/templates.json"

    if vim.fn.filereadable(config_path) == 1 then
        local ok, content = pcall(vim.fn.readfile, config_path)
        if ok and content then
            local decoded_ok, data = pcall(vim.json.decode, table.concat(content, "\n"))
            if decoded_ok and type(data) == "table" and type(data.folder) == "string" and data.folder ~= "" then
                folder = data.folder
            end
        end
    end

    local templates_dir = vault_root .. "/" .. folder
    if vim.fn.isdirectory(templates_dir) == 1 then
        return templates_dir
    end
    return vault_root
end

local function set_heading(level)
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local line = vim.api.nvim_get_current_line()
    local current_hashes, rest = line:match("^(#+)%s+(.*)$")
    if not current_hashes then
        current_hashes, rest = line:match("^(#+)(.*)$")
    end

    local body = rest or line
    local new_line
    if level == 0 or (current_hashes and #current_hashes == level) then
        new_line = body
    else
        new_line = string.rep("#", level) .. (body ~= "" and (" " .. body) or " ")
    end

    vim.api.nvim_buf_set_lines(0, row - 1, row, false, { new_line })
    vim.api.nvim_win_set_cursor(0, { row, #new_line })
end

local function toggle_checklist_line(line)
    local prefix, tail = line:match("^(%s*[-*+]%s+)%[ %](.*)$")
    if prefix then
        return prefix .. "[x]" .. tail
    end

    prefix, tail = line:match("^(%s*[-*+]%s+)%[[xX]%](.*)$")
    if prefix then
        return prefix .. "[ ]" .. tail
    end

    prefix, tail = line:match("^(%s*[-*+]%s+)(.*)$")
    if prefix then
        return prefix .. "[ ] " .. tail
    end

    prefix, tail = line:match("^(%s*%d+[.)]%s+)(.*)$")
    if prefix then
        return prefix .. "[ ] " .. tail
    end

    local indent, content = line:match("^(%s*)(.*)$")
    return indent .. "- [ ] " .. content
end

local function cycle_list_checklist_line(line)
    local indent, tail = line:match("^(%s*)[-*+]%s+%[[xX]%]%s?(.*)$")
    if indent then
        return indent .. tail
    end

    local prefix
    prefix, tail = line:match("^(%s*[-*+]%s+)%[ %]%s?(.*)$")
    if prefix then
        return prefix .. "[x] " .. tail
    end

    indent, tail = line:match("^(%s*)[-*+]%s+(.*)$")
    if indent then
        return indent .. "- [ ] " .. tail
    end

    indent, tail = line:match("^(%s*)(.*)$")
    return indent .. "- " .. tail
end

local function apply_line_transform(fn)
    local mode = vim.fn.mode()
    local start_row, end_row

    if mode == "v" or mode == "V" or mode == "\22" then
        start_row = vim.fn.line("v")
        end_row = vim.fn.line(".")
        if start_row > end_row then
            start_row, end_row = end_row, start_row
        end
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    else
        start_row = vim.api.nvim_win_get_cursor(0)[1]
        end_row = start_row
    end

    local lines = vim.api.nvim_buf_get_lines(0, start_row - 1, end_row, false)
    for i, line in ipairs(lines) do
        lines[i] = fn(line)
    end
    vim.api.nvim_buf_set_lines(0, start_row - 1, end_row, false, lines)
end

local function get_visual_range()
    local pos1 = vim.fn.getpos("v")
    local pos2 = vim.fn.getpos(".")
    local s_row, s_col = pos1[2], pos1[3]
    local e_row, e_col = pos2[2], pos2[3]

    if s_row > e_row or (s_row == e_row and s_col > e_col) then
        s_row, e_row = e_row, s_row
        s_col, e_col = e_col, s_col
    end

    local line = vim.api.nvim_buf_get_lines(0, e_row - 1, e_row, false)[1] or ""
    local char_len = vim.fn.strcharlen(line:sub(e_col))
    if char_len > 0 then
        local first_char = vim.fn.strcharpart(line:sub(e_col), 0, 1)
        e_col = e_col + #first_char - 1
    end

    return s_row, s_col, e_row, e_col
end

local function get_word_bounds_on_line(line, col1)
    if #line == 0 then
        return nil, nil
    end
    local idx = math.min(math.max(col1, 1), #line)
    if line:sub(idx, idx):match("%s") then
        return nil, nil
    end
    local s = idx
    while s > 1 and not line:sub(s - 1, s - 1):match("%s") do
        s = s - 1
    end
    local e = idx
    while e < #line and not line:sub(e + 1, e + 1):match("%s") do
        e = e + 1
    end
    return s, e
end

local function toggle_inline_marker(marker)
    local mlen = #marker
    local mode = vim.fn.mode()

    if mode == "v" or mode == "V" or mode == "\22" then
        local s_row, s_col, e_row, e_col = get_visual_range()
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
        if s_row ~= e_row then
            return
        end

        local line = vim.api.nvim_buf_get_lines(0, s_row - 1, s_row, false)[1] or ""
        local selected = line:sub(s_col, e_col)
        local new_line

        if #selected >= mlen * 2 and selected:sub(1, mlen) == marker and selected:sub(-mlen) == marker then
            new_line = line:sub(1, s_col - 1) .. selected:sub(mlen + 1, -mlen - 1) .. line:sub(e_col + 1)
        elseif
            s_col > mlen
            and line:sub(s_col - mlen, s_col - 1) == marker
            and line:sub(e_col + 1, e_col + mlen) == marker
        then
            new_line = line:sub(1, s_col - mlen - 1) .. selected .. line:sub(e_col + mlen + 1)
        else
            new_line = line:sub(1, s_col - 1) .. marker .. selected .. marker .. line:sub(e_col + 1)
        end

        vim.api.nvim_buf_set_lines(0, s_row - 1, s_row, false, { new_line })
        return
    end

    local cursor = vim.api.nvim_win_get_cursor(0)
    local row, col0 = cursor[1], cursor[2]
    local line = vim.api.nvim_get_current_line()
    local s, e = get_word_bounds_on_line(line, col0 + 1)

    if not s then
        local insert_str = marker .. marker
        local new_line = line:sub(1, col0) .. insert_str .. line:sub(col0 + 1)
        vim.api.nvim_buf_set_lines(0, row - 1, row, false, { new_line })
        vim.api.nvim_win_set_cursor(0, { row, col0 + mlen })
        vim.cmd("startinsert")
        return
    end

    local token = line:sub(s, e)
    local new_line, new_col0
    if #token >= mlen * 2 and token:sub(1, mlen) == marker and token:sub(-mlen) == marker then
        local inner = token:sub(mlen + 1, -mlen - 1)
        new_line = line:sub(1, s - 1) .. inner .. line:sub(e + 1)
        new_col0 = math.max(s - 1, col0 - mlen)
    else
        new_line = line:sub(1, s - 1) .. marker .. token .. marker .. line:sub(e + 1)
        new_col0 = col0 + mlen
    end

    vim.api.nvim_buf_set_lines(0, row - 1, row, false, { new_line })
    vim.api.nvim_win_set_cursor(0, { row, math.min(new_col0, math.max(#new_line - 1, 0)) })
end

local function insert_markdown_link()
    local mode = vim.fn.mode()
    if mode == "v" or mode == "V" or mode == "\22" then
        local s_row, s_col, e_row, e_col = get_visual_range()
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
        if s_row ~= e_row then
            return
        end

        local line = vim.api.nvim_buf_get_lines(0, s_row - 1, s_row, false)[1] or ""
        local selected = line:sub(s_col, e_col)
        local replacement = "[" .. selected .. "]()"
        local new_line = line:sub(1, s_col - 1) .. replacement .. line:sub(e_col + 1)
        vim.api.nvim_buf_set_lines(0, s_row - 1, s_row, false, { new_line })
        vim.api.nvim_win_set_cursor(0, { s_row, s_col - 1 + #selected + 3 })
        vim.cmd("startinsert")
        return
    end

    local cursor = vim.api.nvim_win_get_cursor(0)
    local row, col0 = cursor[1], cursor[2]
    local line = vim.api.nvim_get_current_line()
    local s, e = get_word_bounds_on_line(line, col0 + 1)

    if not s then
        local new_line = line:sub(1, col0) .. "[]()" .. line:sub(col0 + 1)
        vim.api.nvim_buf_set_lines(0, row - 1, row, false, { new_line })
        vim.api.nvim_win_set_cursor(0, { row, col0 + 1 })
        vim.cmd("startinsert")
        return
    end

    local word = line:sub(s, e)
    local new_line = line:sub(1, s - 1) .. "[" .. word .. "]()" .. line:sub(e + 1)
    vim.api.nvim_buf_set_lines(0, row - 1, row, false, { new_line })
    vim.api.nvim_win_set_cursor(0, { row, s - 1 + #word + 3 })
    vim.cmd("startinsert")
end

local function insert_wikilink()
    local mode = vim.fn.mode()
    if mode == "v" or mode == "V" or mode == "\22" then
        local s_row, s_col, e_row, e_col = get_visual_range()
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
        if s_row ~= e_row then
            return
        end

        local line = vim.api.nvim_buf_get_lines(0, s_row - 1, s_row, false)[1] or ""
        local selected = line:sub(s_col, e_col)
        local new_line
        if selected:sub(1, 2) == "[[" and selected:sub(-2) == "]]" then
            new_line = line:sub(1, s_col - 1) .. selected:sub(3, -3) .. line:sub(e_col + 1)
        else
            new_line = line:sub(1, s_col - 1) .. "[[" .. selected .. "]]" .. line:sub(e_col + 1)
        end
        vim.api.nvim_buf_set_lines(0, s_row - 1, s_row, false, { new_line })
        return
    end

    local bufnr = vim.api.nvim_get_current_buf()
    local vault_root = find_vault_root(bufnr)

    if _G.Snacks and Snacks.picker then
        Snacks.picker.files({
            title = "Insert Wikilink",
            cwd = vault_root,
            ft = "md",
            confirm = function(picker, item)
                picker:close()
                if not item or not item.file then
                    return
                end
                local note_name = vim.fn.fnamemodify(item.file, ":t:r")
                local link = "[[" .. note_name .. "]]"
                local cursor = vim.api.nvim_win_get_cursor(0)
                local row, col0 = cursor[1], cursor[2]
                local line = vim.api.nvim_get_current_line()
                local new_line = line:sub(1, col0) .. link .. line:sub(col0 + 1)
                vim.api.nvim_buf_set_lines(0, row - 1, row, false, { new_line })
                vim.api.nvim_win_set_cursor(0, { row, col0 + #link })
            end,
        })
    else
        local cursor = vim.api.nvim_win_get_cursor(0)
        local row, col0 = cursor[1], cursor[2]
        local line = vim.api.nvim_get_current_line()
        local new_line = line:sub(1, col0) .. "[[]]" .. line:sub(col0 + 1)
        vim.api.nvim_buf_set_lines(0, row - 1, row, false, { new_line })
        vim.api.nvim_win_set_cursor(0, { row, col0 + 2 })
        vim.cmd("startinsert")
    end
end

local function add_metadata_property()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    if lines[1] == "---" then
        local close_idx = nil
        for i = 2, #lines do
            if lines[i] == "---" then
                close_idx = i
                break
            end
        end

        if close_idx then
            vim.api.nvim_buf_set_lines(0, close_idx - 1, close_idx - 1, false, { ": " })
            vim.api.nvim_win_set_cursor(0, { close_idx, 0 })
            vim.cmd("startinsert")
            return
        end
    end

    local header = { "---", ": ", "---" }
    if #lines == 1 and lines[1] == "" then
        vim.api.nvim_buf_set_lines(0, 0, 1, false, header)
    else
        vim.api.nvim_buf_set_lines(0, 0, 0, false, header)
    end
    vim.api.nvim_win_set_cursor(0, { 2, 0 })
    vim.cmd("startinsert")
end

local function insert_template()
    local bufnr = vim.api.nvim_get_current_buf()
    local templates_dir = find_templates_dir(bufnr)

    if not (_G.Snacks and Snacks.picker) then
        vim.notify("Snacks.picker is not available", vim.log.levels.WARN)
        return
    end

    Snacks.picker.files({
        title = "Insert Obsidian Template",
        cwd = templates_dir,
        ft = "md",
        confirm = function(picker, item)
            picker:close()
            if not item or not item.file then
                return
            end
            local full_path = item.cwd and (item.cwd .. "/" .. item.file) or (templates_dir .. "/" .. item.file)
            if vim.fn.filereadable(full_path) == 0 and vim.fn.filereadable(item.file) == 1 then
                full_path = item.file
            end

            local ok, template_lines = pcall(vim.fn.readfile, full_path)
            if not ok or not template_lines then
                vim.notify("Failed to read template: " .. full_path, vim.log.levels.ERROR)
                return
            end

            local buf_lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
            if #buf_lines == 1 and buf_lines[1] == "" then
                vim.api.nvim_buf_set_lines(0, 0, 1, false, template_lines)
                vim.api.nvim_win_set_cursor(0, { #template_lines, 0 })
            else
                local row = vim.api.nvim_win_get_cursor(0)[1]
                vim.api.nvim_buf_set_lines(0, row, row, false, template_lines)
                vim.api.nvim_win_set_cursor(0, { row + #template_lines, 0 })
            end
        end,
    })
end

local function toggle_spellcheck()
    vim.opt_local.spell = not vim.opt_local.spell:get()
    local status = vim.opt_local.spell:get() and "enabled" or "disabled"
    vim.notify("Markdown spellcheck " .. status)
end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("markdown-obsidian-keymaps", { clear = true }),
    pattern = "markdown",
    desc = "Obsidian-style keymaps for Markdown buffers",
    callback = function(event)
        local buf = event.buf
        local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
        end

        local ok, wk = pcall(require, "which-key")
        if ok and wk.add then
            wk.add({
                { "<leader>m", group = "[M]arkdown / Obsidian", buffer = buf },
            })
        end

        -- Headings (editor:set-heading-0..6)
        map("n", "<leader>m0", function()
            set_heading(0)
        end, "[M]arkdown Heading [0] (Paragraph)")

        for level = 1, 6 do
            map("n", "<leader>m" .. level, function()
                set_heading(level)
            end, "[M]arkdown Heading [" .. level .. "]")
        end

        -- Checklists & Lists
        map({ "n", "x" }, "<leader>mc", function()
            apply_line_transform(toggle_checklist_line)
        end, "[M]arkdown Toggle [C]hecklist")

        map({ "n", "x" }, "<leader>ml", function()
            apply_line_transform(cycle_list_checklist_line)
        end, "[M]arkdown Cycle [L]ist / Checklist")

        -- Links, Frontmatter, Templates, Spellcheck
        map({ "n", "x" }, "<leader>mw", insert_wikilink, "[M]arkdown Insert [W]ikilink")
        map("n", "<leader>mp", add_metadata_property, "[M]arkdown Add Metadata [P]roperty")
        map("n", "<leader>mt", insert_template, "[M]arkdown Insert [T]emplate")
        map("n", "<leader>ms", toggle_spellcheck, "[M]arkdown Toggle [S]pellcheck")
        map("n", "<leader>mm", function()
            local ok, snacks = pcall(require, "snacks")
            if ok and snacks.image then
                snacks.image.hover()
            else
                vim.notify("Snacks.image is not available", vim.log.levels.WARN)
            end
        end, "[M]arkdown Hover [M]ermaid / Image")

        -- Default Obsidian Formatting
        map({ "n", "x" }, "<leader>mb", function()
            toggle_inline_marker("**")
        end, "[M]arkdown Toggle [B]old")

        map({ "n", "x" }, "<leader>mi", function()
            toggle_inline_marker("*")
        end, "[M]arkdown Toggle [I]talic")

        map({ "n", "x" }, "<leader>mk", insert_markdown_link, "[M]arkdown Insert Lin[k]")
    end,
})

return M

# LazyVim Configuration Audit Report

**Environment:** Neovim v0.11.6 | LazyVim v15.14.0 | Linux  
**Date:** 2026-03-12

---

## Table of Contents

1. [Critical Issues](#1-critical-issues)
2. [Performance Issues](#2-performance-issues)
3. [Keymap Collisions](#3-keymap-collisions)
4. [Deprecated / Obsolete Code](#4-deprecated--obsolete-code)
5. [Plugin Architecture Issues](#5-plugin-architecture-issues)
6. [Missing Community Recommendations](#6-missing-community-recommendations)
7. [Minor Issues & Housekeeping](#7-minor-issues--housekeeping)
8. [Action Plan Summary](#8-action-plan-summary)

---

## 1. Critical Issues

### 1.1 Gitsigns: `config` Override Silently Removes All LazyVim Keymaps

**Files:** `lua/plugins/git.lua`, `lua/config/gitsigns.lua`  
**Severity:** CRITICAL

Your `git.lua` uses `config = function()` which **completely replaces** LazyVim's
gitsigns configuration. In lazy.nvim, a `config` function is a total override — it
does not merge with the upstream spec. This means you are **silently losing all of
LazyVim's gitsigns keymaps**:

| Lost Keymap | Action |
|-------------|--------|
| `]h` / `[h` | Navigate to next/prev hunk |
| `]H` / `[H` | First/last hunk |
| `<leader>ghs` | Stage hunk |
| `<leader>ghr` | Reset hunk |
| `<leader>ghS` | Stage buffer |
| `<leader>ghu` | Undo stage hunk |
| `<leader>ghR` | Reset buffer |
| `<leader>ghp` | Preview hunk inline |
| `<leader>ghb` | Blame line |
| `<leader>ghB` | Blame buffer |
| `<leader>ghd` | Diff this |
| `<leader>ghD` | Diff this ~ |
| `ih` (text object) | Select hunk |
| `<leader>uG` | Toggle git signs (Snacks) |

You also lose LazyVim's `event = "LazyFile"` lazy loading — your spec loads gitsigns
eagerly at startup.

**Fix:** Replace `config = function()` with `opts` merging. Delete `lua/config/gitsigns.lua`
and change `lua/plugins/git.lua` to:

```lua
return {
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        add          = { text = "│" },
        change       = { text = "│" },
        delete       = { text = "_" },
        topdelete    = { text = "‾" },
        changedelete = { text = "~" },
        untracked    = { text = "┆" },
      },
      current_line_blame = false,
      sign_priority = 6,
      update_debounce = 100,
      max_file_length = 40000,
      preview_config = {
        border = "single",
        style = "minimal",
        relative = "cursor",
        row = 0,
        col = 1,
      },
    },
  },
}
```

This preserves all LazyVim keymaps, lazy loading, and staged change indicators while
still applying your custom sign characters.

---

### 1.2 Treesitter: Complete Config Override Breaks LazyVim Integration

**File:** `lua/plugins/treesitter.lua`  
**Severity:** CRITICAL

Same problem as gitsigns. Your `config = function()` **entirely replaces** LazyVim's
treesitter setup. Consequences:

- **Lost features:** Treesitter-based folding, LazyVim's indent/highlight flags,
  incremental selection
- **Missing parsers:** Your list is missing `diff`, `markdown`, `markdown_inline`,
  `python`, `toml`, `tsx`, `typescript`, `xml`, `yaml` (all in LazyVim's defaults)
- **`lazy = false` is unnecessary:** LazyVim lazy-loads treesitter via
  `event = { "LazyFile", "VeryLazy" }`. Your `lazy = false` forces synchronous
  startup loading, adding ~20-50ms to startup time
- **`build = ":TSUpdate"` may conflict** with LazyVim's custom build function

**Fix:** Delete your treesitter spec entirely, or convert to `opts`-only to add
your extra parsers:

```lua
return {
  "nvim-treesitter/nvim-treesitter",
  opts = {
    ensure_installed = {
      -- parsers not already in LazyVim defaults
      "c", "cpp", "c_sharp", "css", "sql",
    },
  },
}
```

---

### 1.3 `<C-o>` Remapped — Jumplist Navigation Destroyed

**File:** `lua/plugins/opencode.lua:48`  
**Severity:** CRITICAL

```lua
vim.keymap.set({ "n", "t" }, "<C-o>", function()
  require("opencode").toggle()
end, { desc = "Toggle opencode" })
```

`<C-o>` is one of Vim's most fundamental motions — it jumps backward through the
jumplist. Every `gd`, search, `gg`, or cross-file jump relies on `<C-o>` to return.
Overriding it in normal mode makes it impossible to navigate back through jump
history.

**Fix:** Remap opencode toggle to a less destructive key:

```lua
-- Option A: leader-based
vim.keymap.set({ "n", "t" }, "<leader>oo", function()
  require("opencode").toggle()
end, { desc = "Toggle opencode" })

-- Option B: Ctrl key that doesn't override core motions
vim.keymap.set({ "n", "t" }, "<C-\\>", function()
  require("opencode").toggle()
end, { desc = "Toggle opencode" })
```

---

## 2. Performance Issues

### 2.1 Toggleterm: Top-Level `require()` Executes at Spec Parse Time

**File:** `lua/plugins/toggleterm.lua`  
**Severity:** HIGH

```lua
local terminal_config = require("config.terminal")           -- runs at startup!
local has_local_config, local_overrides = pcall(require, "config.local")  -- runs at startup!
```

These `require()` calls sit at the **top level** of the plugin spec file. lazy.nvim
evaluates all spec files during startup to build its dependency graph. This code runs
before any plugin loads, defeating lazy loading. If these modules ever require plugin
code, it will cascade-load plugins prematurely.

**Fix:**

```lua
return {
  "akinsho/toggleterm.nvim",
  version = "*",
  opts = function()
    local terminal_config = require("config.terminal")
    local local_config = {}
    local has_local_config, local_overrides = pcall(require, "config.local")
    if has_local_config and local_overrides.terminal then
      local_config = local_overrides.terminal
    end
    return vim.tbl_extend("force", terminal_config, local_config)
  end,
}
```

### 2.2 `netrwPlugin` Not Disabled

**File:** `lua/config/lazy.lua:41-50`  
**Severity:** LOW-MEDIUM

You disable `gzip`, `tarPlugin`, `tohtml`, `tutor`, `zipPlugin` — but not
`netrwPlugin`. Since you use neo-tree as your file explorer, netrw is dead weight
that still registers autocommands and commands at startup.

**Fix:** Add `"netrwPlugin"` to `disabled_plugins`:

```lua
disabled_plugins = {
  "gzip",
  "netrwPlugin",
  "tarPlugin",
  "tohtml",
  "tutor",
  "zipPlugin",
},
```

### 2.3 `space = "·"` in Listchars — Rendering Overhead

**File:** `lua/config/options.lua:10`  
**Severity:** LOW

Rendering a visible glyph for **every single space character** in the buffer adds
non-trivial rendering work. On large files (10,000+ lines), this can cause
noticeable scroll lag depending on the terminal emulator.

`trail`, `tab`, `extends`, `precedes` are fine — they only render in specific
situations. The `eol` marker adds one glyph per line (minor cost).

**Recommendation:** Remove `space = "·"` unless you actively need to audit whitespace.
Keep the rest.

### 2.4 Plugin Update Checker

**File:** `lua/config/lazy.lua:34-37`  
**Severity:** LOW

`checker = { enabled = true }` runs periodic `git ls-remote` for every plugin
(~30 network requests per hour). No startup impact, but on metered connections
consider increasing the interval:

```lua
checker = { enabled = true, notify = false, frequency = 86400 }, -- daily
```

---

## 3. Keymap Collisions

### 3.1 Summary Table

| Key | Mode | Your Mapping | Overrides | Severity | Mitigated? |
|-----|------|-------------|-----------|----------|------------|
| `<C-o>` | n,t | opencode toggle | **Jumplist backward** | **CRITICAL** | NO |
| `<C-a>` | n,x | opencode ask | Increment number | MEDIUM | Partial (`+` in n only) |
| `<C-x>` | n,x | opencode select | Decrement number | MEDIUM | Partial (`-` in n only) |
| `<C-t>` | all | toggleterm | Tag stack / insert indent | MEDIUM | NO |
| `<S-C-u>` | n | opencode scroll | Possibly `<C-u>` | CONDITIONAL | Terminal-dependent |
| `<S-C-d>` | n | opencode scroll | Possibly `<C-d>` | CONDITIONAL | Terminal-dependent |
| `+` | n | Increment (remap) | Native `+` (next line) | LOW | Acceptable |
| `-` | n | Decrement (remap) | Native `-` (prev line) | LOW | Acceptable |
| `go` | n,x | opencode operator | Native go-to-byte | LOW | Rarely used |

### 3.2 Details on Partial Mitigations

**`<C-a>` / `<C-x>` visual mode gap:** Your `+` and `-` remaps only cover normal
mode. In visual mode, native `<C-a>` (create ascending number sequences on
multi-line selections) and `<C-x>` are permanently lost.

**Fix:** Add visual-mode remaps:

```lua
vim.keymap.set("x", "+", "<C-a>", { desc = "Increment", noremap = true })
vim.keymap.set("x", "-", "<C-x>", { desc = "Decrement", noremap = true })
```

### 3.3 `<S-C-u>` / `<S-C-d>` Terminal Compatibility

These key combinations are only distinguishable from `<C-u>` / `<C-d>` in terminals
that support the kitty keyboard protocol (kitty, WezTerm, ghostty, foot). In
terminals that don't (standard xterm, tmux without `extended-keys`), these mappings
will **override core half-page scrolling**, making the editor unusable.

**Recommendation:** Test in your terminal. If you use tmux, ensure `set -s extended-keys on`
is in your tmux.conf.

### 3.4 Dual Picker: Telescope Alongside Snacks Picker

**Files:** `lua/plugins/telescope.lua`, `lazyvim.json`

LazyVim v15 defaults to `snacks.picker` as its picker backend. Your `lazyvim.json`
has an empty extras array — no picker extra is explicitly enabled. You manually
load telescope with custom keymaps for `<leader>/` and `<leader>ff`.

This creates an ambiguous state: LazyVim's internal `LazyVim.pick()` calls (used
by various default keymaps like `<leader><space>`, `<leader>,`, `<leader>sg`, etc.)
may not route to telescope since the telescope extra isn't enabled.

**Fix — choose one:**

**Option A** — Use telescope as your picker (recommended if you prefer telescope):
1. Add `"editor.telescope"` to extras in `lazyvim.json`
2. Remove the manual telescope spec in `lua/plugins/telescope.lua`, or keep only
   the `opts` customization
3. Remove the `version = "0.1.5"` pin (see section 4.2)

**Option B** — Use snacks.picker (LazyVim's recommended default):
1. Add `"editor.snacks_picker"` to extras in `lazyvim.json`
2. Delete `lua/plugins/telescope.lua`
3. Customize snacks.picker via its opts if needed

---

## 4. Deprecated / Obsolete Code

### 4.1 `snippet_diff.lua` Uses Deprecated API

**File:** `lua/snippet_diff.lua:37-47`  
**Severity:** MEDIUM

Six calls to `vim.api.nvim_buf_set_option()` — deprecated since Neovim 0.11, will
be removed in a future release.

**Fix:** Replace with `vim.bo[bufnr]`:

```lua
-- Before (deprecated):
vim.api.nvim_buf_set_option(buf1, "buftype", "nofile")
vim.api.nvim_buf_set_option(buf1, "bufhidden", "wipe")
vim.api.nvim_buf_set_option(buf1, "swapfile", false)

-- After:
vim.bo[buf1].buftype = "nofile"
vim.bo[buf1].bufhidden = "wipe"
vim.bo[buf1].swapfile = false
```

Apply the same fix for `buf2` on lines 45-47.

### 4.2 Telescope Pinned to v0.1.5 — 6 Releases Behind

**File:** `lua/plugins/telescope.lua:5`  
**Severity:** MEDIUM

You pin `version = "0.1.5"`. The latest release is **v0.2.1**. You're missing
6 releases of bug fixes and improvements. The LazyVim telescope extra explicitly
recommends `version = false`.

**Fix:** Remove the version pin or update it:

```lua
version = false,  -- use latest HEAD (recommended by LazyVim)
```

### 4.3 `.neoconf.json` — Vestigial File

**File:** `.neoconf.json`  
**Severity:** LOW

This file references `neodev` and `neoconf` plugins — both deprecated. LazyVim
replaced `neodev.nvim` with `lazydev.nvim` (already active in your config). The
`neoconf` extra is not enabled. This file does nothing.

**Fix:** Delete `.neoconf.json`.

### 4.4 `Untitled` File in Config Root

**File:** `Untitled`  
**Severity:** LOW

Contains a single line: `git config --local username`. This is clearly a scratch
note, not a config file. It's tracked by git.

**Fix:** Delete it and add it to `.gitignore`, or just delete it.

---

## 5. Plugin Architecture Issues

### 5.1 The `config` vs `opts` Anti-Pattern

This is the most pervasive issue in your config. The `config = function()` pattern
is a **total override** in lazy.nvim — it replaces everything the upstream spec
(LazyVim) sets up. Three of your plugin specs use this anti-pattern:

| Plugin | File | Impact |
|--------|------|--------|
| gitsigns | `lua/plugins/git.lua` | Loses 15+ keymaps, lazy loading |
| treesitter | `lua/plugins/treesitter.lua` | Loses folding, indent, lazy loading |
| opencode | `lua/plugins/opencode.lua` | Intentional (new plugin, no upstream) |

**Rule of thumb:** Only use `config = function()` for plugins that LazyVim does NOT
ship (like opencode.nvim). For LazyVim-managed plugins, always use `opts` or
`opts = function(_, opts)` to merge with the upstream configuration.

### 5.2 `example.lua` — Dead Code

**File:** `lua/plugins/example.lua`  
**Severity:** LOW

This is the LazyVim starter template file. It early-returns `{}` on line 3 and
contributes nothing. The 200+ lines of commented examples add confusion and clutter.

**Fix:** Delete the file. You can always reference LazyVim's documentation for
example patterns.

### 5.3 No LazyVim Extras Enabled

**File:** `lazyvim.json`

Your extras array is completely empty:

```json
{ "extras": [] }
```

LazyVim extras are curated, well-tested plugin bundles for specific workflows.
Not using any means you're missing out on significant productivity features.
See Section 6 for recommendations.

---

## 6. Missing Community Recommendations

### 6.1 Recommended LazyVim Extras for Your Workflow

Based on the languages in your treesitter parser list and plugin choices, you appear
to work with C#, JavaScript, HTML/CSS, SQL, and FoxPro. Here are recommended extras:

#### High Priority

| Extra | Why |
|-------|-----|
| `editor.telescope` or `editor.snacks_picker` | Fix the picker routing issue (Section 3.4) |
| `lang.json` | JSON schema validation, better formatting |
| `lang.typescript` | Full TypeScript/JavaScript LSP integration with ts_ls |
| `formatting.prettier` | Auto-format HTML, CSS, JS, JSON, Markdown |
| `lang.markdown` | Better markdown rendering, preview, concealing |

#### Medium Priority

| Extra | Why |
|-------|-----|
| `lang.clangd` | If you work with C/C++ beyond treesitter highlighting |
| `lang.sql` | SQL formatting, LSP, and database tools |
| `lang.docker` | If you use Docker (Dockerfile LSP, compose support) |
| `ui.treesitter-context` | Shows current function/class at top of window — excellent for large files |
| `coding.mini-surround` | Quickly add/change/delete surrounding characters (`cs"'`, `ysiw)`, etc.) |
| `editor.harpoon2` | Bookmark and quickly jump between frequently-edited files |

#### Low Priority

| Extra | Why |
|-------|-----|
| `coding.yanky` | Better yank/paste history with telescope/picker integration |
| `util.project` | Project management and quick project switching |
| `test.core` | If you write tests (neotest integration) |
| `dap.core` | If you need debugging (breakpoints, step-through, watch) |

### 6.2 Missing Plugins Worth Considering

| Plugin | Purpose | Why |
|--------|---------|-----|
| `stevearc/oil.nvim` | File manager as a buffer | Faster than neo-tree for quick renames/moves — edit your filesystem like a buffer |
| `vim-matchup` | Enhanced `%` matching | Better pair matching than built-in matchparen, integrates with treesitter |
| `nvim-spectre` or `grug-far` | Find and replace across files | You already have `grug-far` via LazyVim — learn to use it with `<leader>sr` |
| `undotree` | Undo history visualization | Navigate complex undo history visually |
| `nvim-ufo` | Better code folding | Superior fold experience with treesitter and LSP providers |

### 6.3 Options You Might Want

Add to `lua/config/options.lua`:

```lua
-- Persistent undo (survive nvim restarts)
vim.opt.undofile = true

-- Better search behavior
vim.opt.ignorecase = true   -- you have this commented out — uncomment it
vim.opt.smartcase = true     -- already set

-- Scroll context — keep N lines visible above/below cursor
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

-- Faster update time (improves gitsigns, diagnostics responsiveness)
vim.opt.updatetime = 200

-- Split behavior
vim.opt.splitright = true
vim.opt.splitbelow = true
```

Note: LazyVim already sets many of these. Check LazyVim's defaults before adding
duplicates: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

---

## 7. Minor Issues & Housekeeping

### 7.1 Autocmd in `options.lua` — Wrong Place

**File:** `lua/config/options.lua:23-30`

The `FileType` autocmd for disabling autoindent on FoxPro files is placed in
`options.lua`. By convention, autocmds belong in `lua/config/autocmds.lua` (which
is currently empty). This isn't a functional issue but violates LazyVim's config
conventions.

### 7.2 Neo-tree `g.` Mapping: Redundant `chdir` + `lcd`

**File:** `lua/plugins/neo-tree.lua:69-70`

```lua
vim.fn.chdir(dir)
vim.cmd("lcd " .. vim.fn.fnameescape(dir))
```

`vim.fn.chdir()` sets the **global** working directory. `lcd` sets the
**window-local** directory. These conflict: `lcd` overrides `chdir` for the
current window, while other windows keep the `chdir` value. Pick one:

- Use `vim.cmd.cd(dir)` for global cwd change
- Use `vim.cmd.lcd(dir)` for window-local only

### 7.3 `stylua.toml` Uses Spaces but `options.lua` Uses Tabs

**Files:** `stylua.toml`, `lua/config/options.lua:18`

Your stylua config uses `indent_type = "Spaces"` with `indent_width = 2`, but
your nvim options set `expandtab = false` (real tabs) with `tabstop = 4`. This
means:

- Lua files formatted by stylua will use 2-space indentation
- All other files will use real tabs with width 4
- This is inconsistent — your `git.lua` already uses tabs (not stylua-formatted)

This isn't necessarily wrong (different rules for Lua vs other languages), but
ensure your conform.nvim or formatting setup actually runs stylua on Lua files.

### 7.4 Duplicate Ignore Patterns in Telescope

**File:** `lua/plugins/telescope.lua`

FoxPro file exclusions (`*.vct`, `*.vcx`) appear in **three places**:

1. `vimgrep_arguments` (lines 54-61) — via `-g` and `--iglob`
2. `file_ignore_patterns` (lines 85-91) — via Lua patterns
3. `pickers.find_files.find_command` (lines 115-122) — via `-g` and `--iglob`

This is redundant. The `file_ignore_patterns` option applies globally to all
telescope pickers. The `-g` flags in `vimgrep_arguments` and `find_command` are
additional (they apply at the rg level before telescope even sees results).

**Recommendation:** Consolidate to `file_ignore_patterns` only, or to the rg-level
excludes only. Having both is not harmful but adds maintenance burden.

---

## 8. Action Plan Summary

### Immediate (Fix Now)

| # | Issue | File | Effort |
|---|-------|------|--------|
| 1 | Gitsigns `config` override — use `opts` instead | `git.lua`, `config/gitsigns.lua` | 5 min |
| 2 | Treesitter `config` override — use `opts` or delete | `treesitter.lua` | 5 min |
| 3 | `<C-o>` override — remap opencode toggle | `opencode.lua` | 2 min |
| 4 | Toggleterm top-level `require()` — move inside `opts` | `toggleterm.lua` | 5 min |

### Short Term (This Week)

| # | Issue | File | Effort |
|---|-------|------|--------|
| 5 | Choose and enable a picker extra (telescope or snacks) | `lazyvim.json` | 5 min |
| 6 | Remove telescope version pin `0.1.5` | `telescope.lua` | 1 min |
| 7 | Fix deprecated `nvim_buf_set_option` calls | `snippet_diff.lua` | 5 min |
| 8 | Delete `.neoconf.json` | `.neoconf.json` | 1 min |
| 9 | Delete `example.lua` | `plugins/example.lua` | 1 min |
| 10 | Delete `Untitled` | `Untitled` | 1 min |
| 11 | Disable `netrwPlugin` | `lazy.lua` | 1 min |

### Medium Term (Explore When Ready)

| # | Action | Impact |
|---|--------|--------|
| 12 | Enable recommended LazyVim extras | Better LSP, formatting, workflow |
| 13 | Add visual-mode `+`/`-` remaps | Restore visual increment/decrement |
| 14 | Move autocmd from `options.lua` to `autocmds.lua` | Convention compliance |
| 15 | Remove `space = "·"` from listchars | Better scroll performance on large files |
| 16 | Fix neo-tree `chdir`/`lcd` redundancy | Predictable cwd behavior |

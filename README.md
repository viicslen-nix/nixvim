<div align="center">

# NixVim

**A standalone Neovim, configured with [NixVim](https://github.com/nix-community/nixvim) and built as a single package.**

[![NixOS unstable](https://img.shields.io/badge/nixpkgs-unstable-5277C3?style=flat-square&logo=nixos&logoColor=white)](https://nixos.org)
[![NixVim](https://img.shields.io/badge/built_with-NixVim-7EBAE4?style=flat-square&logo=neovim&logoColor=white)](https://github.com/nix-community/nixvim)
[![flake-parts](https://img.shields.io/badge/flake-parts-7EBAE4?style=flat-square&logo=nixos&logoColor=white)](https://flake.parts)

</div>

A personal Neovim, tuned for PHP/Laravel and TypeScript/Vue work. The
`personal` preset of [viicslen-nix/nixos](https://github.com/viicslen-nix/nixos)
installs it. Only `x86_64-linux` is built.

## Try it

```bash
nix run github:viicslen-nix/nixvim
```

## What's in it

| | |
| --- | --- |
| **LSP** | intelephense, nil, ts_ls + Vue plugin, vue_ls, pyright, gopls, lua_ls, bashls, html, cssls, tailwindcss, eslint, terraformls, marksman, sqls, clangd, zls |
| **Laravel** | laravel.nvim, `laravel_lsp` (only where `artisan` exists), neotest-pest |
| **UI** | OneDark darker, lualine, bufferline, alpha, which-key, trouble, lspsaga |
| **Navigation** | Telescope, snacks explorer, leap, toggleterm, tabnv terminal tabs |
| **Editing** | Treesitter, nvim-cmp + LuaSnip, comment, autopairs, surround |
| **Git** | gitsigns, fugitive, git-conflict, gitlinker, worktrees.nvim, lazygit |
| **Tests / debug** | neotest, nvim-dap + UI |
| **AI** | Supermaven completion; Avante on Claude Code (ACP, uses its login) with MCPHub |

## Use it as a flake input

```nix
{
  inputs.nixvim.url = "github:viicslen-nix/nixvim";
  # NixOS:
  environment.systemPackages = [inputs.nixvim.packages.x86_64-linux.default];
}
```

One option of its own, `phpantom.enable` (off), adds the PHPantom PHP
language server. Set it with NixVim's `extend`:

```nix
inputs.nixvim.packages.x86_64-linux.default.extend {phpantom.enable = true;}
```

<details>
<summary><b>All outputs</b></summary>

| Output | What |
| --- | --- |
| `packages.default` / `apps.default` | The configured Neovim |
| `packages.<name>` | Bundled custom pieces: `laravel-nvim`, `worktrees-nvim`, `neotest-pest`, `tabnv-nvim`, `mcphub-nvim`, `mcp-hub`, `phpantom-lsp`, `pun`, `laravel-lsp` |
| `devShells.default` | nom, alejandra |
| `formatter`, `checks` | treefmt, statix |

The custom pieces come from
[viicslen-nix/packages](https://github.com/viicslen-nix/packages) and
[mcphub.nvim](https://github.com/ravitemer/mcphub.nvim).

</details>

## Keybindings

Leader is <kbd>Space</kbd>; wait after it and which-key lists the rest.
Groups by prefix: `f` find, `g` git and LSP, `gw` worktrees, `ll` Laravel,
`t` tests, `d` debug, `x` diagnostics.

<details>
<summary><b>Full reference</b></summary>

| Key | Action |
| --- | --- |
| `<C-s>` | Save (normal, visual, insert) |
| `jk` | Leave insert mode |
| `<C-/>` | Toggle comment |
| `<Tab>` / `<S-Tab>` | Next / previous buffer |
| `<leader>q` | Close buffer |
| `<C-h/j/k/l>` | Move between windows |
| `<leader>e` / `<C-\>` | Explorer / floating terminal |
| `<leader><leader>t` `v` `h` `f` | Terminal in a tab, vertical split, horizontal split, float |
| `<leader><leader>n` `p` `r` `q` `s` | Next tab, previous, rename, close; SSH picker |
| `<C-Space>` | Leave terminal mode, for Vim motions over the output (twice inside tmux) |
| `<leader>cf` | Copy relative path |
| `<leader>;` / `<leader>,` | Append `;` / `,` |
| `<leader>ff` `fg` `fb` `fh` `fr` `fc` `fd` | Files, grep, buffers, help, recent, commands, diagnostics |
| `gd` / `gD` / `gt` / `gi` | Definition / references / type / implementations |
| `<leader>gD` | Declaration |
| `K`, `<leader>pd`, `<leader>gr` | Hover, peek definition, Lspsaga finder |
| `<leader>ca` / `<leader>rn` | Code action / rename |
| `<leader>j` / `<leader>k` | Next / previous diagnostic |
| `<leader>ls` `lx` `lr` | Start / stop / restart LSP |
| `<leader>gg` `gs` `gl` | Lazygit, fugitive, copy git link |
| `<leader>gws` `gwc` `gwa` | Worktree picker, new, from branch |
| `<leader>lla` `llr` `llm` | Artisan, routes, related |
| `<leader>tt` `tf` `to` | Nearest test, file, output |
| `<leader>db` `dc` `di` `do` `du` | Breakpoint, continue, step in, step over, DAP UI |
| `<leader>xx` `xd` `xq` `xl` `xs` `xL` | Trouble: all, buffer, quickfix, loclist, symbols, LSP |
| `<leader>xp` | Analyse the PHP file with Pun (projects with a `pun.toml`, which also format on save) |
| `<M-L>` / `<M-l>` / `<M-]>` | Supermaven: accept, accept word, clear |

</details>

## Working on it

```bash
nix run           # try it in place
nix develop       # nom, alejandra
nix fmt           # deadnix, statix, alejandra
nix flake check
```

Read [`AGENTS.md`](AGENTS.md) before adding a plugin: prefer a NixVim or
plugin option over custom Lua. Inside Neovim, `:checkhealth vim.lsp` shows
which servers attached.

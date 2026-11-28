# Personal key reference

Generated from `lua/keymaps.lua`. `<leader>` means Space; modes: n = normal, x = visual, v = visual + select, o = operator, i = insert, t = terminal. Letter case matters. Plugin defaults are separate from these personal choices.

Printable German explanations, plugin defaults and diagrams are included in the
[49-page plugin cheatsheet](../pdf/Neovim-Keybindings-Plugin-Cheatsheet-2026-11-22.pdf).
Open the PDF in a PDF viewer; this Markdown table remains the compact personal-key reference.

## Window navigation

| Keys | Mode | Action |
| --- | --- | --- |
| `<C-h>` | n | Focus window left |
| `<C-j>` | n | Focus window below |
| `<C-k>` | n | Focus window above |
| `<C-l>` | n | Focus window right |
| `<C-\>` | n | Focus previous window |

## General editing and tools

| Keys | Mode | Action |
| --- | --- | --- |
| `K` | n | Show context information |
| `<F1>` | n | Show configuration help |
| `<F1>` | i, x | Show configuration help |
| `<S-F1>` | n | Show Neovim help |
| `<S-F1>` | i, x | Show Neovim help |
| `<leader>?` | n | Find active keybindings |
| `ZX` | n | Quit without saving |
| `<C-c>` | n | Close buffer |
| `<C-c>` | t | Close terminal buffer |
| `<leader>nt` | n | Open terminal |
| `<leader>tt` | n | Toggle terminal |
| `<leader><leader>` | n, x, o | Leap to target |
| `<leader>GG` | n | Empty buffer (keep clipboard) |
| `<leader>be` | n | Empty buffer (keep clipboard) |
| `;` | n | Enter command line |
| `jk` | i | Leave insert mode |
| `jj` | i | Leave insert mode |
| `<Esc>` | t | Leave terminal input |
| `jj` | t | Leave terminal input |
| `<leader><S-Tab>` | n | Previous buffer |
| `<leader><Tab>` | n | Next buffer |
| `<S-Tab>` | n | Previous tab |
| `<Tab>` | n | Next tab |
| `<leader>to` | n | Open new tab |
| `<leader>tc` | n | Close tab |
| `<leader>tf` | n | Find file in new tab |
| `-` | n | Open directory |
| `<leader>-` | n | Open directory in split |
| `<leader>ee` | n | Toggle file tree |
| `<leader>wr` | n | Restore session |
| `<leader>ws` | n | Save session |
| `<leader>wd` | n | Delete session |
| `<leader>nl` | n | Toggle indent guides |
| `<leader>nh` | n | Toggle search highlighting |
| `<leader>nn` | n | Insert escaped newline in string |
| `<leader>nz` | n | Toggle folds |
| `<leader>nd` | n | Toggle diagnostic display |
| `dc` | n | Delete comment |
| `<leader>cf` | n, v | Format buffer or selection |
| `<A-d>` | n | Select matching word with multiple cursors |
| `ga` | n, x | Align text |
| `<leader>cp` | n | Toggle Copilot |
| `<leader>np` | n | Print buffer |
| `<leader>oo` | n | Open Neorg index |
| `<leader>op` | n | Preview formula |
| `<leader>or` | n | Toggle formula rendering |
| `<C-0>` | n | Copy command output to clipboard |
| `gF` | n | Open referenced file or create buffer |
| `gx` | n | Open link or local file |
| ``<leader>``` | n | Add file to Harpoon |
| `<leader>~` | n | Open Harpoon menu |
| `<leader>1` | n | Open Harpoon file 1 |
| `<leader>2` | n | Open Harpoon file 2 |
| `<leader>3` | n | Open Harpoon file 3 |
| `<leader>4` | n | Open Harpoon file 4 |

## Search

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>ff` | n | Find files |
| `<leader>fr` | n | Find recent files |
| `<leader>fs` | n | Search project text |
| `<leader>fc` | n | Find word under cursor |
| `<leader>ft` | n | Find TODO comments |

## Docpair

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>pp` | n | Open documentation pair |
| `<leader>pm` | n | Next documentation view |
| `<leader>pa` | n | Open or add documentation |
| `<leader>ps` | n | Toggle source comments |
| `<leader>pq` | n | Close documentation pair |
| `<leader>pb` | n | Previous documentation link |
| `<leader>pf` | n | Next documentation link |

## Surround

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>ss` | n | Surround motion |
| `<leader>sl` | n | Surround current line |
| `<leader>sv` | x | Surround selection |
| `<leader>sl` | x | Surround selected lines |
| `<leader>sd` | n | Delete surrounding pair |
| `<leader>sc` | n | Change surrounding pair |

## Diagnostics and lists

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>xx` | n | Toggle project diagnostics |
| `<leader>xX` | n | Toggle buffer diagnostics |
| `<leader>cs` | n | Toggle symbol outline |
| `<leader>cl` | n | Toggle LSP results |
| `<leader>xL` | n | Toggle location list |
| `<leader>xQ` | n | Toggle quickfix list |
| `<leader>xt` | n | Toggle TODO list |

## Diagnostic navigation

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>D` | n | Find buffer diagnostics |
| `<leader>d` | n | Show line diagnostics |
| `[d` | n | Previous diagnostic |
| `]d` | n | Next diagnostic |

## Window maximization

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>mm` | n | Toggle maximized window |

## LazyGit

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>hg` | n | Open LazyGit |

## Open wiki

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>ow` | n | Open Vimwiki index |

## TODO navigation

| Keys | Mode | Action |
| --- | --- | --- |
| `]t` | n | Next TODO comment |
| `[t` | n | Previous TODO comment |

## Substitution

| Keys | Mode | Action |
| --- | --- | --- |
| `gs` | n | Substitute motion |
| `gS` | n | Substitute line |
| `gs` | x | Substitute selection |

## C/C++ buffers only

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>Kc` | n | Select project C/C++ profile |
| `<leader>Kb` | n | Select file C/C++ profile |
| `<leader>Ki` | n | Show effective C/C++ settings |
| `<leader>Ks` | n | Switch source and header |
| `<leader>Kr` | n | Refresh include paths |
| `<leader>Ko` | n | Find document symbols |
| `<leader>Kw` | n | Find workspace symbols |
| `<leader>Kp` | n | Index C/C++ project |
| `<leader>fi` | n | Find SDK header |
| `<leader>fm` | n | Show C/C++ manual page |
| `gf` | n | Open included or referenced file |

## Python buffers only

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>k` | n | Show Python LSP hover |
| `<leader>fm` | n | Show Python manual documentation |
| `<leader>fd` | n | Find Python documentation in browser |
| `<leader>nv` | n | Select Python environment |

## KickAssembler buffers only

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>ka` | n | Assemble with KickAss |
| `<leader>kr` | n | Run PRG with VICE |
| `<leader>kl` | n | Install/Update KickAsm libraries |
| `<leader>fm` | n | Show 6502 instruction manual |

## Shell buffers only

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>fm` | n | Show command manual page |

## Help buffers only

| Keys | Mode | Action |
| --- | --- | --- |
| `q` | n | Close help window |

## Neorg buffers only

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>oc` | n | Cycle task state |
| `<leader>om` | n | Edit embedded code block |
| `<leader>od` | n | Insert date |
| `<leader>oi` | n | Invert list |
| `<leader>ol` | n | Toggle list type |
| `<leader>ota` | n | Mark task ambiguous |
| `<leader>otc` | n | Mark task cancelled |
| `<leader>otd` | n | Mark task done |
| `<leader>oth` | n | Mark task on-hold |
| `<leader>oti` | n | Mark task important |
| `<leader>otp` | n | Mark task pending |
| `<leader>otr` | n | Mark task recurring |
| `<leader>otu` | n | Mark task undone |

## Vimwiki buffers only

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>wr` | n | Rename wiki file |
| `<leader>wd` | n | Delete wiki file |
| `<leader>Wr` | n | Rename wiki file |
| `<leader>Wd` | n | Delete wiki file |

## Configured debugger or active session

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>Gb` | n | Toggle breakpoint |
| `<leader>Gc` | n | Start or continue debugging |
| `<leader>Go` | n | Step over |
| `<leader>Gi` | n | Step into |
| `<leader>GO` | n | Step out |
| `<leader>Gq` | n | Stop debugging |
| `<leader>Gu` | n | Open debugger windows |
| `<leader>GU` | n | Close debugger windows |

## Scratch buffer only

| Keys | Mode | Action |
| --- | --- | --- |
| `q` | n | Close scratch window |

## LSP capabilities (only when supported)

| Keys | Mode | Action |
| --- | --- | --- |
| `gR` | n | Find references |
| `gD` | n | Go to declaration |
| `gd` | n | Find definitions |
| `gi` | n | Find implementations |
| `gt` | n | Find type definitions |
| `<leader>ca` | n, v | Code actions |
| `<leader>rn` | n | Rename symbol |
| `<leader>co` | n | Find document symbols |
| `<leader>cw` | n | Find workspace symbols |
| `<leader>rs` | n | Restart buffer language servers |

`K` shows context information in every source language, including Python. It prefers LSP hover and uses a local documentation fallback where supported. `<leader>fm` explicitly opens the manual in C/C++, Python, shell and KickAssembler buffers. `<F1>` opens the configuration guide, `<S-F1>` opens Neovim help, and `<leader>?` searches the effective mappings in the current buffer.

## Plugin input interfaces

- Completion: Ctrl+j/k choose an entry, Ctrl+Space opens completion, Enter accepts an explicitly selected entry, Tab/Shift+Tab navigate completion or snippets, Ctrl+e cancels, Ctrl+b/f scroll documentation.
- Telescope: F1 shows picker controls in insert and normal mode. In insert mode, Ctrl+j/k choose a result, Ctrl+q sends selected results to Quickfix and opens Trouble, Ctrl+t opens Trouble. Normal-mode q closes the picker.
- Oil normal mode: F1 shows help, K previews the selected file, Space eh opens a horizontal split, Space er refreshes and Space ep opens the selected file with Docpair. Enter keeps Oil's ordinary action. Ctrl+h/j/k/l retain window navigation.
- Docpair: gx follows a documentation link. Ctrl+left-click follows a link in the document pane; normal clicks move the cursor. Space pb/pf move back/forward through followed links. All choices, including the mouse binding, live in lua/keymaps.lua.
- Nvim-tree: F1 or ? shows help, K shows file information, gK/gJ go to the first/last sibling, Ctrl+t goes to the parent directory. Ctrl+h/j/k/l retain window navigation.
- Alt+h/j/k/l move the current line or selection through vim-move. The modifier is central as `move_modifier`.
- Treesitter selection: Ctrl+Space starts/extends a selection; Backspace shrinks it.
- KickAssembler: Space ka assembles, Space kr runs with VICE, Space kl installs/updates libraries; only in KickAssembler buffers.
- Copilot suggestion: Ctrl+Alt+a accepts, Ctrl+Alt+j/k navigate, Ctrl+Alt+x dismisses. Panel: Ctrl+Alt+Enter accepts, Ctrl+Alt+r refreshes, Ctrl+Alt+o opens. Terminal support for these combinations varies.

## Git hunks (attached buffers)

| Keys | Action |
| --- | --- |
| `[h` / `]h` | Previous / next hunk |
| `<leader>hs` / `<leader>hr` | Stage / reset hunk or visual selection |
| `<leader>hS` / `<leader>hR` | Stage buffer / reset buffer hunks |
| `<leader>hu` / `<leader>hp` | Undo staging / preview hunk |
| `<leader>hb` / `<leader>hB` | Show blame / toggle line blame |
| `<leader>hd` / `<leader>hD` | Diff index / previous commit |
| `ih` | Select hunk in visual or operator mode |

Normal mode window navigation is intentionally consistent across editing and plugin buffers. Insert-mode completion and picker controls keep their established meaning.

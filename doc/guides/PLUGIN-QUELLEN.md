# Veröffentlichte Pluginquellen

Alle aktiven Lazy-Plugins werden als veröffentlichte Git-Repositories geladen.
Es gibt keine mitgelieferten veränderten Checkouts, keine `dir`-Umleitung auf
scripts/vendor und keine Update-Sperren für die früheren vier Problemstellen.
Die Lockdatei hält konkrete Commits fest; sie ersetzt keine Versionsfreigabe für
beliebige spätere Pluginstände.

- **Docpair:** IstiCusi/docpair.nvim, `31ab5f4ec31e4261ff6a0e141deb7f7d694049b0`.
  Verweise, History und Oil-Unterstützung sind veröffentlicht.
- **Zoxide:** IstiCusi/nvim-zoxide, `643e51c8c41ce0b39f2cae327d332ac844643e03`.
  Der Fork enthält den geprüften Fast-Event-Fix für beide Prozess-Callbacks.
- **Treesitter:** offizieller master, `cf12346a3414fa1b06af75c79faebe7f76df080a`.
  Seine Dateien werden nicht verändert.
- **Diagnostik-Schalter:** eigene Konfiguration in `lua/config/diagnostics.lua`;
  der bisher lokal angepasste Code bleibt samt Lizenz und Kompatibilitätsalias.
  Deshalb ist kein verändertes toggle-lsp-diagnostics-Repository mehr erforderlich.

## Treesitter und Neovim-Version

Der [offizielle master-README](https://github.com/nvim-treesitter/nvim-treesitter/blob/master/README.md)
nennt Neovim 0.10/0.11 und Tree-sitter-CLI bis 0.25.x. 0.12 wird dort ausdrücklich
nicht unterstützt. Wir behalten master für Neorg und die inkrementelle Auswahl.
Eine Migration auf die neue main-API wäre eine eigene funktionale Änderung.

`config.compat.treesitter_generation()` konfiguriert den Installer mit
`generate --abi <Editor-ABI>`. Damit wird das entfernte `--no-bindings` nicht
mehr an die CLI übergeben. Der konkrete Build wurde zusätzlich mit CLI 0.26.3
geprüft; das erweitert nicht die offizielle Upstream-Zusage. Der Query-Adapter
behandelt unter 0.12 geänderte Capture-Werte, ohne globale Neovim-APIs zu ersetzen.

Der unveränderte Installer verwendet noch die veraltete Tabellenform von
`vim.validate`. Das ist ein verbleibender Upstream-Aufruf, kein fehlgeschlagener
Parser-Build. Zig-tools enthält ebenfalls einen solchen Aufruf. Diese Befunde
werden dokumentiert, nicht durch Unterdrücken von Warnungen versteckt.

## Programme außerhalb von Lazy

Clective und KickNvim kommen von IstiCusi auf GitHub. Leap kommt wie bisher von
Codeberg. Die vorhandene AnyZig-Integration bleibt in `config/zig_links.lua`;
eine zweite Ziggate-Kopie wird nicht zusätzlich geladen.
Mason bezieht Server, Formatter und Linter. Treesitter lädt Grammatiken und baut
Parser. fzf-native und LuaSnip benötigen ihre Buildwerkzeuge. Deine persönlichen
Amiga-/Oscar64-Includes, KickAss.jar, Java/Emulator, ZVM-Zig/ZLS, FPC/pasls,
OpenDebugAD7 und GDB bleiben externe Voraussetzungen. Ebenso je nach Funktion:
zoxide, lazygit, rg/fd, Python, Node, ImageMagick, man, pdflatex/minted und lpr.
`:checkhealth phonon` benennt fehlende Programme und Pfade.

## Konkrete Lazy-Quellen und Lockdatei

| Lazy-Name | Quelle | Commit |
| --- | --- | --- |
| Comment.nvim | [github.com/numToStr/Comment.nvim](https://github.com/numToStr/Comment.nvim) | `e30b7f2008e52442154b66f7c519bfd2f1e32acb` |
| LuaSnip | [github.com/L3MON4D3/LuaSnip](https://github.com/L3MON4D3/LuaSnip) | `642b0c595e11608b4c18219e93b88d7637af27bc` |
| auto-session | [github.com/rmagatti/auto-session](https://github.com/rmagatti/auto-session) | `02a5588f677970a9bc784115c62bef9e5855499b` |
| bufferline.nvim | [github.com/akinsho/bufferline.nvim](https://github.com/akinsho/bufferline.nvim) | `655133c3b4c3e5e05ec549b9f8cc2894ac6f51b3` |
| c64-vim-color-scheme | [github.com/tssm/c64-vim-color-scheme](https://github.com/tssm/c64-vim-color-scheme) | `e5deaa7302ffdd5374ebf87d000f5bca53079468` |
| catppuccin | [github.com/catppuccin/nvim](https://github.com/catppuccin/nvim) | `edefef779ab08ce1a4a404713e3012b0d202bd35` |
| clective | [github.com/IstiCusi/Clective.nvim](https://github.com/IstiCusi/Clective.nvim) | `211f3e6c11b187d1f065d786d01c9702cc9ec172` |
| cmake-tools.nvim | [github.com/Civitasv/cmake-tools.nvim](https://github.com/Civitasv/cmake-tools.nvim) | `782a254c62a61af1d4febddd0d6dbc5ea414a027` |
| cmp-buffer | [github.com/hrsh7th/cmp-buffer](https://github.com/hrsh7th/cmp-buffer) | `b74fab3656eea9de20a9b8116afa3cfc4ec09657` |
| cmp-calc | [github.com/hrsh7th/cmp-calc](https://github.com/hrsh7th/cmp-calc) | `5947b412da67306c5b68698a02a846760059be2e` |
| cmp-nvim-lsp | [github.com/hrsh7th/cmp-nvim-lsp](https://github.com/hrsh7th/cmp-nvim-lsp) | `cd4ee08a988deb47ac3726f418fb27fe1a95729d` |
| cmp-path | [github.com/hrsh7th/cmp-path](https://github.com/hrsh7th/cmp-path) | `c642487086dbd9a93160e1679a1327be111cbc25` |
| cmp_luasnip | [github.com/saadparwaiz1/cmp_luasnip](https://github.com/saadparwaiz1/cmp_luasnip) | `98d9cb5c2c38532bd9bdb481067b20fea8f32e90` |
| conform.nvim | [github.com/stevearc/conform.nvim](https://github.com/stevearc/conform.nvim) | `016802de402556da54c36bd7359b441266b01cdd` |
| copilot-cmp | [github.com/zbirenbaum/copilot-cmp](https://github.com/zbirenbaum/copilot-cmp) | `15fc12af3d0109fa76b60b5cffa1373697e261d1` |
| copilot.lua | [github.com/zbirenbaum/copilot.lua](https://github.com/zbirenbaum/copilot.lua) | `ba6c1c7e7b2b6b0a93838097bd09c7c83afa30d3` |
| docpair.nvim | [github.com/IstiCusi/docpair.nvim](https://github.com/IstiCusi/docpair.nvim) | `31ab5f4ec31e4261ff6a0e141deb7f7d694049b0` |
| dressing.nvim | [github.com/stevearc/dressing.nvim](https://github.com/stevearc/dressing.nvim) | `2d7c2db2507fa3c4956142ee607431ddb2828639` |
| friendly-snippets | [github.com/rafamadriz/friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | `7a1c9f7897a4eb078b157a04c7af81e5869215b1` |
| gitsigns.nvim | [github.com/lewis6991/gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | `c0862d382a35b7b45757d8d151a6a634c09bf3ce` |
| godbolt.nvim | [github.com/p00f/godbolt.nvim](https://github.com/p00f/godbolt.nvim) | `c152af0013f5cd128736b290a3225e7d87525f1f` |
| gruber-darker.nvim | [github.com/blazkowolf/gruber-darker.nvim](https://github.com/blazkowolf/gruber-darker.nvim) | `35cb97959ef01f7193c94c404c13ddb3d4346654` |
| harpoon | [github.com/ThePrimeagen/harpoon](https://github.com/ThePrimeagen/harpoon) | `87b1a3506211538f460786c23f98ec63ad9af4e5` |
| image.nvim | [github.com/3rd/image.nvim](https://github.com/3rd/image.nvim) | `365e2ace0f619164ae6fd2f6f1d2807775dd6849` |
| indent-blankline.nvim | [github.com/lukas-reineke/indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) | `f1e186e44d3b7f9ae918008e2c28ce37c6023d2d` |
| kicknvim | [github.com/IstiCusi/kicknvim](https://github.com/IstiCusi/kicknvim) | `93e609ec43d5a2f2c0e91895e17a7321654cf830` |
| kitty-scrollback.nvim | [github.com/mikesmithgh/kitty-scrollback.nvim](https://github.com/mikesmithgh/kitty-scrollback.nvim) | `4994c85e0f291598d0748488653c83cb698fd281` |
| lazy.nvim | [github.com/folke/lazy.nvim](https://github.com/folke/lazy.nvim) | `306a05526ada86a7b30af95c5cc81ffba93fef97` |
| lazydev.nvim | [github.com/folke/lazydev.nvim](https://github.com/folke/lazydev.nvim) | `ff2cbcba459b637ec3fd165a2be59b7bbaeedf0d` |
| lazygit.nvim | [github.com/kdheepak/lazygit.nvim](https://github.com/kdheepak/lazygit.nvim) | `9ffc6103926718f7070fb4017694543cd7dc9718` |
| leap.nvim | [codeberg.org/andyg/leap.nvim](https://codeberg.org/andyg/leap.nvim) | `277e04fad21e3af05a55cc414757b09a704f2a92` |
| lspkind.nvim | [github.com/onsails/lspkind.nvim](https://github.com/onsails/lspkind.nvim) | `c7274c48137396526b59d86232eabcdc7fed8a32` |
| lua-utils.nvim | [github.com/nvim-neorg/lua-utils.nvim](https://github.com/nvim-neorg/lua-utils.nvim) | `e565749421f4bbb5d2e85e37c3cef9d56553d8bd` |
| lualine.nvim | [github.com/nvim-lualine/lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | `221ce6b2d999187044529f49da6554a92f740a96` |
| mason-lspconfig.nvim | [github.com/mason-org/mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim) | `97ccf96bb2e7adb5f82975068bd4c7307d2afa8a` |
| mason-tool-installer.nvim | [github.com/WhoIsSethDaniel/mason-tool-installer.nvim](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim) | `443f1ef8b5e6bf47045cb2217b6f748a223cf7dc` |
| mason.nvim | [github.com/mason-org/mason.nvim](https://github.com/mason-org/mason.nvim) | `2a6940af80375532e5e9e7c1f2fc6319a1b7a69d` |
| mini.trailspace | [github.com/echasnovski/mini.trailspace](https://github.com/echasnovski/mini.trailspace) | `2b58478e717a8ea016d42f611cf7fbcf7b7c0037` |
| nabla.nvim | [github.com/jbyuki/nabla.nvim](https://github.com/jbyuki/nabla.nvim) | `9b69b709063ccf40ac36fabb4fff7d90b3736475` |
| neorg | [github.com/nvim-neorg/neorg](https://github.com/nvim-neorg/neorg) | `a09e0bb9b32e2d0406d4503ae8c1a7ad2ca83eae` |
| nui.nvim | [github.com/MunifTanjim/nui.nvim](https://github.com/MunifTanjim/nui.nvim) | `10fc361835c856ba4233ef5ea135b919bf3dce97` |
| nvim-autopairs | [github.com/windwp/nvim-autopairs](https://github.com/windwp/nvim-autopairs) | `3172f40c16563db871a58f20d205c710ad782311` |
| nvim-cmp | [github.com/hrsh7th/nvim-cmp](https://github.com/hrsh7th/nvim-cmp) | `fe29aba4117227a6df637bc41e4b4fb4e98864a0` |
| nvim-cmp-buffer-lines | [github.com/amarakon/nvim-cmp-buffer-lines](https://github.com/amarakon/nvim-cmp-buffer-lines) | `924ccc04dc5c919b6baa05d45818025baa82699a` |
| nvim-dap | [github.com/mfussenegger/nvim-dap](https://github.com/mfussenegger/nvim-dap) | `cfa2d58f4537aca6ca83e2de1a0d9f1491121264` |
| nvim-dap-ui | [github.com/rcarriga/nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) | `cc9dd33aade7f20bae414d0cba163bc60d4d4b43` |
| nvim-lint | [github.com/mfussenegger/nvim-lint](https://github.com/mfussenegger/nvim-lint) | `52107ce2076a27a285af781248e2c59bad817cd0` |
| nvim-lsp-file-operations | [github.com/antosha417/nvim-lsp-file-operations](https://github.com/antosha417/nvim-lsp-file-operations) | `a7ac3f9c828c12ec022551a757217759c0d7f97c` |
| nvim-lspconfig | [github.com/neovim/nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | `4648fd8ba5c678d7e2db75ae44ffac269bb589d8` |
| nvim-nio | [github.com/nvim-neotest/nvim-nio](https://github.com/nvim-neotest/nvim-nio) | `edcc181a875301dd21840189aa2f2f9ad69fc172` |
| nvim-surround | [github.com/kylechui/nvim-surround](https://github.com/kylechui/nvim-surround) | `2e93e154de9ff326def6480a4358bfc149d5da2c` |
| nvim-tree.lua | [github.com/nvim-tree/nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) | `dbc9d96a3633c2de85f409416ebd4a3aacf4220a` |
| nvim-treesitter | [github.com/nvim-treesitter/nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | `cf12346a3414fa1b06af75c79faebe7f76df080a` |
| nvim-ts-autotag | [github.com/windwp/nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag) | `d7220b55e16ed3c04e88086256def5d282429493` |
| nvim-ts-context-commentstring | [github.com/JoosepAlviste/nvim-ts-context-commentstring](https://github.com/JoosepAlviste/nvim-ts-context-commentstring) | `6141a40173c6efa98242dc951ed4b6f892c97027` |
| nvim-web-devicons | [github.com/nvim-tree/nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | `0dc0cfb0c6858041174a53c7aa4adaf65e994b3c` |
| nvim-zoxide | [github.com/IstiCusi/nvim-zoxide](https://github.com/IstiCusi/nvim-zoxide) | `643e51c8c41ce0b39f2cae327d332ac844643e03` |
| oil.nvim | [github.com/stevearc/oil.nvim](https://github.com/stevearc/oil.nvim) | `d3733d933833a0e59b813ecec99341527adf0c28` |
| pathlib.nvim | [github.com/pysan3/pathlib.nvim](https://github.com/pysan3/pathlib.nvim) | `a0d3dbbe00ce6a546426b1aed3838a82fe6bfc42` |
| plenary.nvim | [github.com/nvim-lua/plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | `74b06c6c75e4eeb3108ec01852001636d85a932b` |
| render-markdown.nvim | [github.com/MeanderingProgrammer/render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | `a67f826164c38c836fc6060f32b275c4c43317a7` |
| substitute.nvim | [github.com/gbprod/substitute.nvim](https://github.com/gbprod/substitute.nvim) | `0d2077398552f069abccbd964a26dd7cd26882cd` |
| telescope-fzf-native.nvim | [github.com/nvim-telescope/telescope-fzf-native.nvim](https://github.com/nvim-telescope/telescope-fzf-native.nvim) | `b25b749b9db64d375d782094e2b9dce53ad53a40` |
| telescope.nvim | [github.com/nvim-telescope/telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | `1e1bab730218eaf97fce743be3f56e51075928ac` |
| todo-comments.nvim | [github.com/folke/todo-comments.nvim](https://github.com/folke/todo-comments.nvim) | `31e3c38ce9b29781e4422fc0322eb0a21f4e8668` |
| toggleterm.nvim | [github.com/akinsho/toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim) | `50ea089fc548917cc3cc16b46a8211833b9e3c7c` |
| tokyonight.nvim | [github.com/folke/tokyonight.nvim](https://github.com/folke/tokyonight.nvim) | `cdc07ac78467a233fd62c493de29a17e0cf2b2b6` |
| trouble.nvim | [github.com/folke/trouble.nvim](https://github.com/folke/trouble.nvim) | `bd67efe408d4816e25e8491cc5ad4088e708a69a` |
| venv-selector.nvim | [github.com/linux-cultist/venv-selector.nvim](https://github.com/linux-cultist/venv-selector.nvim) | `cc4bb3975de8835291f9bb45889e96c6b2795fc4` |
| vim-easy-align | [github.com/junegunn/vim-easy-align](https://github.com/junegunn/vim-easy-align) | `9815a55dbcd817784458df7a18acacc6f82b1241` |
| vim-highlightedyank | [github.com/machakann/vim-highlightedyank](https://github.com/machakann/vim-highlightedyank) | `285a61425e79742997bbde76a91be6189bc988fb` |
| vim-maximizer | [github.com/szw/vim-maximizer](https://github.com/szw/vim-maximizer) | `2e54952fe91e140a2e69f35f22131219fcd9c5f1` |
| vim-move | [github.com/matze/vim-move](https://github.com/matze/vim-move) | `267fd1cff61fc643dfb5f9b188c434906f5214aa` |
| vim-tmux-navigator | [github.com/christoomey/vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator) | `fb217852efb294a50a10507fc8d53709696b6e23` |
| vim-visual-multi | [github.com/mg979/vim-visual-multi](https://github.com/mg979/vim-visual-multi) | `a6975e7c1ee157615bbc80fc25e4392f71c344d4` |
| vimwiki | [github.com/vimwiki/vimwiki](https://github.com/vimwiki/vimwiki) | `a54a3002e229c4b43d69ced170ff77663a5b2c40` |
| which-key.nvim | [github.com/folke/which-key.nvim](https://github.com/folke/which-key.nvim) | `3aab2147e74890957785941f0c1ad87d0a44c15a` |
| zig-tools.nvim | [github.com/NTBBloodbath/zig-tools.nvim](https://github.com/NTBBloodbath/zig-tools.nvim) | `78a85278fe5d480da2f01df4db898757d7e953b5` |

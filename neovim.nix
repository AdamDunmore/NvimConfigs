{ pkgs, config, ... }:

let
    cfg = config.programs.configuredNeovim;
    lib = pkgs.lib;
    nvimTheme = import ./theme.nix {
        inherit pkgs;
        colours = cfg.colours;
    };
in
{
    imports = [ ./options.nix ];
    enable = true;
    appName = "nv";
    desktopEntry = false;
    extraBinPath = with pkgs; [
        # Language Servers
        rust-analyzer
        nixd
        typescript-language-server
        jdt-language-server # Broken?
        pyright
        lua-language-server
        vscode-langservers-extracted
        bash-language-server
        clang-tools
        zls
        luajitPackages.luarocks 
        openssl
        gopls
        ltex-ls-plus

        vue-language-server
        # (pkgs.vue-language-server.overrideAttrs (old: { FIX readd if problems with vuels
        #     postInstall = (old.postInstall or "") + ''
        #         ln -s \
        #           $out/lib/language-tools/node_modules/.pnpm/typescript@6.0.3/node_modules/typescript \
        #           $out/lib/language-tools/packages/typescript-plugin/node_modules/typescript
        #     '';
        # }))
        vtsls

        # Deps
        rustc
        cargo
        openssl
        go
    ];
    plugins = {
        dev.config = {
            pure = ./.;
            impure = cfg.localPath;
        };
        start = with pkgs.vimPlugins; [
            # Snacks
            snacks-nvim

            # UI #
            bufferline-nvim
            lualine-nvim
            mini-icons
            which-key-nvim

            # Code #
            nvim-treesitter.withAllGrammars
            blink-cmp
            luasnip
            nvim-lspconfig
            nvim-comment
            sidekick-nvim
            minuet-ai-nvim
            gitsigns-nvim


            # Notes
            render-markdown-nvim
            vim-gnupg
        ];
    };
    initLua = ''
        _G.paths = {
            vue_language_server =
                "${pkgs.vue-language-server}/lib/language-tools/packages/typescript-plugin";
                gtk_theme = "${nvimTheme}";
        }

        _G.options = {
            enableAi = ${lib.boolToString cfg.ai}
        }
        require("main")
    '';
}

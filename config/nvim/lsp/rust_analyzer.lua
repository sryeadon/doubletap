return {
    settings = {
        ["rust-analyzer"] = {
            cargo = {
                 buildScripts = {
                    enable = true,
                },
            },

            checkOnSave = true,

            check = {
                command = "clippy",
            },

            procMacro = {
                enable = true,
            },

            inlayHints = {
                typeHints = {
                    enable = true,
                },
                parameterHints = {
                    enable = true,
                },
                chainingHints = {
                    enable = true,
                },
            },

            completion = {
                autoimport = {
                    enable = true,
                },
            },
        },
    },
}

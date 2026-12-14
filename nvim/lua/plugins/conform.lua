return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      -- conform skips nomad_fmt when the nomad binary isn't on PATH
      hcl = { "nomad_fmt" },
    },
    formatters = {
      prettier = {
        cwd = require("conform.util").root_file({
          ".prettierrc",
          ".prettierrc.json",
          ".prettierrc.js",
          "prettier.config.js",
          "prettier.config.mjs",
          "package.json",
        }),
      },
    },
  },
}

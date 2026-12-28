# Pun for PHP: format on save, analyse on demand. Only in projects with a pun.toml.
{pun, ...}: {
  extraPackages = [pun];

  plugins = {
    conform-nvim = {
      enable = true;
      settings = {
        formatters_by_ft.php = ["pun"];
        formatters.pun = {
          command.__raw = ''require("conform.util").find_executable({ "vendor/bin/pun" }, "pun")'';
          args = ["check" "--fix" "--stdin-filename" "$FILENAME" "-"];
          stdin = true;
          cwd.__raw = ''require("conform.util").root_file({ "pun.toml" })'';
          require_cwd = true;
        };
        format_on_save.timeout_ms = 2000;
      };
    };

    lint = {
      enable = true;
      # Not on save: `pun analyse` loads the whole project, 20 s and 2 GB on a large app.
      autoCmd = null;
      customLinters.pun = ''
        {
          cmd = function()
            local root = vim.fs.root(0, "pun.toml")
            local bin = root and root .. "/vendor/bin/pun"
            return bin and vim.fn.executable(bin) == 1 and bin or "pun"
          end,
          args = { "analyse", "--format=json" },
          ignore_exitcode = true,
          parser = function(output, bufnr)
            local diagnostics = require("lint").linters.phpstan.parser(output, bufnr)
            for _, diagnostic in ipairs(diagnostics) do
              diagnostic.source = "pun"
            end
            return diagnostics
          end,
        }
      '';
    };
  };

  keymaps = [
    {
      key = "<leader>xp";
      mode = ["n"];
      action.__raw = ''
        function()
          local root = vim.fs.root(0, "pun.toml")
          if not root then
            return vim.notify("No pun.toml found", vim.log.levels.WARN)
          end
          vim.cmd.update()
          vim.notify("Analysing with Pun…")
          require("lint").try_lint("pun", { cwd = root })
        end
      '';
      options.desc = "Analyse file with Pun";
    }
  ];
}

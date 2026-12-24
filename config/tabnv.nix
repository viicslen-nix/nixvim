# Terminal tabs with full Vim motions over their output
{tabnv-nvim, ...}: let
  action = key: name: desc: {
    key = "<leader><leader>${key}";
    mode = ["n"];
    action.__raw = "require('tabnv').actions.${name}";
    options = {inherit desc;};
  };
in {
  extraPlugins = [tabnv-nvim];

  extraConfigLua = ''
    require('tabnv').setup({
      -- The defaults take <C-h/j/k/l> and <C-v> away from windows and terminal programs.
      default_keymaps_enabled = false,
      lualine_enabled = false,
      ssh = { password_detection = { enabled = false } },
    })
  '';

  keymaps = [
    {
      key = "<C-Space>";
      mode = ["t"];
      action = "<C-\\><C-n>";
      options.desc = "Leave terminal mode";
    }
    (action "t" "new_terminal_tab" "Terminal in new tab")
    (action "v" "new_vertical_split_terminal" "Terminal in vertical split")
    (action "h" "new_horizontal_split_terminal" "Terminal in horizontal split")
    (action "f" "new_floating_terminal" "Floating terminal")
    (action "n" "next_tab" "Next tab")
    (action "p" "previous_tab" "Previous tab")
    (action "r" "rename_tab" "Rename tab")
    (action "q" "close_tab" "Close tab")
    (action "s" "open_ssh_picker" "SSH picker")
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader><leader>";
      group = "Terminal tabs";
    }
  ];
}

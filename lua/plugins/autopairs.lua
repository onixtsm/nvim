-- blink.cmp adds brackets after accepting functions itself, so the old
-- nvim-cmp "confirm_done" integration is gone.
require("nvim-autopairs").setup({
  check_ts = true,
  ts_config = {
    lua = { "strings" },
    javascript = { "template_strings" },
    java = false,
  },
})

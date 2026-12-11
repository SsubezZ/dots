return {
  "saghen/blink.cmp",
  opts = {
    completion = {
      ghost_text = {
        enabled = false,
      },
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      providers = {
        snippets = {
          min_keyword_length = 1,
          score_offset = 4,
        },
        lsp = {
          min_keyword_length = 1,
          score_offset = 3,
        },
        buffer = {
          min_keyword_length = 2,
          score_offset = 1,
        },
      },
    },
  },
}

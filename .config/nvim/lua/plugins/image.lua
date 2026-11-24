return {
  "3rd/image.nvim",
  -- The ImageMagick command-line processor needs no luarock build.
  build = false,
  opts = {
    backend = "kitty",
    processor = "magick_cli",
    hijack_file_patterns = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp", "*.avif" },
  },
}

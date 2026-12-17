-- Enable Snacks profiling with: PROF=1 nvim ...
if vim.env.PROF then
  local snacks = vim.fn.stdpath("data") .. "/site/lazy/snacks.nvim"
  vim.opt.rtp:append(snacks)
  require("snacks.profiler").startup({
    startup = {
      event = "VimEnter", -- Stop profiler on this event
      -- event = "UIEnter",
      -- event = "VeryLazy",
    },
  })
end

require("user.config")

if vim.g.loaded_dispatch_kit == 1 then
    return
end

if vim.fn.has "nvim-0.13" == 0 then
    error "dispatch-kit.nvim requires Neovim 0.13 or newer"
end

vim.g.loaded_dispatch_kit = 1

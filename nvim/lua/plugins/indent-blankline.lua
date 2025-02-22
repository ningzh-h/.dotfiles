-- Show indentation and blankline
return {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    config = function()
        local is_ok, indent_blankline = pcall(require, "ibl")
        if not is_ok then
            return
        end
        indent_blankline.setup()
    end,
}

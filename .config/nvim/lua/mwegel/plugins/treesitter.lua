return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      local ts = require 'nvim-treesitter'

      -- Parser vorab installieren (läuft asynchron)
      ts.install { 'bash', 'c', 'diff', 'html', 'json', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc', 'helm' }

      local regex_langs = { ruby = true, yaml = true, helm = true }

      local function attach(buf, lang)
        if not vim.treesitter.language.add(lang) then
          return
        end
        vim.treesitter.start(buf, lang)

        -- entspricht additional_vim_regex_highlighting
        if regex_langs[lang] then
          vim.bo[buf].syntax = 'ON'
        end

        -- entspricht indent = { enable = true, disable = { 'ruby' } }
        if lang ~= 'ruby' then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.treesitter.language.register('json', 'jsonc')
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang then
            return
          end

          if vim.treesitter.language.add(lang) then
            attach(args.buf, lang)
          elseif vim.tbl_contains(ts.get_available(), lang) then
            -- entspricht auto_install = true
            ts.install(lang):await(function()
              if vim.api.nvim_buf_is_valid(args.buf) then
                attach(args.buf, lang)
              end
            end)
          end
        end,
      })
    end,
  },
}

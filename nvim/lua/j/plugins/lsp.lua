return {
  {
    'williamboman/mason.nvim',
    lazy = false,
    config = true,
  },

  -- Snippets
  {
    "L3MON4D3/LuaSnip",
    dependencies = {
      'saadparwaiz1/cmp_luasnip',
      'rafamadriz/friendly-snippets',
    },
  },

  -- Autocompletion
  {
    'hrsh7th/nvim-cmp',
    event = 'InsertEnter',
    dependencies = {
      {'L3MON4D3/LuaSnip'},
    },
    config = function()
      local cmp = require('cmp')
      local luasnip = require('luasnip')

      require("luasnip.loaders.from_vscode").lazy_load()

      -- jump between snippet placeholders, or fall back to the key's normal behavior
      local function snippet_jump(dir)
        return cmp.mapping(function(fallback)
          if luasnip.jumpable(dir) then
            luasnip.jump(dir)
          else
            fallback()
          end
        end, {'i', 's'})
      end

      cmp.setup({
        formatting = {
          fields = {'abbr', 'kind', 'menu'},
          -- label each suggestion with where it came from, e.g. "[LSP]"
          format = function(entry, item)
            local label = entry.source.name == 'nvim_lsp' and '[LSP]' or ('[' .. entry.source.name .. ']')
            item.menu = item.menu and (label .. ' ' .. item.menu) or label
            return item
          end,
        },
        sources = {
          {name = 'nvim_lsp'},
          {name = 'luasnip'},
        },
        mapping = cmp.mapping.preset.insert({
          ['<CR>'] = cmp.mapping.confirm({select = false}),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-u>'] = cmp.mapping.scroll_docs(-4),
          ['<C-d>'] = cmp.mapping.scroll_docs(4),
          ['<C-f>'] = snippet_jump(1),
          ['<C-b>'] = snippet_jump(-1),
        }),
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
      })
    end
  },

  -- LSP
  {
    'neovim/nvim-lspconfig',
    cmd = {'LspInfo', 'LspInstall', 'LspStart'},
    event = {'BufReadPre', 'BufNewFile'},
    dependencies = {
      {'hrsh7th/cmp-nvim-lsp'},
      {'williamboman/mason-lspconfig.nvim'},
    },
    config = function()
      -- LSP keymaps (K, [d, ]d and the gr* family are already Neovim defaults)
      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(event)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, {buffer = event.buf, desc = desc})
          end

          map('n', 'gd', vim.lsp.buf.definition, 'Go to definition')
          map('n', 'gD', vim.lsp.buf.declaration, 'Go to declaration')
          map('n', 'gi', vim.lsp.buf.implementation, 'Go to implementation')
          map('n', 'go', vim.lsp.buf.type_definition, 'Go to type definition')
          map('n', 'gr', vim.lsp.buf.references, 'Go to reference')
          map('n', 'gs', vim.lsp.buf.signature_help, 'Show function signature')
          map('n', '<F2>', vim.lsp.buf.rename, 'Rename symbol')
          map({'n', 'x'}, '<F3>', function() vim.lsp.buf.format({async = true}) end, 'Format')
          map({'n', 'x'}, '<F4>', vim.lsp.buf.code_action, 'Execute code action')
        end,
      })

      -- Advertise nvim-cmp's completion capabilities to every server
      vim.lsp.config('*', {
        capabilities = require('cmp_nvim_lsp').default_capabilities(),
      })

      -- Per-server settings (merged on top of nvim-lspconfig's defaults)
      vim.lsp.config('lua_ls', {
        settings = {
          Lua = {
            runtime = { version = 'LuaJIT' },
            diagnostics = { globals = {'vim'} },
            workspace = {
              checkThirdParty = false,
              library = { vim.env.VIMRUNTIME .. '/lua' },
            },
          },
        },
      })

      vim.lsp.config('rust_analyzer', {
        settings = {
          ["rust-analyzer"] = {
            assist = {
              importGranularity = "module",
              importPrefix = "by_self",
            },
          },
        },
      })

      -- Installs the servers below and calls vim.lsp.enable() on every
      -- server Mason has installed
      require('mason-lspconfig').setup({
        ensure_installed = { 'pyright', 'rust_analyzer', 'clangd', 'jdtls', 'gopls'},
      })

    end
  },
}

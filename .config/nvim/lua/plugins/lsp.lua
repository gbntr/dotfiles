return {
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    opts = { ui = { border = "rounded" } },
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = { "clangd", "pyright", "ts_ls", "omnisharp", "asm_lsp" },
      automatic_enable = {
        exclude = { "omnisharp" },
      },
    },
  },
  {
    "hrsh7th/nvim-cmp",
    event = { "InsertEnter", "BufReadPre", "BufNewFile" },
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        completion = {
          completeopt = "menu,menuone,noinsert",
        },
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "path" },
          { name = "buffer" },
        }),
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- Atalhos universais ativados quando um servidor conecta
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local bufnr = args.buf
          local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = bufnr, desc = desc })
          end
          map("gd", vim.lsp.buf.definition, "Ir para Definição")
          map("gr", vim.lsp.buf.references, "Listar Referências")
          map("K", vim.lsp.buf.hover, "Hover / Documentação")
          map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
          map("<leader>rn", vim.lsp.buf.rename, "Renomear")
          map("<leader>d", vim.diagnostic.open_float, "Ver Diagnóstico")
          map("[d", vim.diagnostic.goto_prev, "Diagnóstico Anterior")
          map("]d", vim.diagnostic.goto_next, "Próximo Diagnóstico")

          -- Garante que o nvim-cmp registre o cliente LSP assim que conectar
          pcall(function()
            require("cmp_nvim_lsp")._on_insert_enter()
          end)
        end,
      })

      -- API nativa do Neovim moderno (sem a engine legada)
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- Configuração específica para C# usando Roslyn Language Server (.NET 10)
      local roslyn_log_dir = vim.fs.joinpath(vim.fn.stdpath("log"), "roslyn")
      vim.fn.mkdir(roslyn_log_dir, "p")

      vim.lsp.config("roslyn_ls", {
        cmd = {
          "Microsoft.CodeAnalysis.LanguageServer",
          "--stdio",
          "--logLevel=Information",
          "--extensionLogDirectory=" .. roslyn_log_dir,
        },
        root_dir = function(bufnr, cb)
          local bufname = vim.api.nvim_buf_get_name(bufnr)
          if bufname == "" then
            return
          end
          if bufname:find("[/\\]MetadataAsSource[/\\]") then
            local prev_buf = vim.fn.bufnr("#")
            local client = vim.lsp.get_clients({
              name = "roslyn_ls",
              bufnr = prev_buf ~= 1 and prev_buf or nil,
            })[1]
            if client then
              cb(client.config.root_dir)
            end
            return
          end

          local root_dir = vim.fs.root(bufnr, function(fname, _)
            return fname:match("%.sln[x]?$") ~= nil
          end)
          if not root_dir then
            root_dir = vim.fs.root(bufnr, function(fname, _)
              return fname:match("%.csproj$") ~= nil
            end)
          end

          -- Fallback para o diretório do arquivo (permite autocomplete em arquivos .cs avulsos)
          cb(root_dir or vim.fs.dirname(bufname))
        end,
      })

      local servers = { "clangd", "pyright", "ts_ls", "roslyn_ls", "asm_lsp" }
      for _, server in ipairs(servers) do
        vim.lsp.enable(server)
      end
    end,
  },
}

return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "antoinemadec/FixCursorHold.nvim",
      "nvim-treesitter/nvim-treesitter",
      "Issafalcon/neotest-dotnet",
    },
    keys = {
      {
        "<leader>tn",
        function()
          require("neotest").run.run()
        end,
        desc = "Teste: Executar mais próximo",
      },
      {
        "<leader>tf",
        function()
          require("neotest").run.run(vim.fn.expand("%"))
        end,
        desc = "Teste: Executar arquivo atual",
      },
      {
        "<leader>ts",
        function()
          require("neotest").run.run({ suite = true })
        end,
        desc = "Teste: Executar toda a suite",
      },
      {
        "<leader>to",
        function()
          require("neotest").output.open({ enter = true })
        end,
        desc = "Teste: Exibir saída flutuante",
      },
      {
        "<leader>tu",
        function()
          require("neotest").summary.toggle()
        end,
        desc = "Teste: Alternar painel de resumo",
      },
      {
        "<leader>td",
        function()
          require("neotest").run.run({ strategy = "dap" })
        end,
        desc = "Teste: Depurar teste mais próximo (DAP)",
      },
      {
        "<leader>tS",
        function()
          require("neotest").run.stop()
        end,
        desc = "Teste: Parar execução de testes",
      },
    },
    config = function()
      local neotest = require("neotest")
      local neotest_dotnet = require("neotest-dotnet")

      neotest.setup({
        adapters = {
          neotest_dotnet({
            dap = {
              adapter_name = "coreclr",
            },
          }),
        },
      })
    end,
  },
}

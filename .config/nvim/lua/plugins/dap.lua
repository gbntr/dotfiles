return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
    },
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "DAP: Continuar / Iniciar" },
      { "<F10>", function() require("dap").step_over() end, desc = "DAP: Step Over" },
      { "<F11>", function() require("dap").step_into() end, desc = "DAP: Step Into" },
      { "<F12>", function() require("dap").step_out() end, desc = "DAP: Step Out" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "DAP: Alternar Breakpoint" },
      {
        "<leader>dB",
        function()
          require("dap").set_breakpoint(vim.fn.input("Condição do Breakpoint: "))
        end,
        desc = "DAP: Breakpoint Condicional",
      },
      { "<leader>du", function() require("dapui").toggle() end, desc = "DAP: Alternar Painel UI" },
      { "<leader>dr", function() require("dap").repl.open() end, desc = "DAP: Abrir REPL" },
      { "<leader>dc", function() require("dap").terminate() end, desc = "DAP: Encerrar Depuração" },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup()

      -- Abertura e fechamento automáticos dos painéis da UI
      dap.listeners.before.attach.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.launch.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        dapui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        dapui.close()
      end

      -- Localização do netcoredbg
      local netcoredbg_bin = vim.fn.stdpath("data") .. "/mason/bin/netcoredbg"
      if vim.fn.executable(netcoredbg_bin) == 0 then
        netcoredbg_bin = "netcoredbg"
      end

      -- Adaptador CoreCLR para C# / .NET
      dap.adapters.coreclr = {
        type = "executable",
        command = netcoredbg_bin,
        args = { "--interpreter=vscode" },
      }

      dap.configurations.cs = {
        {
          type = "coreclr",
          name = "launch - netcoredbg",
          request = "launch",
          program = function()
            -- Tenta obter dll automaticamente pelo easy-dotnet se estiver disponível
            local ok, easy_dotnet = pcall(require, "easy-dotnet")
            if ok and easy_dotnet.get_debug_dll then
              local dll = easy_dotnet.get_debug_dll()
              if dll and dll ~= "" then
                return dll
              end
            end
            return vim.fn.input("Caminho para dll compilada: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopAtEntry = false,
        },
      }
    end,
  },
}

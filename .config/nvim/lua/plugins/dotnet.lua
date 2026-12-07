return {
  {
    "GustavEikaas/easy-dotnet.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
    },
    ft = { "cs", "csproj", "sln", "slnx" },
    cmd = { "Dotnet" },
    opts = {
      lsp = {
        enabled = false, -- OmniSharp gerenciado via nvim-lspconfig
      },
      picker = "telescope",
    },
    keys = {
      { "<leader>cb", "<cmd>Dotnet build<cr>", desc = ".NET: Build da Solução/Projeto" },
      { "<leader>cr", "<cmd>Dotnet run<cr>", desc = ".NET: Executar Projeto (Run)" },
      { "<leader>cn", "<cmd>Dotnet new<cr>", desc = ".NET: Novo Arquivo/Template/Classe" },
      { "<leader>cp", "<cmd>Dotnet add package<cr>", desc = ".NET: Adicionar Pacote NuGet" },
      { "<leader>co", "<cmd>Dotnet outdated<cr>", desc = ".NET: Listar Pacotes Desatualizados" },
      { "<leader>cs", "<cmd>Dotnet restore<cr>", desc = ".NET: Restaurar Pacotes (Restore)" },
      { "<leader>cw", "<cmd>Dotnet watch<cr>", desc = ".NET: Watch (Hot Reload)" },
    },
  },
}

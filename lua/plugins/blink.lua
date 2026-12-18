-- 🧩 blink.cmp = motor de completado ESTÁNDAR de LazyVim (≥ v14, reemplazó a
-- nvim-cmp; cargado vía lazyvim.plugins.extras.coding.blink en config/lazy.lua).
--   · Gestiona el menú (LSP, snippets, paths, Avante) y su ghost text.
--   · NO genera sugerencias IA: esas vienen de neocursor / copilot / cursortab.
--   · Mapea <Tab> en INSERT **buffer-local** → pisa cualquier <Tab> global de los
--     plugins IA. Por eso el aceptar-con-Tab de TODOS los proveedores vive aquí
--     (keymap["<Tab>"] más abajo). El resto de teclas (<C-CR>, <M-CR>, <S-Tab>,
--     <Esc>) las mapea cada plugin en su propio archivo.
-- ⚠️ snippets.lua aún tiene mappings de nvim-cmp (cmp.mapping.*): restos del
-- motor anterior, inertes mientras nvim-cmp no cargue.
return {
  "saghen/blink.cmp",
  version = "1.*", -- Usa binarios precompilados
  lazy = true,
  dependencies = { "saghen/blink.compat" },
  opts = {
    enabled = function()
      -- Chat buffers (CopilotChat, Avante, CodeCompanion): sin completado ni
      -- snippets — "gh" ahí NO debe expandir el snippet de licencia Copyright.
      local ft = vim.bo.filetype
      if
        ft ~= "" and vim.tbl_contains({ "copilot-chat", "Avante", "AvanteInput", "AvanteAsk", "codecompanion" }, ft)
      then
        return false
      end
      return vim.b.blink_cmp_enabled ~= false
    end,
    -- <Tab>: 1) aceptar/saltar ghost text del proveedor activo
    --   (neocursor · copilot inline · cursortab · neocodeium),
    -- 2) saltar snippet, 3) Tab normal.
    -- Va aquí porque blink mapea <Tab> buffer-local y pisa cualquier mapeo global.
    keymap = {
      ["<Tab>"] = {
        function()
          local ok_nc, nc = pcall(require, "neocursor")
          if ok_nc and nc.has_suggestion() and nc.accept() then
            return true
          end
          local ok_cp, cp = pcall(require, "copilot.suggestion")
          if ok_cp and cp.is_visible() then
            cp.accept()
            return true
          end
          local ok_ct, ct = pcall(require, "cursortab")
          if ok_ct and package.loaded["cursortab.server"] and ct.accept() then
            return true
          end
          local ok, cod = pcall(require, "neocodeium")
          if ok and cod.visible() then
            cod.accept()
            return true
          end
        end,
        "snippet_forward",
        "fallback",
      },
    },
    sources = {
      default = { "avante_commands", "avante_mentions", "avante_files" },
      compat = {
        "avante_commands",
        "avante_mentions",
        "avante_files",
      },
      -- LSP score_offset is typically 60
      providers = {
        avante_commands = {
          name = "avante_commands",
          module = "blink.compat.source",
          score_offset = 90,
          opts = {},
        },
        avante_files = {
          name = "avante_files",
          module = "blink.compat.source",
          score_offset = 100,
          opts = {},
        },
        avante_mentions = {
          name = "avante_mentions",
          module = "blink.compat.source",
          score_offset = 1000,
          opts = {},
        },
      },
    },
  },
}

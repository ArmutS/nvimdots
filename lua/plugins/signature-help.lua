local menu_side

local function set_menu_side(side)
  if menu_side == side then return end
  menu_side = side
  -- Re-route an existing hint even if the menu changes without a keystroke.
  local manager = package.loaded["noice.message.manager"]
  if manager then
    manager.with(manager.add, { event = "lsp", kind = "signature" }, { history = true })
  end
end

local function menu_below()
  return menu_side == "below" and vim.fn.screenrow() >= 8
end

local function setup_signature_help()
  local group = vim.api.nvim_create_augroup("ParameterHints", { clear = true })
  local revision = 0
  local visible

  local function hide()
    if visible then
      require("noice.lsp.docs").hide(visible)
      visible = nil
    end
  end

  vim.api.nvim_create_autocmd({ "InsertLeave", "BufLeave" }, {
    group = group,
    callback = function()
      revision = revision + 1
      hide()
    end,
  })

  vim.api.nvim_create_autocmd({ "InsertEnter", "CursorMovedI", "TextChangedI", "TextChangedP" }, {
    group = group,
    callback = function(event)
      revision = revision + 1
      local current, buf = revision, event.buf
      local function active()
        return vim.api.nvim_get_current_buf() == buf and vim.fn.mode() == "i"
      end

      vim.defer_fn(function()
        if current ~= revision or not active() then return end
        local method = "textDocument/signatureHelp"
        local client = vim.lsp.get_clients({ bufnr = buf, method = method })[1]
        -- Notebook cells already request hints through the kernel adapter.
        if not client or client.name == "jupynvim_kernel" then return end

        -- Bound the search while typing. The server decides whether this is a call.
        if vim.fn.searchpair("(", "", ")", "bnW", "", math.max(1, vim.fn.line(".") - 100), 5) == 0 then
          return hide()
        end

        local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
        client:request(method, params, function(err, result, ctx)
          if current ~= revision or not active() then return end
          if err or not result or not result.signatures or not result.signatures[1] then return hide() end
          visible = require("noice.lsp.docs").get("signature")
          require("noice.lsp.signature").on_signature(nil, result, ctx, { trigger = true, stay = active })
        end, buf)
      end, 100)
    end,
  })
end

return {
  {
    "hrsh7th/nvim-cmp",
    opts = function()
      local events = require("cmp").event
      events:on("menu_opened", function(event)
        set_menu_side(event.window.bottom_up and "above" or "below")
      end)
      events:on("menu_closed", function()
        set_menu_side(nil)
      end)
    end,
  },
  {
    "folke/noice.nvim",
    opts = function(_, opts)
      setup_signature_help()
      return vim.tbl_deep_extend("force", opts, {
        routes = {
          {
            filter = { event = "lsp", kind = "signature", cond = menu_below },
            view = "parameter_hints_above",
            opts = { replace = true, render = "plain", format = { "{message}" } },
          },
          {
            filter = { event = "lsp", kind = "signature", cond = function() return menu_side ~= nil end },
            opts = { skip = true },
          },
        },
        views = {
          parameter_hints_above = {
            view = "parameter_hints",
            anchor = "SW",
            position = { row = 0, col = 0 },
            size = { max_height = 4 },
          },
          parameter_hints = {
            view = "hover",
            -- NUI centers the padded border around the content. Reserve its top row.
            position = { row = 2, col = 0 },
            size = { max_width = math.min(80, vim.o.columns - 4), max_height = 10 },
            border = { style = "rounded", padding = { 0, 1 } },
          },
        },
        lsp = {
          signature = {
            enabled = true,
            view = "parameter_hints",
            auto_open = { enabled = false },
          },
        },
      })
    end,
  },
}

-- How strongly YARD highlights keep their base color (0: background, 1: base color).
local YARD_BLEND_RATIO = 0.68

-- Highlight groups for YARD elements and the groups their colors derive from.
local YARD_GROUPS = {
  YardTag = '@keyword',
  YardType = '@type',
  YardParam = '@variable.parameter',
}

-- Background colors assumed for blending when a colorscheme has a transparent background.
local TRANSPARENT_BG_FALLBACKS = {
  everforest = { dark = 0x2d353b, light = 0xfdf6e3 },
}

local function get_color(group, attr)
  return vim.api.nvim_get_hl(0, { name = group, link = false })[attr]
end

local function blend(fg, bg, ratio)
  local result = 0
  for _, shift in ipairs({ 16, 8, 0 }) do
    local f = bit.band(bit.rshift(fg, shift), 0xff)
    local b = bit.band(bit.rshift(bg, shift), 0xff)
    local c = math.floor(f * ratio + b * (1 - ratio) + 0.5)
    result = bit.bor(result, bit.lshift(c, shift))
  end
  return result
end

local function define_yard_highlights()
  local bg = get_color('Normal', 'bg')
  if bg == nil then
    local fallback = TRANSPARENT_BG_FALLBACKS[vim.g.colors_name] or { dark = 0x000000, light = 0xffffff }
    bg = fallback[vim.o.background]
  end
  for name, base in pairs(YARD_GROUPS) do
    local fg = get_color(base, 'fg') or get_color('Comment', 'fg')
    if fg == nil then
      vim.api.nvim_set_hl(0, name, { link = base })
    else
      vim.api.nvim_set_hl(0, name, { fg = blend(fg, bg, YARD_BLEND_RATIO) })
    end
  end
end

-- Highlight YARD tags in Ruby comments.
-- Empty captures `()` mark the region to highlight within each match.
local function yard(pattern)
  return function(buf_id)
    if vim.bo[buf_id].filetype ~= 'ruby' then
      return nil
    end
    return pattern
  end
end

local function configure()
  return {
    repo = 'nvim-mini/mini.hipatterns',
    after_load = function()
      define_yard_highlights()
      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('my_yard_highlights', { clear = true }),
        callback = define_yard_highlights,
      })

      require('mini.hipatterns').setup({
        highlighters = {
          -- @param, @return, @!macro, ...
          yard_tag = {
            pattern = yard('^%s*#%s*()@!?[%w_]+()'),
            group = 'YardTag',
          },
          -- @return [String, nil]
          yard_type = {
            pattern = yard('^%s*#%s*@!?[%w_]+[^%[]*()%[[^%]]*%]()'),
            group = 'YardType',
          },
          -- @param name [Type]
          yard_param = {
            pattern = yard('^%s*#%s*@[%w_]*param%s+()[%*&]*[%w_]+()'),
            group = 'YardParam',
          },
          -- @param [Type] name
          yard_param_after_type = {
            pattern = yard('^%s*#%s*@[%w_]*param%s+%[[^%]]*%]%s+()[%*&]*[%w_]+()'),
            group = 'YardParam',
          },
          -- @option opts [Type] :key
          yard_option = {
            pattern = yard('^%s*#%s*@option%s+()[%w_]+()'),
            group = 'YardParam',
          },
        },
      })
    end,
  }
end

return { configure = configure }

---@module 'nvim-treesitter'

-- jsonc is covered by the json parser
local parsers = {
  'bash',
  'c',
  'diff',
  'go',
  'gomod',
  'gosum',
  'gowork',
  'html',
  'javascript',
  'jsdoc',
  'json',
  'lua',
  'luadoc',
  'luap',
  'markdown',
  'markdown_inline',
  'printf',
  'python',
  'query',
  'regex',
  'toml',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'xml',
  'yaml',
}

local indent_disabled = {
  javascript = true,
  typescript = true,
  javascriptreact = true,
  typescriptreact = true,
}

local moves = {
  goto_next_start = { [']f'] = '@function.outer', [']c'] = '@class.outer', [']a'] = '@parameter.inner' },
  goto_next_end = { [']F'] = '@function.outer', [']C'] = '@class.outer', [']A'] = '@parameter.inner' },
  goto_previous_start = { ['[f'] = '@function.outer', ['[c'] = '@class.outer', ['[a'] = '@parameter.inner' },
  goto_previous_end = { ['[F'] = '@function.outer', ['[C'] = '@class.outer', ['[A'] = '@parameter.inner' },
}

local function set_move_keymaps(buf)
  for method, keymaps in pairs(moves) do
    for key, query in pairs(keymaps) do
      vim.keymap.set({ 'n', 'x', 'o' }, key, function()
        -- Keep the builtin ]c / [c hunk navigation in diff mode
        if vim.wo.diff and (key == ']c' or key == '[c') then
          vim.cmd.normal({ vim.v.count1 .. key, bang = true })
          return
        end
        require('nvim-treesitter-textobjects.move')[method](query, 'textobjects')
      end, { buffer = buf, desc = method:gsub('_', ' ') .. ' ' .. query })
    end
  end
end

local function attach(buf, filetype)
  local lang = vim.treesitter.language.get_lang(filetype)
  -- Fails when there is no parser for this filetype
  if not lang or not pcall(vim.treesitter.start, buf, lang) then
    return
  end

  if not indent_disabled[filetype] and vim.treesitter.query.get(lang, 'indents') then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end

  if vim.treesitter.query.get(lang, 'textobjects') then
    set_move_keymaps(buf)
  end
end

return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false, -- the main branch does not support lazy-loading
  build = ':TSUpdate',
  dependencies = {
    { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main' },
  },
  keys = {
    -- Builtin node selection (:h treesitter-incremental-selection)
    { '<c-space>', 'van', remap = true, desc = 'Increment Selection' },
    { '<c-space>', 'an', mode = 'x', remap = true, desc = 'Increment Selection' },
    { '<bs>', 'in', mode = 'x', remap = true, desc = 'Decrement Selection' },
  },
  config = function()
    -- Asynchronous, and a no-op for parsers that are already installed
    require('nvim-treesitter').install(parsers)

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter_attach', { clear = true }),
      callback = function(ev)
        attach(ev.buf, ev.match)
      end,
    })
  end,
}

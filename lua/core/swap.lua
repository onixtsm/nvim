-- Swap helpers.
--   M.word(1 | -1)  swap the word under the cursor with the next / previous word on the line
--   M.expression()  swap the left and right operand around the operator (= + - * / < > == && ...)
--
-- M.expression() uses treesitter when the buffer has a parser (it finds the innermost
-- binary/assignment node around the cursor, so nested expressions and brackets are handled).
-- Otherwise it falls back to a plain-text swap of the two terms around the nearest operator.
local M = {}

local function warn(msg)
  vim.notify(msg, vim.log.levels.WARN)
end

-- ---------------------------------------------------------------- words
local word_re = vim.regex([[\k\+]])

local function word_spans(line)
  local spans, pos = {}, 0
  while pos < #line do
    local s, e = word_re:match_str(line:sub(pos + 1))
    if not s then
      break
    end
    spans[#spans + 1] = { pos + s, pos + e } -- 0-based start, exclusive end
    pos = pos + e
  end
  return spans
end

function M.word(dir)
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  row = row - 1
  local line = vim.api.nvim_get_current_line()
  local spans = word_spans(line)

  local idx
  for i, sp in ipairs(spans) do
    if col >= sp[1] and col < sp[2] then
      idx = i
      break
    end
  end
  if not idx then -- between words: use the next word, else the last one before the cursor
    for i, sp in ipairs(spans) do
      if sp[1] > col then
        idx = i
        break
      end
    end
    idx = idx or #spans
  end
  if idx == 0 or not spans[idx + dir] then
    return warn("No word to swap with")
  end

  local a, b = spans[math.min(idx, idx + dir)], spans[math.max(idx, idx + dir)]
  local atext, btext = line:sub(a[1] + 1, a[2]), line:sub(b[1] + 1, b[2])
  local between = line:sub(a[2] + 1, b[1])
  vim.api.nvim_buf_set_text(0, row, a[1], row, b[2], { btext .. between .. atext })
  vim.api.nvim_win_set_cursor(0, { row + 1, dir > 0 and (a[1] + #btext + #between) or a[1] })
end

-- ----------------------------------------------------------- expression (treesitter)
local function operands(node)
  local l, r = node:field("left")[1], node:field("right")[1]
  if l and r then
    return l, r
  end
  -- Lua: assignment_statement has no fields, just <variable_list> = <expression_list>
  if node:type() == "assignment_statement" and node:named_child_count() >= 2 then
    local first = node:named_child(0)
    local last = node:named_child(node:named_child_count() - 1)
    if first:id() ~= last:id() then
      return first, last
    end
  end
end

local function ts_swap()
  -- get_node() does not parse by itself: make sure the tree is current first.
  local has_parser, parser = pcall(vim.treesitter.get_parser, 0)
  if not has_parser or not parser then
    return false
  end
  parser:parse(true)
  local ok, node = pcall(vim.treesitter.get_node)
  if not ok or not node then
    return false
  end
  while node do
    local l, r = operands(node)
    if l then
      local lsr, lsc, ler, lec = l:range()
      local rsr, rsc, rer, rec = r:range()
      local ltext = vim.api.nvim_buf_get_text(0, lsr, lsc, ler, lec, {})
      local rtext = vim.api.nvim_buf_get_text(0, rsr, rsc, rer, rec, {})
      vim.api.nvim_buf_set_text(0, rsr, rsc, rer, rec, ltext) -- right first: left offsets stay valid
      vim.api.nvim_buf_set_text(0, lsr, lsc, ler, lec, rtext)
      vim.api.nvim_win_set_cursor(0, { lsr + 1, lsc })
      return true
    end
    node = node:parent()
  end
  return false
end

-- ------------------------------------------------------------ expression (text fallback)
local OPS = {
  "<<=", ">>=", "===", "!==", "==", "!=", "<=", ">=", "&&", "||", "+=", "-=", "*=", "/=", "%=", ":=",
  "=", "+", "-", "*", "/", "%", "<", ">", "&", "|", "^",
}
local SKIP = { ["->"] = true, ["=>"] = true, ["++"] = true, ["--"] = true, ["::"] = true }
local PLAIN = { ["=="] = 1, ["!="] = 1, ["<="] = 1, [">="] = 1, ["==="] = 1, ["!=="] = 1 }
local CLOSERS = { [")"] = "(", ["]"] = "[", ["}"] = "{" }
local OPENERS = { ["("] = ")", ["["] = "]", ["{"] = "}" }

local function find_ops(line)
  local ops, i, quote = {}, 1, nil
  while i <= #line do
    local c = line:sub(i, i)
    if quote then
      if c == "\\" then
        i = i + 1
      elseif c == quote then
        quote = nil
      end
      i = i + 1
    elseif c == '"' or c == "'" or c == "`" then
      quote = c
      i = i + 1
    elseif SKIP[line:sub(i, i + 1)] then
      i = i + 2
    else
      local hit
      for _, op in ipairs(OPS) do
        if line:sub(i, i + #op - 1) == op then
          hit = op
          break
        end
      end
      if hit then
        -- unary +/-/*/& (nothing operand-like before them) are not binary operators
        local prev = line:sub(1, i - 1):match("(%S)%s*$")
        if hit == "=" or (prev and prev:match("[%w_%)%]}\"'`]")) then
          ops[#ops + 1] = { s = i, e = i + #hit - 1, text = hit }
        end
        i = i + #hit
      else
        i = i + 1
      end
    end
  end
  return ops
end

local function term_left(line, i) -- i = last char index of the term; returns its start index
  while i > 0 and line:sub(i, i):match("%s") do
    i = i - 1
  end
  local last = i
  while i > 0 do
    local c = line:sub(i, i)
    if CLOSERS[c] then
      local depth = 0
      repeat
        local ch = line:sub(i, i)
        if CLOSERS[ch] then
          depth = depth + 1
        elseif OPENERS[ch] then
          depth = depth - 1
        end
        i = i - 1
      until depth == 0 or i == 0
    elseif c == '"' or c == "'" or c == "`" then
      local j = line:sub(1, i - 1):find(c .. "[^" .. c .. "]*$")
      i = (j or i) - 1
    elseif c:match("[%w_%.:%$@#]") then
      i = i - 1
    elseif c == ">" and line:sub(i - 1, i - 1) == "-" then
      i = i - 2
    else
      break
    end
  end
  if i + 1 > last then
    return nil
  end
  return i + 1, last
end

local function term_right(line, i) -- i = first char index; returns start, end
  while i <= #line and line:sub(i, i):match("%s") do
    i = i + 1
  end
  local first = i
  while i <= #line and line:sub(i, i):match("[%-!~%*&%+]") do -- unary prefixes
    i = i + 1
  end
  while i <= #line do
    local c = line:sub(i, i)
    if OPENERS[c] then
      local depth = 0
      repeat
        local ch = line:sub(i, i)
        if OPENERS[ch] then
          depth = depth + 1
        elseif CLOSERS[ch] then
          depth = depth - 1
        end
        i = i + 1
      until depth == 0 or i > #line
    elseif c == '"' or c == "'" or c == "`" then
      local j = line:find(c, i + 1, true)
      i = (j or #line) + 1
    elseif c:match("[%w_%.:%$@#]") then
      i = i + 1
    elseif c == "-" and line:sub(i + 1, i + 1) == ">" then
      i = i + 2
    else
      break
    end
  end
  if i - 1 < first then
    return nil
  end
  return first, i - 1
end

local function rest_of_statement(line, i) -- for assignments: up to ; or , at depth 0
  while i <= #line and line:sub(i, i):match("%s") do
    i = i + 1
  end
  local first, depth, j = i, 0, i
  while j <= #line do
    local c = line:sub(j, j)
    if OPENERS[c] then
      depth = depth + 1
    elseif CLOSERS[c] then
      depth = depth - 1
    elseif depth <= 0 and (c == ";" or c == ",") then
      break
    end
    j = j + 1
  end
  local last = j - 1
  while last >= first and line:sub(last, last):match("%s") do
    last = last - 1
  end
  if last < first then
    return nil
  end
  return first, last
end

local function text_swap()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local ops = find_ops(line)
  if #ops == 0 then
    return false
  end

  local c1, op = col + 1, nil
  for _, o in ipairs(ops) do
    if c1 >= o.s and c1 <= o.e then
      op = o
      break
    end
  end
  if not op then
    for _, o in ipairs(ops) do
      if o.s > c1 then
        op = o
        break
      end
    end
  end
  op = op or ops[#ops]

  local assign = op.text:sub(-1) == "=" and not PLAIN[op.text]
  local ls, le = term_left(line, op.s - 1)
  local rs, re
  if assign then
    rs, re = rest_of_statement(line, op.e + 1)
  else
    rs, re = term_right(line, op.e + 1)
  end
  if not (ls and rs) then
    return false
  end

  local new = line:sub(rs, re) .. line:sub(le + 1, rs - 1) .. line:sub(ls, le)
  vim.api.nvim_buf_set_text(0, row - 1, ls - 1, row - 1, re, { new })
  vim.api.nvim_win_set_cursor(0, { row, ls - 1 })
  return true
end

function M.expression()
  if ts_swap() then
    M.last_method = "treesitter"
  elseif text_swap() then
    M.last_method = "text"
  else
    M.last_method = nil
    warn("No expression to swap here")
  end
end

return M

-- Column widths from content, for the PDF.
--
-- Pandoc gives every column the same share, or leaves the choice to the
-- stylesheet, so short columns ("Лицо", "Глагол") took space from long ones.
-- Here each table gets explicit widths, in whole percents that add up to 100:
--   * a table of persons: the first column fits its text, the others are equal;
--   * a table repeated side by side (A | B | A | B): both halves are equal;
--   * other tables: short columns fit their text, long ones share the rest.

local FONT = 8.3                   -- table font size in reference.css, pt
local PAGE = 493                   -- text width of the page, pt
local PADDING = 10                 -- horizontal cell padding with a margin, pt
local SHORT = 0.16                 -- a column up to this share is never squeezed
local WIDE = {}
for _, c in utf8.codes('mwMWжшщюыфмЖШЩЮМФ') do WIDE[c] = true end

-- Rough width of a string in Arial, pt.
local function measure(text, bold)
  local width = 0
  for _, c in utf8.codes(text) do
    if c < 128 and utf8.char(c):match("[ iljtfrI.,:;'!|()/%-]") then width = width + 0.31
    elseif WIDE[c] then width = width + 0.80
    else width = width + 0.56 end
  end
  return width * FONT * (bold and 1.12 or 1)
end

-- Text of a cell, one string for each line that <br> makes.
local function cell_lines(cell)
  local lines, current = {}, ''
  local function add(text) current = current .. text end
  local function finish() lines[#lines + 1] = current; current = '' end
  for _, block in ipairs(cell.contents) do
    pandoc.walk_block(pandoc.Div{block}, {
      traverse = 'topdown',
      Str = function(e) add(e.text) end,
      Code = function(e) add(e.text) end,
      Space = function() add(' ') end,
      SoftBreak = function() add(' ') end,
      LineBreak = finish,
      RawInline = function(e) if e.text:match('^<br') then finish() end end,
    })
    finish()
  end
  return lines
end

-- Length of the repeated group of headers: 2 for "A | B | A | B".
local function repeated_group(head)
  local n = #head
  for size = 2, n // 2 do
    if n % size == 0 then
      local same = true
      for i = size + 1, n do same = same and head[i] == head[i - size] end
      if same then return size end
    end
  end
end

local function sum(values)
  local total = 0
  for _, v in ipairs(values) do total = total + v end
  return total
end

function Table(tbl)
  local n = #tbl.colspecs
  if n < 2 then return nil end

  -- line: longest line, word: longest word, area: all text of the column.
  local head, line, word, area = {}, {}, {}, {}
  for i = 1, n do head[i], line[i], word[i], area[i] = '', 0, 0, 0 end

  local function read(rows, is_head)
    for _, row in ipairs(rows) do
      if #row.cells ~= n then return false end
      for i, cell in ipairs(row.cells) do
        if is_head then head[i] = pandoc.utils.stringify(cell.contents) end
        local bold = is_head or i == 1
        for _, text in ipairs(cell_lines(cell)) do
          local width = measure(text, bold)
          if not is_head then line[i] = math.max(line[i], width) end
          area[i] = area[i] + width
          -- '[^ ]', not '%S': %S may split a UTF-8 character.
          for w in text:gmatch('[^ ]+') do word[i] = math.max(word[i], measure(w, bold)) end
        end
      end
    end
    return true
  end
  if not read(tbl.head.rows, true) then return nil end
  for _, body in ipairs(tbl.bodies) do
    if not read(body.body, false) then return nil end
  end

  local persons = head[1] == 'Лицо'
  local group = repeated_group(head)
  if group then
    for i = 1, group do
      for _, values in ipairs({line, word, area}) do
        local top = 0
        for j = i, n, group do top = math.max(top, values[j]) end
        for j = i, n, group do values[j] = top end
      end
    end
  end

  local need, width = {}, {}
  for i = 1, n do need[i] = math.max(line[i], word[i]) + PADDING end

  if persons then
    width[1] = need[1]
    for i = 2, n do width[i] = (PAGE - need[1]) / (n - 1) end
  elseif sum(need) <= PAGE then
    local slack = (PAGE - sum(need)) / n
    for i = 1, n do width[i] = need[i] + slack end
  else
    local rest, weight, long = PAGE, 0, {}
    for i = 1, n do
      if need[i] <= PAGE * SHORT then
        width[i] = need[i]
        rest = rest - need[i]
      else
        long[#long + 1] = i
        weight = weight + math.sqrt(area[i])
      end
    end
    local longest = {long[1]}
    for _, i in ipairs(long) do
      local share = rest * math.sqrt(area[i]) / weight
      width[i] = math.max(math.min(share, need[i]), word[i] + PADDING)
      if area[i] > area[longest[1]] then longest = {i}
      elseif area[i] == area[longest[1]] and i ~= longest[1] then longest[#longest + 1] = i end
    end
    local left = (PAGE - sum(width)) / #longest
    for _, i in ipairs(longest) do width[i] = width[i] + left end
  end

  -- Whole percents: the HTML writer drops fractions, and the table would end
  -- short of the margin. The difference goes where it keeps columns equal.
  local total, percent = sum(width), {}
  for i = 1, n do
    -- Persons: round the equal columns down, so that the first one never shrinks.
    percent[i] = math.floor(width[i] / total * 100 + (persons and i > 1 and 0 or 0.5))
  end
  local spare = 100 - sum(percent)
  if group then
    local copies = n // group
    local step = spare // copies
    for i = group, n, group do percent[i] = percent[i] + step end
    percent[n] = percent[n] + spare - step * copies
  elseif persons then
    percent[1] = percent[1] + spare
  else
    local widest = 1
    for i = 2, n do if percent[i] > percent[widest] then widest = i end end
    percent[widest] = percent[widest] + spare
  end

  for i = 1, n do
    -- The small addition keeps 0.29 from being written as 28%.
    tbl.colspecs[i] = {tbl.colspecs[i][1], percent[i] / 100 + 0.0001}
  end
  return tbl
end

-- Puts SVG diagrams (![...](assets/x.svg)) into the page as inline SVG,
-- so the PDF, EPUB and site builds need no image paths.
local root = PANDOC_SCRIPT_FILE:match('^(.*)/[^/]*$') or '.'

function Image(el)
  if not el.src:match('^assets/[%w_-]+%.svg$') then return nil end
  local f = assert(io.open(root .. '/' .. el.src, 'r'))
  local svg = f:read('a')
  f:close()
  svg = svg:gsub('<%?xml.-%?>', ''):gsub('<!DOCTYPE.->', ''):gsub('<!%-%-.-%-%->', '')
  -- Drop the fixed size so CSS can scale the diagram to the page width.
  svg = svg:gsub('<svg(.-)%swidth="[^"]*"', '<svg%1', 1):gsub('<svg(.-)%sheight="[^"]*"', '<svg%1', 1)
  svg = svg:gsub('<svg', '<svg class="diagram" role="img" aria-label="' .. pandoc.utils.stringify(el.caption):gsub('"', '&quot;') .. '"', 1)
  -- Graphviz ids (node1, edge1, ...) repeat across diagrams; nothing refers to them.
  svg = svg:gsub('%sid="[^"]*"', '')
  svg = svg:gsub('^%s+', ''):gsub('%s+$', ''):gsub('\n%s*\n', '\n')
  return pandoc.RawInline('html', svg)
end

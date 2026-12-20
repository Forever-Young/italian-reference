-- Site only: in a "Потренироваться" block the label itself becomes the link,
-- and the address printed for the books ("— drills.f-y.name/…") is dropped.
function Div(el)
  if not el.classes:includes("drill") then return nil end
  return el:walk({
    Para = function(p)
      local inl = p.content
      local li
      for i = #inl, 1, -1 do
        if inl[i].t == "Link" then li = i; break end
      end
      if not li then return nil end
      local target = inl[li].target
      -- drop " — <link>" before an optional final period
      local start = li
      while start > 1 and (inl[start - 1].t == "Space" or (inl[start - 1].t == "Str" and inl[start - 1].text == "—")) do
        start = start - 1
      end
      local out = pandoc.List()
      for i = 1, start - 1 do out:insert(inl[i]) end
      for i = li + 1, #inl do out:insert(inl[i]) end
      -- turn the bold label into the link
      if out[1] and out[1].t == "Strong" then
        local label = pandoc.utils.stringify(out[1]):gsub(":$", "")
        out[1] = pandoc.Strong({ pandoc.Link(label, target) })
        out:insert(2, pandoc.Str(":"))
      end
      return pandoc.Para(out)
    end,
  })
end

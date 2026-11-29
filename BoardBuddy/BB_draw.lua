-- @noindex
-- ReNo Mellow - Board Buddy : drawing helpers shared by the window and the Display (RM look).
BBD = {}
local pi = math.pi

BBD.C = {
  bg         = 0x1B1D21FF,
  panel      = 0x232529FF,
  cell       = 0x2B2E34FF,
  cell_empty = 0x202226FF,
  border     = 0x3A3D44FF,
  border_dim = 0x2C2F35FF,
  text       = 0xE6E6E6FF,
  dim        = 0x9A9EA6FF,
  dimmer     = 0x5E626AFF,
  knob_body  = 0x3B3F46FF,
  knob_edge  = 0x101215FF,
  arc_bg     = 0x15171AFF,
  metal      = 0x6A6E76FF,
  metal_dark = 0x44474EFF,
  led_off    = 0x2A2C30FF,
  missing    = 0xC8574FFF,
}
BBD.ACCENTS = { green = 0x3FCF9AFF, orange = 0xF0912EFF }

function BBD.accent() return BBD.ACCENTS[BB.get("color", "green")] or BBD.ACCENTS.green end

function BBD.lighten(c, a)
  local rr = math.min(255, ((c >> 24) & 255) + a)
  local g = math.min(255, ((c >> 16) & 255) + a)
  local b = math.min(255, ((c >> 8) & 255) + a)
  return (rr << 24) | (g << 16) | (b << 8) | (c & 255)
end

function BBD.alpha(c, a) return (c & 0xFFFFFF00) | math.floor(BB.clamp(a, 0, 1) * 255) end

-- text cut to a width (current font)
function BBD.fit(ImGui, ctx, text, w)
  text = text or ""
  if ImGui.CalcTextSize(ctx, text) <= w then return text end
  local t = text
  while #t > 1 and ImGui.CalcTextSize(ctx, t .. "..") > w do t = t:sub(1, -2) end
  return t .. ".."
end

function BBD.text_c(ImGui, ctx, dl, cx, y, col, text, w)
  text = BBD.fit(ImGui, ctx, text, w)
  local tw = ImGui.CalcTextSize(ctx, text)
  ImGui.DrawList_AddText(dl, cx - tw / 2, y, col, text)
end

---------------------------------------------------------------- knob
function BBD.knob(ImGui, dl, cx, cy, R, v, acc, s, enabled)
  local C = BBD.C
  local a0, a1 = 0.75 * pi, 2.25 * pi
  local ar = R + 4 * s
  ImGui.DrawList_PathArcTo(dl, cx, cy, ar, a0, a1, 40)
  ImGui.DrawList_PathStroke(dl, C.arc_bg, 0, 3.5 * s)
  if v and enabled and v > 0.002 then
    ImGui.DrawList_PathArcTo(dl, cx, cy, ar, a0, a0 + (a1 - a0) * v, 40)
    ImGui.DrawList_PathStroke(dl, acc, 0, 3.5 * s)
  end
  ImGui.DrawList_AddCircleFilled(dl, cx, cy, R, C.knob_edge, 40)
  ImGui.DrawList_AddCircleFilled(dl, cx, cy, R - 2 * s, enabled and C.knob_body or C.cell_empty, 40)
  ImGui.DrawList_AddCircle(dl, cx, cy, R - 2 * s, enabled and BBD.lighten(C.knob_body, 18) or C.border_dim, 40, 1)
  if v and enabled then
    local ang = a0 + (a1 - a0) * v
    local ca, sa = math.cos(ang), math.sin(ang)
    ImGui.DrawList_AddLine(dl, cx + ca * R * 0.3, cy + sa * R * 0.3, cx + ca * (R - 5 * s), cy + sa * (R - 5 * s),
      C.text, 2.5 * s)
  end
end

---------------------------------------------------------------- footswitch + LED
function BBD.switch(ImGui, dl, cx, cy, R, ledy, on, acc, s, enabled, pressed)
  local C = BBD.C
  -- LED
  local lr = 4.5 * s
  if on and enabled then
    ImGui.DrawList_AddCircleFilled(dl, cx, ledy, lr * 2.2, BBD.alpha(acc, 0.18), 24)
    ImGui.DrawList_AddCircleFilled(dl, cx, ledy, lr, acc, 24)
  else
    ImGui.DrawList_AddCircleFilled(dl, cx, ledy, lr, C.led_off, 24)
  end
  ImGui.DrawList_AddCircle(dl, cx, ledy, lr, C.knob_edge, 24, 1)
  -- footswitch: hex nut + metal cap
  ImGui.DrawList_AddCircleFilled(dl, cx, cy, R + 3 * s, C.knob_edge, 6)
  local cap = enabled and (pressed and C.metal_dark or C.metal) or C.cell_empty
  ImGui.DrawList_AddCircleFilled(dl, cx, cy, R, cap, 32)
  ImGui.DrawList_AddCircle(dl, cx, cy, R, enabled and BBD.lighten(C.metal, 30) or C.border_dim, 32, 1)
  if enabled then
    ImGui.DrawList_AddCircle(dl, cx, cy, R * 0.55, pressed and C.metal or C.metal_dark, 32, 1)
  end
end

---------------------------------------------------------------- full cell (window)
-- I = BB.info(), st = { hover, active, glob }
function BBD.cell(ImGui, ctx, dl, F, x, y, w, h, I, s, st)
  local C, acc = BBD.C, BBD.accent()
  local enabled = not I.empty and not I.missing
  local bg = I.empty and C.cell_empty or C.cell
  if st.hover then bg = BBD.lighten(bg, 8) end
  ImGui.DrawList_AddRectFilled(dl, x, y, x + w, y + h, bg, 6 * s)
  ImGui.DrawList_AddRect(dl, x, y, x + w, y + h, I.empty and C.border_dim or C.border, 6 * s, 0, 1)
  if st.last then
    ImGui.DrawList_AddRectFilled(dl, x + 6 * s, y + h - 3 * s, x + w - 6 * s, y + h - 1 * s, acc, 1)
  end

  local cx = x + w / 2
  -- top line: slot number + FX name
  ImGui.PushFont(ctx, F.s)
  local id = BB.slot_name(I.kind, I.n)
  ImGui.DrawList_AddText(dl, x + 5 * s, y + 4 * s, C.dimmer, id)
  if I.fxn and I.fxn ~= "" then
    local idw = ImGui.CalcTextSize(ctx, id) + 9 * s
    local t = BBD.fit(ImGui, ctx, I.fxn, w - idw - 5 * s)
    ImGui.DrawList_AddText(dl, x + idw, y + 4 * s, I.missing and C.missing or C.dim, t)
  end
  ImGui.PopFont(ctx)

  if I.kind == "K" then
    BBD.knob(ImGui, dl, cx, y + h * 0.44, 20 * s, I.v, acc, s, enabled)
    if I.sl and I.sl.t == "act2" then
      ImGui.PushFont(ctx, F.s)
      ImGui.DrawList_AddText(dl, cx - 30 * s, y + h * 0.44 - 6 * s, C.dim, "<")
      ImGui.DrawList_AddText(dl, cx + 26 * s, y + h * 0.44 - 6 * s, C.dim, ">")
      ImGui.PopFont(ctx)
    end
  else
    BBD.switch(ImGui, dl, cx, y + h * 0.50, 14 * s, y + 24 * s, I.on, acc, s, enabled, st.active)
  end

  if I.empty then
    ImGui.PushFont(ctx, F.t)
    local cy = I.kind == "K" and y + h * 0.44 or y + h * 0.50
    local tw, th = ImGui.CalcTextSize(ctx, "+")
    ImGui.DrawList_AddText(dl, cx - tw / 2, cy - th / 2, C.dimmer, "+")
    ImGui.PopFont(ctx)
    ImGui.PushFont(ctx, F.s)
    BBD.text_c(ImGui, ctx, dl, cx, y + h - 18 * s, C.dimmer, "empty", w - 8 * s)
    ImGui.PopFont(ctx)
    return
  end

  BBD.text_c(ImGui, ctx, dl, cx, y + h - 34 * s, enabled and C.text or C.dim, I.lab, w - 8 * s)
  ImGui.PushFont(ctx, F.s)
  BBD.text_c(ImGui, ctx, dl, cx, y + h - 17 * s, I.missing and C.missing or acc, I.txt or "", w - 8 * s)
  ImGui.PopFont(ctx)
end

---------------------------------------------------------------- mini indicators (Display)
function BBD.mini_knob(ImGui, dl, x, y, w, h, I, s, last)
  local C, acc = BBD.C, BBD.accent()
  ImGui.DrawList_AddRectFilled(dl, x, y, x + w, y + h, I.empty and C.cell_empty or C.arc_bg, 2 * s)
  if I.v and not I.missing then
    ImGui.DrawList_AddRectFilled(dl, x, y + h * (1 - I.v), x + w, y + h, last and acc or BBD.alpha(acc, 0.65), 2 * s)
  elseif I.sl and I.sl.t == "act2" then
    ImGui.DrawList_AddRect(dl, x, y, x + w, y + h, C.dim, 2 * s, 0, 1)
  elseif I.missing then
    ImGui.DrawList_AddRect(dl, x, y, x + w, y + h, C.missing, 2 * s, 0, 1)
  end
  if last then ImGui.DrawList_AddRect(dl, x - 1, y - 1, x + w + 1, y + h + 1, C.text, 2 * s, 0, 1) end
end

function BBD.mini_led(ImGui, dl, cx, cy, rr, I, s, last)
  local C, acc = BBD.C, BBD.accent()
  local col = C.led_off
  if I.empty then col = C.cell_empty
  elseif I.missing then col = BBD.alpha(C.missing, 0.6)
  elseif I.on then col = acc end
  ImGui.DrawList_AddCircleFilled(dl, cx, cy, rr, col, 16)
  ImGui.DrawList_AddCircle(dl, cx, cy, rr, last and C.text or C.knob_edge, 16, 1)
end

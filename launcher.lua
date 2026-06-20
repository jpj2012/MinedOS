-- ================================
-- MinedOS Launcher (Startbildschirm)
-- ================================

local gui = loadModule("/lib/gui.lua")

local apps = {
  {name = "Bot Manager", path = "/apps/botmanager.lua", color = 0x336699},
  {name = "Terminal", path = "/bin/shell.lua", color = 0x555555},
}

local function runApp(app)
  local ok, appModule = pcall(loadModule, app.path)
  if not ok then
    term.clear()
    term.write("Fehler beim Laden von " .. app.path .. ":\n" .. tostring(appModule) .. "\n")
    term.write("Weiter mit beliebiger Taste...\n")
    computer.pullSignal()
    return
  end
  if appModule and appModule.run then
    local ok2, err2 = pcall(appModule.run)
    if not ok2 then
      term.clear()
      term.write("App abgestuerzt: " .. tostring(err2) .. "\n")
      term.write("Weiter mit beliebiger Taste...\n")
      computer.pullSignal()
    end
  end
end

local function drawHome()
  term.clear()
  gui.fillRect(1, 1, term.w, 1, 0x222222)
  gui.text(2, 1, "MinedOS", 0xFFFFFF, 0x222222)

  local widgets = {}
  local startX, startY = 3, 3
  local boxW, boxH = 18, 3

  for i, app in ipairs(apps) do
    local x = startX
    local y = startY + (i - 1) * (boxH + 1)
    local btn = gui.newButton(x, y, boxW, boxH, app.name, function()
      runApp(app)
    end, {bg = app.color})
    btn:draw()
    widgets[#widgets + 1] = btn
  end

  return widgets
end

-- === Hauptschleife ===
while true do
  local widgets = drawHome()
  local signal = {computer.pullSignal()}
  if signal[1] == "touch" then
    local x, y = signal[3], signal[4]
    for _, w in ipairs(widgets) do
      if w:hit(x, y) then break end
    end
  end
end

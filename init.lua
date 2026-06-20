-- ================================
-- MinedOS Kernel / Init
-- Initialisiert Bildschirm, Tastatur
-- und Dateisystem, startet die Shell.
-- ================================

local gpuAddr = component.list("gpu")()
local screenAddr = component.list("screen")()
if not gpuAddr or not screenAddr then
  error("MinedOS: Kein GPU/Screen gefunden")
end

local gpu = component.proxy(gpuAddr)
gpu.bind(screenAddr)
local w, h = gpu.maxResolution()
gpu.setResolution(w, h)
gpu.setBackground(0x000000)
gpu.setForeground(0xFFFFFF)
gpu.fill(1, 1, w, h, " ")

-- === Terminal-Bibliothek ===
local term = {}
term.cx, term.cy = 1, 1
term.w, term.h = w, h

function term.scroll()
  gpu.copy(1, 2, term.w, term.h - 1, 0, -1)
  gpu.fill(1, term.h, term.w, 1, " ")
end

function term.newline()
  term.cx = 1
  term.cy = term.cy + 1
  if term.cy > term.h then
    term.scroll()
    term.cy = term.h
  end
end

function term.write(text)
  local pos = 1
  while true do
    local nl = text:find("\n", pos, true)
    local segment = nl and text:sub(pos, nl - 1) or text:sub(pos)
    if #segment > 0 then
      gpu.set(term.cx, term.cy, segment)
      term.cx = term.cx + #segment
    end
    if not nl then break end
    term.newline()
    pos = nl + 1
  end
end

function term.clear()
  gpu.fill(1, 1, term.w, term.h, " ")
  term.cx, term.cy = 1, 1
end

function term.read()
  local buffer = ""
  while true do
    local signal = {computer.pullSignal()}
    if signal[1] == "key_down" then
      local char = signal[3]
      local code = signal[4]
      if code == 28 then -- Enter
        term.newline()
        return buffer
      elseif code == 14 then -- Backspace
        if #buffer > 0 then
          buffer = buffer:sub(1, -2)
          term.cx = term.cx - 1
          if term.cx < 1 then term.cx = 1 end
          gpu.set(term.cx, term.cy, " ")
        end
      elseif char and char >= 32 and char < 127 then
        local c = string.char(char)
        buffer = buffer .. c
        gpu.set(term.cx, term.cy, c)
        term.cx = term.cx + 1
        if term.cx > term.w then
          term.newline()
        end
      end
    end
  end
end

-- === Dateisystem-Bibliothek ===
local fs = {}
fs.proxy = component.proxy(bootAddress)

function fs.list(path)
  return fs.proxy.list(path)
end

function fs.exists(path)
  return fs.proxy.exists(path)
end

function fs.isDirectory(path)
  return fs.proxy.isDirectory(path)
end

function fs.readFile(path)
  local handle, err = fs.proxy.open(path, "r")
  if not handle then return nil, err end
  local buffer = {}
  while true do
    local chunk = fs.proxy.read(handle, 8192)
    if not chunk then break end
    buffer[#buffer + 1] = chunk
  end
  fs.proxy.close(handle)
  return table.concat(buffer)
end

-- === Netzwerk-Bibliothek (Internetkarte) ===
local net = {}

function net.available()
  return component.isAvailable("internet")
end

function net.get(url)
  if not net.available() then
    return nil, "Keine Internetkarte installiert"
  end
  local inet = component.internet
  local handle, err = inet.request(url)
  if not handle then
    return nil, err
  end
  local buffer = {}
  while true do
    local chunk, reason = handle.read()
    if chunk then
      buffer[#buffer + 1] = chunk
    else
      if reason then
        handle.close()
        return nil, reason
      end
      break
    end
  end
  handle.close()
  return table.concat(buffer)
end

-- === Modul-Lader (fuer GUI-Bibliothek, Apps, Daten-Dateien) ===
function _G.loadModule(path)
  local code, err = fs.readFile(path)
  if not code then
    error("Modul nicht gefunden: " .. path .. " (" .. tostring(err) .. ")")
  end
  local fn, loadErr = load(code, "=" .. path)
  if not fn then
    error("Modul fehlerhaft: " .. path .. " (" .. tostring(loadErr) .. ")")
  end
  return fn()
end

-- === Globale Verfuegbarkeit fuer Launcher/Apps ===
_G.term = term
_G.fs = fs
_G.gpu = gpu
_G.net = net

-- === Launcher laden und starten ===
local launcherCode, err = fs.readFile("/launcher.lua")
if not launcherCode then
  term.write("MinedOS: Launcher nicht gefunden (/launcher.lua)\n")
  term.write("Fehler: " .. tostring(err) .. "\n")
  while true do computer.pullSignal() end
end

local launcherFn, loadErr = load(launcherCode, "=launcher")
if not launcherFn then
  term.write("MinedOS: Launcher-Fehler: " .. tostring(loadErr) .. "\n")
  while true do computer.pullSignal() end
end

local ok, runErr = pcall(launcherFn)
if not ok then
  term.write("MinedOS: Launcher abgestuerzt: " .. tostring(runErr) .. "\n")
  while true do computer.pullSignal() end
end

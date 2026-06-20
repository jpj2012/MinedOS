-- ================================
-- MinedOS Installer
-- Wird unter OpenOS ausgefuehrt:
--
--   wget -f https://raw.githubusercontent.com/DEINUSER/DEINREPO/main/installer.lua /tmp/installer.lua
--   /tmp/installer.lua https://raw.githubusercontent.com/DEINUSER/DEINREPO/main
--
-- Das zweite Argument ist die Basis-URL zu deinem Repo (Branch-Ordner).
-- ================================

local component = require("component")
local fs = require("filesystem")

local args = {...}
local REPO_BASE = args[1]

if not REPO_BASE then
  print("Verwendung: installer.lua <raw-github-basis-url>")
  print("Beispiel:   installer.lua https://raw.githubusercontent.com/DeinUser/DeinRepo/main")
  return
end

if not component.isAvailable("internet") then
  print("Fehler: Keine Internetkarte gefunden. Bitte eine Internetkarte einbauen.")
  return
end

local function httpGet(url)
  local inet = component.internet
  local handle, err = inet.request(url)
  if not handle then return nil, err end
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

local files = {
  "/init.lua",
  "/launcher.lua",
  "/bin/shell.lua",
  "/lib/gui.lua",
  "/apps/botmanager.lua",
  "/data/bots.lua",
}

print("MinedOS Installer")
print("==================")
print("Quelle: " .. REPO_BASE)
print("")

for _, relPath in ipairs(files) do
  io.write("  " .. relPath .. " ... ")
  local data, err = httpGet(REPO_BASE .. relPath)
  if not data then
    print("FEHLER (" .. tostring(err) .. ")")
    return
  end
  local dir = fs.path(relPath)
  if dir and not fs.exists(dir) then
    fs.makeDirectory(dir)
  end
  local file = io.open(relPath, "w")
  file:write(data)
  file:close()
  print("OK (" .. #data .. " Bytes)")
end

print("")
print("Lade Bootloader...")
local eepromCode, err = httpGet(REPO_BASE .. "/eeprom_boot.lua")
if not eepromCode then
  print("FEHLER beim Laden des Bootloaders: " .. tostring(err))
  return
end

if component.isAvailable("eeprom") then
  component.eeprom.set(eepromCode)
  component.eeprom.setLabel("MinedOS")
  print("EEPROM erfolgreich geflasht und als 'MinedOS' markiert.")
else
  print("Warnung: Kein EEPROM gefunden, Bootloader wurde NICHT geflasht.")
  print("Speichere eeprom_boot.lua trotzdem lokal ab unter /eeprom_boot.lua")
  local file = io.open("/eeprom_boot.lua", "w")
  file:write(eepromCode)
  file:close()
end

print("")
print("Installation abgeschlossen! Mit 'reboot' MinedOS starten.")

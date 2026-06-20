-- ================================
-- MinedOS Bootloader (EEPROM)
-- Minimaler Bootloader: sucht ein
-- Dateisystem mit /init.lua und
-- startet es.
-- ================================

local function findBootFS()
  for address in component.list("filesystem") do
    if component.invoke(address, "exists", "/init.lua") then
      return address
    end
  end
end

local function readFile(proxy, path)
  local handle, err = proxy.open(path, "r")
  if not handle then return nil, err end
  local buffer = {}
  while true do
    local chunk = proxy.read(handle, 8192)
    if not chunk then break end
    buffer[#buffer + 1] = chunk
  end
  proxy.close(handle)
  return table.concat(buffer)
end

local function boot()
  local addr = findBootFS()
  if not addr then
    error("Kein Bootmedium mit /init.lua gefunden!")
  end

  local proxy = component.proxy(addr)
  local code, err = readFile(proxy, "/init.lua")
  if not code then
    error("Konnte /init.lua nicht lesen: " .. tostring(err))
  end

  local init, loadErr = load(code, "=init")
  if not init then
    error("init.lua fehlerhaft: " .. tostring(loadErr))
  end

  _G.bootAddress = addr
  init()
end

local ok, err = pcall(boot)
if not ok then
  -- Notfall-Fehleranzeige direkt ueber GPU/Screen
  local gpuAddr = component.list("gpu")()
  local screenAddr = component.list("screen")()
  if gpuAddr and screenAddr then
    local gpu = component.proxy(gpuAddr)
    gpu.bind(screenAddr)
    gpu.setResolution(50, 16)
    gpu.fill(1, 1, 50, 16, " ")
    gpu.set(1, 1, "MinedOS Boot-Fehler:")
    gpu.set(1, 2, tostring(err))
  end
  while true do computer.pullSignal() end
end

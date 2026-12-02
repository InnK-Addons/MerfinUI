local configRegistry = {}

function Merfin.SetConfig(configName, configTable)
  if type(configName) == "string" and type(configTable) == "table" then
    configRegistry[configName] = configTable
  end
end

function Merfin.GetConfig(configName)
  return configRegistry[configName]
end

function Merfin.HasConfig(configName)
  return configRegistry[configName] ~= nil
end

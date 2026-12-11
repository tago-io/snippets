-- @title: Device Pairing
-- @description: Create a device with a serial number from an Endpoint, and delete it again if a later step fails
-- @tags: devices, create, token, serial, delete, endpoint

--[[
  Analysis Example
  Pair a device by serial number

  An Endpoint receives { "name": "...", "serial": "..." } and creates the device
  with that serial number on its first token, so a network middleware can find
  the device by serial. If a later step fails, the script deletes the device it
  just created, so a failed pairing leaves no orphan device.

  A device created earlier without a serial gets one through
  device:createToken({ serie_number = ... }) instead.

  Instructions
  Turn on the Endpoint for this Analysis, and add a policy targeting the
  Analysis that allows "Create", "Access", "Edit", "Token access", and "Delete"
  on devices with the tag kind = sensor. Set NETWORK_ID and CONNECTOR_ID as
  environment variables.
]]

-- pcall error messages carry a stack trace; keep the first line for the caller.
local function first_line(message)
  return (string.split(tostring(message), "\n"))[1]
end

Analysis.use(function(context, scope)
  local body = scope or {}
  if type(body.name) ~= "string" or type(body.serial) ~= "string" then
    return { status = 400, json = { error = "name and serial are required" } }
  end

  local created, create_error = pcall(Devices.create, {
    name = body.name,
    type = "immutable",
    chunk_period = "month",
    chunk_retention = 1,
    network = context.environment.NETWORK_ID,
    connector = context.environment.CONNECTOR_ID,
    serie_number = body.serial,
    tags = { { key = "kind", value = "sensor" } },
  })
  if not created then
    return { status = 422, json = { error = first_line(create_error) } }
  end
  local device = create_error

  -- Any later step that fails rolls the device back.
  local ok, step_error = pcall(function()
    device:setParams({ { key = "serial", value = body.serial, sent = true } })
  end)
  if not ok then
    device:delete()
    return { status = 422, json = { error = first_line(step_error) } }
  end

  return { status = 201, json = { id = device.id } }
end)

-- @title: Delete Entity Rows
-- @description: Find entity rows by a field value and delete them, at most 10 IDs per call
-- @tags: entities, delete, data

--[[
  Analysis Example
  Delete entity rows

  entity:deleteData takes 1 to 10 row IDs per call, so the script reads the
  matching rows and deletes them in batches of 10.

  Instructions
  Set ENTITY_ID as an environment variable. Add a policy targeting this Analysis
  that allows "Access" and "Delete data" on the entity.
]]

Analysis.use(function(context, scope)
  local entity = Entities.get(context.environment.ENTITY_ID)
  local rows = entity:getData({ filter = { status = "archived" }, amount = 100 })

  local batch = {}
  for _, row in rows do
    table.insert(batch, row.id)
    if #batch == 10 then
      print(entity:deleteData({ ids = batch }))
      batch = {}
    end
  end
  if #batch > 0 then
    print(entity:deleteData({ ids = batch }))
  end
end)

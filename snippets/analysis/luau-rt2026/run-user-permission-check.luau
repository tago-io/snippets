-- @title: Run User Permission Check
-- @description: Let only TagoRUN users with the tag access = admin use an Endpoint
-- @tags: run users, tags, permissions, endpoint

--[[
  Analysis Example
  Check the caller's TagoRUN user tags

  An Endpoint runs with the Analysis's permissions, never the caller's, so the
  script decides what the caller may do. context.request.caller tells who
  called; RunUsers.info reads that TagoRUN user's tags.

  Instructions
  Turn on the Endpoint for this Analysis. Add a policy targeting this Analysis
  that allows "Access" on TagoRUN users, and a policy targeting the TagoRUN users
  that allows "Call Endpoint" on this Analysis.
]]

local function has_tag(user, key, value)
  for _, tag in user.tags or {} do
    if tag.key == key and tag.value == value then
      return true
    end
  end
  return false
end

Analysis.use(function(context, scope)
  local caller = context.request.caller
  if caller.type ~= "run_user" then
    return { status = 403, json = { error = "TagoRUN users only" } }
  end

  local user = RunUsers.info(caller.id)
  if not has_tag(user, "access", "admin") then
    return { status = 403, json = { error = "admins only" } }
  end

  return { json = { ok = true, user = user.name } }
end)

local M = {}

local function slug(text, fallback)
  local name = (text or ""):lower()
    :gsub("[^a-z0-9_-]+", "-")
    :gsub("[-_][-_]+", "-")
    :gsub("^[-_]+", "")
    :gsub("[-_]+$", "")
  return name ~= "" and name or fallback
end

-- Return the contest ID and problem index when the judge exposes them in the URL.
local function from_url(url)
  local host, path = (url or ""):match("^https?://([^/]+)(/[^?#]*)")
  if not host then
    return
  end
  host = host:lower():gsub("^www%.", "")
  path = path:gsub("/+$", "")
  if host == "codeforces.com" then
    local id, index = path:match("^/contest/(%d+)/problem/([A-Za-z][0-9]*)$")
    if not id then
      id, index = path:match("^/gym/(%d+)/problem/([A-Za-z][0-9]*)$")
    end
    if not id then
      id, index = path:match("^/problemset/problem/(%d+)/([A-Za-z][0-9]*)$")
    end
    return id, index
  elseif host == "atcoder.jp" then
    local id, task = path:match("^/contests/([A-Za-z0-9_-]+)/tasks/([A-Za-z0-9_-]+)$")
    return id, task and task:match("_([A-Za-z0-9]+)$")
  elseif host == "cses.fi" then
    return nil, path:match("^/problemset/task/(%d+)$")
  end
end

function M.contest(task)
  local id = from_url(task.url)
  local group = task.group or ""
  return slug(id or group:match(" - (.+)$") or group, "contest")
end

function M.problem(task)
  local _, index = from_url(task.url)
  local name = task.name or ""
  local prefix = name:match("^%s*([A-Za-z][0-9]*)[.)%:]%s")
  return slug(index or prefix or name, "problem")
end

return M

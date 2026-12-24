local mnt = arg[1]
if not mnt then
  os.exit(0)
end

-- POSIX single-quote escaping for safe shell interpolation
local function shq(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function shell(cmd)
  local f = io.popen(cmd)
  local out = f:read("*a") or ""
  f:close()
  return out
end

local function lines(s)
  local t = {}
  for line in s:gmatch("[^\n]+") do
    table.insert(t, line)
  end
  return t
end

local function trim(s)
  return s:gsub("^%s+", ""):gsub("%s+$", "")
end

local dcim_dirs = lines(shell("find " .. shq(mnt) .. " -type d -iname DCIM"))
if #dcim_dirs == 0 then
  os.exit(0)
end

local home = os.getenv("HOME")
local dest = home .. "/Pictures"
local count = 0

for _, dir in ipairs(dcim_dirs) do
  for _, file in ipairs(lines(shell("find " .. shq(dir) .. " -type f"))) do
    local qfile = shq(file)

    local day = trim(shell("exiftool -s3 -d '%Y-%m-%d' -DateTimeOriginal " .. qfile .. " 2>/dev/null"))
    if day == "" then
      day = trim(shell("exiftool -s3 -d '%Y-%m-%d' -CreateDate " .. qfile .. " 2>/dev/null"))
    end
    -- shortcut: no EXIF/CreateDate falls back to mtime, not the shot date
    if day == "" then
      day = trim(shell("date -d @$(stat -c %Y " .. qfile .. ") +%Y-%m-%d"))
    end

    local outdir = dest .. "/" .. day
    os.execute("mkdir -p " .. shq(outdir))

    -- shortcut: dedup by filename only; same name+different content from another card won't merge
    local ok = os.execute("cp -n " .. qfile .. " " .. shq(outdir .. "/"))
    if ok then
      count = count + 1
    end
  end
end

if count > 0 then
  os.execute(
    "notify-send "
      .. shq("DCIM Ingest")
      .. " "
      .. shq(string.format("Imported %d file(s) into %s", count, dest))
  )
end

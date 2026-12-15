-- Store only the playback rate. Invalid or old data has a safe default.
local M={}
local file='playback-rate.txt'
function M.read(fs)
    local value=tonumber(fs.read(file,16) or '')
    return (value==2 or value==4) and value or 1
end
function M.set(a,rate)
    if rate~=1 and rate~=2 and rate~=4 then return false end
    a.speed=rate
    local ok=a.storage.write(file,tostring(rate))
    a.unsaved=not ok
    return true
end
return M

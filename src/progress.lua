-- Only the last permanently unlocked core needs to survive between runs.
-- Use the stable ID, not a numeric menu slot or a save of the current run.
local Cores=require('src.cores')
local Progress={}
local file='unlocked-cores.txt'

function Progress.load(fs)
    local last=fs.read(file,32)
    -- Reading the last unlocked ID also preserves the old bundled reward:
    -- an existing "lock" record still grants the first three machines.
    return {storage=fs,unlocked=Cores.unlockAt[last] or 0}
end

function Progress.save(p)
    if not p.dirty then return true end
    local ok=p.storage.write(file,Cores.order[p.unlocked])
    p.dirty=not ok
    return not p.dirty
end

-- Commit once when the last turn settles, even if the player immediately
-- opens a receipt, goes back to the title, or closes the game.
function Progress.complete(p,u)
    if not u.voyage or u.phase~='won' or u.winRecorded or u.stage~=#u.targets
        or #u.history~=#u.targets then return false end
    u.winRecorded=true
    if p.unlocked>=Cores.playable then return false end
    p.unlocked=p.unlocked+1
    u.unlocked=p.unlocked
    u.award=Cores.order[p.unlocked]
    p.fresh,p.dirty=u.award,true
    Progress.save(p)
    return true
end

return Progress

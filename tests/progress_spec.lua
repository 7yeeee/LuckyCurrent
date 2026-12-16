local Progress=require('src.progress')
local Run=require('src.voyage')
local Auto=require('src.auto_voyage')
local C=require('src.cores')
local function first() return 1 end
local files,writes={},0
local blocked=false
local storage={
    read=function(name) return files[name] end,
    write=function(name,value)
        if blocked then return nil,'read only' end
        writes=writes+1
        files[name]=value
        return true
    end
}
local p=Progress.load(storage)
assert(p.unlocked==0 and C.playable==6)
assert(Progress.load({read=function() return 'not a valid record' end}).unlocked==0)
local order={'quad','grid','lock','cross','cascade','orbit'}
for i,id in ipairs(order) do
    assert(C.unlockAt[id]==i and C.order[i]==id)
    local old={read=function() return id end}
    assert(Progress.load(old).unlocked==i)
end
assert(Progress.load({read=function() return 'standard' end}).unlocked==0)
local locked=Run.new(first,first,true)
assert(locked.unlocked==0)
for i=1,7 do
    assert(not Auto.start(locked,1,i) and locked.phase=='outfit')
    if i<=6 then assert(not locked:setCore(C.order[i])) end
end
assert(not Progress.complete(p,locked) and not Progress.complete(p,{phase='won'}))
for _,marble in ipairs({true,false}) do
    local u=Run.new(first,first,marble)
    assert(Auto.start(u,2) and u.selected and u.core=='standard' and u.gear=='helm')
    assert(#u.strips==3 and u.layout.rows==1 and u.used==2)
    u.target=1e9
    for spin=1,u.maxSpins do
        assert(u:spin() and u:finish(0,spin))
        if marble then assert(u:updateDrop(30)) end
        if u.mid then assert(Auto.advance(u,1)) end
    end
    assert(u.phase=='lost' and not Progress.complete(p,u) and p.unlocked==0 and writes==0)
    u:reset()
    assert(not Auto.start(u,1,1) and Auto.start(u,3) and u.core=='standard')
end
local function win(marble,core)
    local u=Run.new(first,first,marble,p.unlocked)
    assert(Auto.start(u,1,core))
    for i=1,6 do
        u.target=1
        assert(u:spin() and u:finish(0,i))
        if marble then assert(u:updateDrop(30)) end
        if i<6 then
            assert(not Progress.complete(p,u))
            assert(Auto.advance(u,1))
            if u.phase~='ready' then assert(Auto.advance(u,1)) end
            assert(u.stage==i+1)
        end
    end
    assert(u.phase=='won')
    return u
end
-- Start at Standard and reload from the saved ID after every clear.
-- Alternate modes to check that progress is shared across rulesets.
for i,id in ipairs(order) do
    local u=win(i%2==1,i>1 and i-1 or nil)
    assert(u.core==(i==1 and 'standard' or order[i-1]) and not u.award)
    blocked=i==2
    assert(Progress.complete(p,u) and u.award==id and p.fresh==id)
    assert(not Progress.complete(p,u) and p.unlocked==i and u.unlocked==i)
    if blocked then
        assert(p.dirty and Progress.load(storage).unlocked==i-1)
        blocked=false
        assert(Progress.save(p) and not p.dirty)
    end
    assert(files['unlocked-cores.txt']==id and writes==i)
    p=Progress.load(storage)
    assert(p.unlocked==i)
    u:reset()
    assert(u.unlocked==i and not u.award and not u.winRecorded)
    assert(not Auto.start(u,1) and not Auto.start(u,1,i+1))
    assert(Auto.start(u,1,i) and u.core==id)
    assert(not u:setCore('quad'))
    for j=1,C.playable do
        local nextRun=Run.new(first,first,false,p.unlocked)
        assert(Auto.start(nextRun,1,j)==(j<=i))
    end
end
for i=4,6 do
    local u=win(i~=5,i)
    assert(not Progress.complete(p,u) and not u.award and p.unlocked==6 and writes==6)
end
print('OK: Standard until first clear, one Core per win, both modes, losses, old saves, retry and cap')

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
assert(p.unlocked==3 and C.playable==6)
assert(Progress.load({read=function() return 'not a valid record' end}).unlocked==3)
local locked=Run.new(first,first,true)
for i=4,7 do
    assert(not Auto.start(locked,1,i) and locked.phase=='outfit')
    if i<=6 then assert(not locked:setCore(C.order[i])) end
end
assert(not Progress.complete(p,locked) and not Progress.complete(p,{phase='won'}))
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
for i,id in ipairs({'cross','cascade','orbit'}) do
    local u=win(i~=2,1)
    blocked=i==2
    assert(Progress.complete(p,u) and u.award==id and u.unlocked==3+i)
    assert(not Progress.complete(p,u) and p.unlocked==3+i)
    if blocked then
        assert(p.dirty and Progress.load(storage).unlocked==4)
        blocked=false
        assert(Progress.save(p) and not p.dirty)
    end
    p=Progress.load(storage)
    assert(p.unlocked==3+i and writes==i)
    u:reset()
    assert(u.unlocked==p.unlocked and not u.award and not u.winRecorded)
    assert(not Auto.start(u,1,4+i))
    assert(Auto.start(u,1,3+i) and u.core==id)
    assert(not u:setCore('quad'))
end
for i=4,6 do
    local u=win(i~=5,i)
    assert(not Progress.complete(p,u) and not u.award and p.unlocked==6 and writes==3)
end
print('OK: initial three cores, locked choices, both modes, consecutive wins, reload, retry and unlock cap')

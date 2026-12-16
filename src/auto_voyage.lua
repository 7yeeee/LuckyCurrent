-- The player chooses all equipment. Only its passive effects run automatically.
local Cores=require('src.cores')
local Fusion=require('src.fusion')
local Chance=require('src.chance')
local M=require('src.marbles')
local A={}

local function pick(u,t) return t[u.lootRng(#t)] end

-- Spread copies across reels. Alternate with trimming non-favoured tiles,
-- so a cut never deletes the symbol this run is building up.
local function upgradeStrip(u)
    local add=(u.stage+u.used)%2==1
    for attempt=1,2 do
        local choices,best={},-1
        for col,row in ipairs(u.strips) do
            local matches,others=0,{}
            for i,id in ipairs(row) do
                if Fusion.has(u.fusion,id,u.favorite) then matches=matches+1 else others[#others+1]=i end
            end
            if (add and #row<12) or (not add and #row>3 and #others>0) then
                local weight=add and (1-matches/#row) or #others
                if weight>best then choices,best={},weight end
                if weight==best then choices[#choices+1]={col=col,others=others} end
            end
        end
        if #choices>0 then
            local choice=pick(u,choices)
            local col=choice.col
            local row=u.strips[col]
            local pos=add and u.lootRng(#row) or pick(u,choice.others)
            local id=add and u.favorite or row[pos]
            assert(u:edit(col,pos,add and 'add' or 'remove',id))
            return {column=col,symbol=id,amount=add and 1 or -1}
        end
        add=not add
    end
end

local function prepare(u)
    u.changes={}
    while u.edits>0 do
        local change=upgradeStrip(u)
        if not change then break end
        u.changes[#u.changes+1]=change
    end
    Chance.prepare(u)
    -- Keep the roll visible even while the previous reward fills the lower
    -- readout. Tooltips show the other installed modules' edits separately.
    u.modNotes={}
    local sets={}
    for _,c in ipairs(u.changes) do
        if c.source then
            local set=sets[c.source] or {}
            set[c.symbol]=(set[c.symbol] or 0)+c.amount
            sets[c.source]=set
        end
    end
    for id,set in pairs(sets) do
        local text={}
        for symbol,ball in ipairs(M.types) do
            if set[symbol] then text[#text+1]=ball.name..('%+d'):format(set[symbol]) end
        end
        u.modNotes[id]=table.concat(text,' ')
    end
    local c=u.changes[1]
    if u.modNotes.parrot then
        u.autoNote='鹦鹉 · '..u.modNotes.parrot
    elseif c then
        u.autoNote=('第%d轮 %s%+d'):format(c.column,M.types[c.symbol].name,c.amount)
    else u.autoNote=nil end
    -- All changes have already been applied, before the first pull.
    u.changed={}
end

function A.start(u,gearIndex,coreIndex)
    -- Ignore invalid or repeated picks before drawing any random numbers.
    if u.phase~='outfit' or not u.starters[gearIndex] then return false end
    local core
    if u.unlocked==0 then
        if coreIndex~=nil then return false end
        core='standard'
    else
        core=Cores.order[coreIndex]
        if not core or core=='standard' then return false end
    end
    if not u:setCore(core) then return false end
    assert(u:choose(gearIndex))
    u.favorite=u.lootRng(6)
    prepare(u)
    return true
end

-- A matching pair on the lock core stays for the next pull.
function A.hold(u)
    if not u.layout.lock or u.phase~='ready' or u.spins<1 then return end
    u.locked={}
    if u.spins>=u.maxSpins then return end
    for i,id in ipairs(u.symbols) do
        for j=1,i-1 do
            if Fusion.same(u.fusion,u.symbols[j],id) then
                assert(u:toggleLock(j) and u:toggleLock(i))
                return true
            end
        end
    end
end

function A.advance(u,index)
    -- Wait for the player's fusion or dock pick before preparing the next island.
    local mid=u.mid
    if not u:pick(index) then return false end
    if mid then A.hold(u)
    elseif u.phase=='ready' then prepare(u) end
    return true
end

return A

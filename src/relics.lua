-- Compile once on entry to each island. Evaluations are side-effect free:
-- the actual payout and the receipt use the very same resolver.
local L=require('src.locale')
local C=require('src.catalog')
local Chance=require('src.chance')
local Fusion=require('src.fusion')
local names={'樱桃','柠檬','铃铛','钻石','星星','红七'}
local R=setmetatable({triples={35,40,45,50,55,70},pair=14,miss=4},{__index=C})

local function configure(plan,setup,scale)
    for key,amount in pairs(setup) do
        assert(plan[key]~=nil,'Unknown setup modifier: '..key)
        plan[key]=plan[key]+amount*(scale or 1)
    end
end

function R.build(gear,items,modules,fusion)
    local plan={spins=6,edits=1,starterBoost=1,redSevens=0,
        items={},modules={},board={},reels={},owned=0,distinct=0,starter=gear and C.info[gear],fusion=fusion}
    local seen,types={},{}
    local function install(ids,kind,out)
        for _,id in ipairs(ids or {}) do
            local spec=assert(C.info[id],id)
            local board=kind=='item' and spec.kind=='board'
            assert((spec.kind==kind or board) and not seen[id],'Invalid slot or duplicate: '..id)
            seen[id]=true
            if board then plan.board[id]=true
            elseif spec.op=='reel' then plan.reels[id]=true
            else out[#out+1]=spec end
            if kind=='item' then
                plan.owned=plan.owned+1
                if not types[spec.group] then
                    types[spec.group],plan.distinct=true,plan.distinct+1
                end
            end
            if spec.op=='setup' then
                configure(plan,spec.effect)
                if spec.effect.starterBoost then plan.booster=spec end
            end
        end
    end
    install(items,'item',plan.items)
    install(modules,'module',plan.modules)
    if gear then
        assert(plan.starter and plan.starter.kind=='starter','Invalid starter')
        if plan.starter.setup then configure(plan,plan.starter.setup,plan.starterBoost) end
    end
    return plan
end

-- A tile can qualify for two colours, but occupies only one position.
-- Items share this view without ever seeing a wildcard substitution.
local Line={}
Line.__index=Line
function Line:at(pos,a,b)
    local id=self.row[pos]
    return Fusion.has(self.fusion,id,a) or (b~=nil and Fusion.has(self.fusion,id,b))
end

function Line:same(i,j)
    return Fusion.same(self.fusion,self.row[i],self.row[j])
end

function Line:count(a,b)
    local count=0
    for i=1,3 do if self:at(i,a,b) then count=count+1 end end
    return count
end

function Line:both(a,b)
    return self.n[a]>0 and self.n[b]>0 and self:count(a,b)>=2
end

local function inspect(row,map)
    local n={0,0,0,0,0,0}
    for _,id in ipairs(row) do
        n[id]=n[id]+1
        local extra=Fusion.alias(map,id)
        if extra~=0 and extra~=id then n[extra]=n[extra]+1 end
    end
    local s=setmetatable({n=n,row=row,names=names,fusion=map},Line)
    s.fruit=s:count(1,2)
    return s
end

local function combination(s,wild)
    local best,match,kind=R.miss,nil,'miss'
    for id,value in ipairs(R.triples) do
        local n=wild and s:count(id,wild) or s.n[id]
        if n==3 and value>best then
            best,match,kind=value,id,'triple'
        elseif n==2 and (best<R.pair or (best==R.pair and value>R.triples[match])) then
            best,match,kind=R.pair,id,'pair'
        end
    end
    return best,match,kind
end

function R.evaluate(row,plan,spin,used,remaining,line,lines)
    line,lines=line or 1,lines or 1
    local function roll(spec) return Chance.roller(plan,spin,line,spec.id) end
    local s=inspect(row,plan.fusion)
    local n=s.n
    local result={active={},entries={},mask={},bonus=0,factor=1}
    if plan.fusion then result.fusion={unpack(plan.fusion,1,6)} end
    local function apply(spec,op,value,note)
        if not value or value<=0 then return end
        if op=='factor' then result.factor=result.factor*value
        elseif op=='add' then result.bonus=result.bonus+value end
        result.active[spec.id]=true
        local entries=result.entries
        entries[#entries+1]={id=spec.id,op=op,value=value,note=note}
    end

    -- A wildcard affects combinations only. Positional and per-symbol
    -- effects retain a view of the physical tiles.
    local wild
    for _,spec in ipairs(plan.items) do
        if spec.op=='wild' then
            local symbol=spec.effect(s)
            if symbol then wild=symbol; apply(spec,'wild',symbol) end
        end
    end
    result.wild=wild
    result.base,result.match,result.kind=combination(s,wild)
    for i,id in ipairs(row) do
        result.mask[i]=result.match~=nil and s:at(i,result.match,wild)
        if result.match and id~=result.match and s:at(i,result.match) then result.fusionHit=true end
    end
    s.kind=result.kind
    local m={effects={},groups={},line=line,lines=lines,stars=n[5],spin=spin,limit=plan.spins,used=used or 0,remaining=remaining or 0,
        itemCount=#plan.items,owned=plan.owned,distinct=plan.distinct,triggered=0,best=0}
    if plan.starter then
        local points,note=plan.starter.effect({kind=s.kind,used=m.used,n=n,names=names},roll(plan.starter))
        if plan.starter.id=='sextant' then result.targetNote=note end
        apply(plan.starter,'add',points,note)
        m.starterActive=result.active[plan.starter.id]
        if plan.booster then apply(plan.booster,'add',points*(plan.starterBoost-1)) end
    end
    for _,spec in ipairs(plan.items) do
        if spec.op~='wild' then
            local amount,note=spec.effect(s,roll(spec))
            apply(spec,spec.op,amount,note)
            if amount and amount>0 then
                if spec.op=='add' then m.best=math.max(m.best,amount) end
                m.effects[#m.effects+1]={id=spec.id,name=spec.name,value=amount,op=spec.op}
            end
        end
        if result.active[spec.id] then
            m.triggered=m.triggered+1
            m.groups[spec.group]=(m.groups[spec.group] or 0)+1
        end
    end
    -- Read the completed item report exactly once. The report excludes
    -- starter and module scores so cross-equipment bonuses cannot recurse.
    table.sort(m.effects,function(a,b) return a.id<b.id end)
    for _,spec in ipairs(plan.modules) do
        if spec.op~='setup' then
            local amount,note,op=spec.effect(m,roll(spec))
            apply(spec,op or spec.op,amount,note)
        end
    end
    result.score=math.floor((result.base+result.bonus)*result.factor)
    return result
end

-- A short, deterministic callout. The complete list stays in the receipt.
function R.notice(result)
    local changes=result.redirects
    if changes and #changes>0 then
        local e=changes[#changes]
        return L.name(C.info[e.id])..L(' ',' R')..e.column..L('轮→','→')..L.ball(e.symbol)
    end
    local best,label,weight,match=nil,nil,0,nil
    for _,line in ipairs(result.lines or {result}) do
        if line.fusionHit and (not match or line.base>match.base) then match=line end
        for _,e in ipairs(line.entries) do
            if e.note then
                local impact=e.op=='factor' and (line.base+line.bonus)*(e.value-1) or e.value
                if impact>weight then best,label,weight=e,line.label,impact end
            end
        end
    end
    if best then
        return (label and L.line(label)..' ' or '')..L.note(best.note)..(best.op=='factor' and ' ×' or ' +')..best.value
    elseif match then
        return L('融合 · ','Fusion · ')..L.color(match.match)..L('色',' ')..(match.kind=='triple' and L('三同','Triple') or L('对子','Pair'))
    end
end

return R

-- Exact score and lifetime checks complement the real physics replays.
local M=require('src.marbles')
local Board=require('src.pegboard')
local Run=require('src.voyage')
local R=require('src.relics')
local function first() return 1 end

-- A new board item is offered on every clear, including the fifth.
for _,marble in ipairs({false,true}) do
    local u=Run.new(first,first,marble)
    assert(u:setCore('standard') and u:choose(1))
    for stage=1,5 do
        u.target=1
        assert(u:spin() and u:finish(0,stage))
        if marble then assert(u:updateDrop(25)) end
        assert(u.phase=='reward' and u.stage==stage)
        local seen={}
        for i,id in ipairs(u.offers) do
            assert(not u:has(id))
            assert(R.info[id].kind==(marble and i==3 and 'board' or 'item'))
            assert(not seen[id])
            seen[id]=true
        end
        local item=u.offers[3]
        assert(u:pick(3))
        if u.phase=='dock' then
            for _,id in ipairs(u.offers) do assert(R.info[id].kind=='module') end
            assert(u:pick(1))
        elseif marble and stage<5 then
            assert(u.phase=='fusion' and u:pick(2))
        end
        assert(u:has(item) and #u.items==stage and not next(u.gilded))
        if marble then assert(u.plan.board[item]) else assert(not next(u.plan.board)) end
    end
    u:reset()
    assert(not next(u.plan.board) and not next(u.gilded) and #u.items==0)
end

-- Ownership effects count all items, but only symbol effects can be
-- triggered or missed in the slot machine's score preview.
local p=R.build(nil,{'arc','gild','cherry'},{'pearl','chest','coil','forge'})
local res=R.evaluate({1,2,3},p,1)
assert(p.owned==3 and p.distinct==2 and #p.items==1)
assert(res.score==4+8+6+4+5 and not res.active.arc and not res.active.gild)
assert(not pcall(R.build,nil,{'arc','arc'}))
assert(not pcall(R.build,nil,{}, {'pump'}))

local pin={}
for i,q in ipairs(Board.pegs) do pin[q.kind]=i end
local gilded={}
local function init(id,rules)
    local data={symbol=id,charge=10}
    local d=M.new({data},0,322,rules,gilded)
    local b={id=1,data=data,x=150}
    return d,b,M.event(d,'spawn',b,1)
end

-- A silver pin turns gold *after* awarding its first hit. Its changed
-- identity survives another batch and never mutates the shared geometry.
local d,b,rec=init(5,{gild=true,arc=true})
M.event(d,'hit',b,pin.peg)
assert(rec.boost==11 and d.triggers.gild==1 and not d.triggers.arc)
assert(gilded[pin.peg] and Board.pegs[pin.peg].kind=='peg')
M.event(d,'hit',b,pin.peg)
assert(rec.boost==11+7+15 and rec.hits==5 and d.triggers.arc==1)
M.event(d,'hit',b,pin.lit)
assert(rec.boost==40 and d.triggers.arc==1 and d.hitsByKind.bumper==3)
d,b,rec=init(3,{gild=true,arc=true})
M.event(d,'hit',b,pin.peg)
assert(rec.boost==10+3+3*11 and not d.triggers.gild)

-- Touch the wall, enter a pump slot, then hit both again. Neither
-- transport can reset the other or count as an extra launch or landing.
local batch={{symbol=6,charge=14}}
d=M.new(batch,0,34,{portal=true,pump=true},{})
local function event(k,ball,i) M.event(d,k,ball,i) end
d.sim:update(1/240,event)
b=d.sim.active[1]
event('hit',b,pin.lit)
local boost=d.records[1].boost
b.x,b.y,b.vx,b.vy=5,80,-75,100
d.sim:update(1/240,event)
assert(b.x==270 and b.y==6 and d.triggers.portal==1)
b.x,b.y,b.vx,b.vy=90,227.9,0,183
d.sim:update(1/240,event)
assert(b.x==90 and b.y==6 and d.triggers.pump==1 and d.total==0)
b.x,b.y,b.vx,b.vy=295,70,75,60
d.sim:update(1/240,event)
assert(b.vx<0 and b.y>70 and d.triggers.portal==1)
b.x,b.y,b.vx,b.vy=210,227.9,0,183
assert(d.sim:update(1/240,event))
assert(d.landed==1 and d.launched==1 and d.records[1].boost==boost)
assert(d.total==math.floor(14*boost/10) and d.records[1].slot==4)

-- No wrap at the edge, no self-buff, additive with inherent multipliers.
d=M.new({},0,123,{relay=true})
for i,slot in ipairs({1,1,1,1,2,3}) do
    b={id=i,data={symbol=i==6 and 6 or 4,charge=10}}
    M.event(d,'spawn',b,i)
    rec=M.event(d,'land',b,slot)
    assert(rec.multiplier==({2.5,2.5,2.5,2.5,4,6})[i])
end
assert(d.bonus[2]==3 and d.bonus[5]==0)
assert(M.new({},0,123,{relay=true}).bonus[2]==0)
print('OK: board reward pools, per-ball returns, charge, arcs, gilding and relay cap')

-- Board effects must use the two actual identities on a marble. A link
-- on its borrowed colour cannot confer a third ability.
local M=require('src.marbles')
local Board=require('src.pegboard')
local F=require('src.fusion')
local pins={}
for i,p in ipairs(Board.pegs) do pins[p.kind]=i end

local function launch(id,alias,rules,gilded)
    local batch={{symbol=id,charge=17,alias=alias}}
    local drop=M.new(batch,0,19,rules,gilded)
    drop.sim:update(1/240,function(...) M.event(drop,...) end)
    return drop,drop.sim.active[1],drop.records[1]
end

for from=1,6 do
    for to=1,6 do
        if from~=to then
            local links=F.new()
            links[from]=to
            local third=to%6+1
            if third==from then third=third%6+1 end
            links[to]=third
            local line={kind='pair',symbols={third,to,from},mask={false,true,true},
                match=to,score=15,fusion=links}
            local batch=M.make(line,nil,{split=true},links)
            assert(#batch==5 and batch[1].symbol==third and batch[1].alias==0)
            assert(batch[2].copy and batch[2].symbol==third and batch[2].col==1)
            assert(batch[3].col==2 and batch[3].symbol==to and batch[3].alias==third)
            assert(batch[4].symbol==from and batch[4].alias==to)
            assert(batch[5].bonus and batch[5].col==2 and batch[5].symbol==to)
            for _,b in ipairs(batch) do assert(b.charge==15) end
            local one=M.make({kind='miss',symbols={third,from,third},score=4},nil,nil,links)
            assert(#one==3 and one[2].symbol==from and one[2].alias==to and one[2].col==2)

            local drop,ball,rec=launch(from,to)
            local function has(id) return from==id or to==id end
            assert(ball.bounce==(has(2) and .61 or .44))
            for j,kind in ipairs({'bumper','lit','peg','peg'}) do
                M.event(drop,'hit',ball,pins[kind])
                local gain=({bumper=5,lit=3,peg=1})[kind]
                if has(1) and j<=3 then gain=gain+1 end
                if has(3) and kind=='bumper' then gain=gain+6 end
                if has(5) and kind=='lit' then gain=gain+4 end
                assert(rec.gain==gain)
            end
            assert(M.multiplier(from,1,to)==(has(4) and 2.5 or 1.5))
            assert(M.multiplier(from,3,to)==(has(6) and 5 or 3))
            assert(M.multiplier(from,5,to)==(has(4) and 2.5 or 1.5))
            M.event(drop,'land',ball,3)
            assert(not next(drop.triggers) and rec.symbol==from and rec.alias==to)
        end
    end
end

-- A mixed match with a natural blue, a red counting as blue and a pure
-- wildcard keeps the red identity, substituting only the pure wildcard.
do
    local links={0,0,0,0,0,4}
    local line={kind='triple',symbols={6,5,4},mask={true,true,true},wild=5,
        match=4,score=50,fusion=links}
    local batch=M.make(line)
    assert(#batch==5 and M.energy(batch)==250 and batch[1].alias==4)
    assert(batch[1].symbol==6 and batch[2].symbol==5 and batch[3].symbol==4)
    assert(batch[4].symbol==6 and batch[4].alias==4 and batch[5].symbol==4)
    links[5]=4
    assert(M.make(line)[5].symbol==5)
end

-- A mixed volley can produce early children while other parents are still
-- on the rail. All original ids, positions and release times must survive.
local items={split=true,pump=true,portal=true,gild=true,tide=true,arc=true,
    relay=true,spring=true,flare=true,frost=true,lantern=true,rainbowrail=true,
    fork=true,nova=true,mirrorboard=true}
local function replay(links,dt,seed)
    local result={lines={},window={{1,1,2},{3,3,5},{4,4,6}}}
    for i,row in ipairs(result.window) do
        result.lines[i]={kind='pair',match=row[1],mask={true,true,false},score=19,
            cells={{row=i,col=1},{row=i,col=2},{row=i,col=3}}}
    end
    local batch=M.make(result,nil,items,links)
    local count=#batch
    assert(count==13 and batch[2].copy and batch[2].alias==links[1])
    local start=seed/311
    local drop=M.new(batch,start,seed,items,{})
    local sim=drop.sim
    local trace,parents={},{}
    local function log(kind,ball,index,rec)
        local id=ball.id
        trace[#trace+1]=table.concat({kind,id,index,sim.tick,rec.boost},'/')
        assert(rec.alias==links[rec.symbol] and rec.symbol==batch[id].symbol)
        if kind=='spawn' then
            assert(id<=count and not rec.child and sim.tick==(id-1)*sim.interval)
            assert(math.abs(ball.x-Board.track(start+sim.tick/240))<1e-6)
            if rec.symbol==2 or rec.alias==2 then assert(ball.bounce==0.61) end
        elseif kind=='fork' then
            assert(rec.child and id>count and rec.parent<=2)
            assert(not parents[rec.parent] and not batch[rec.parent].child)
            parents[rec.parent]=true
            assert(rec.charge==math.ceil(batch[rec.parent].charge/2))
            assert(batch[id].line==batch[rec.parent].line and not rec.copy)
            assert(rec.originX==ball.x and rec.originY==ball.y and ball.y>6)
            assert(#drop.records==#batch and #batch<=count+2)
        elseif kind=='nova' then
            assert(rec.contacts==1 and #rec.novaPins==2)
        elseif kind=='mirror' then
            assert(rec.mirrorSlot==6-index and rec.mirrorPoints>=0)
        end
    end
    local function emit(kind,ball,index)
        local rec=M.event(drop,kind,ball,index,log)
        log(kind,ball,index,rec)
    end
    while not sim:update(dt,emit) do assert(sim.tick<25*240) end
    assert(drop.triggers.split==1 and drop.triggers.fork==2)
    assert(drop.triggers.nova==drop.landed and drop.triggers.mirror==drop.landed)
    assert(drop.triggers.mirrorboard==drop.landed)
    assert(drop.landed==count+2 and drop.launched==drop.landed)
    local total=0
    for i,rec in ipairs(drop.records) do
        assert(not rec.pending and rec.slot and rec.symbol==batch[i].symbol)
        assert(rec.points==math.floor(rec.charge*rec.boost*rec.multiplier/10)+(rec.mirrorPoints or 0))
        total=total+rec.points
        trace[#trace+1]=rec.points
    end
    assert(total==drop.total)
    return table.concat(trace,',')
end
for _,links in ipairs({F.new(),{2,3,4,5,6,1},{6,4,1,6,2,4}}) do
    for _,seed in ipairs({139,571,733,903}) do
        local reference=replay(links,1/60,seed)
        assert(reference==replay(links,2/60,seed) and reference==replay(links,4/60,seed))
    end
end

-- Check exact material bonuses and nearest-neighbour selection independently.
for id=1,2 do
    local drop,ball,rec=launch(id,3-id,{fork=true})
    assert(ball.bounce==0.61)
    for i=1,4 do M.event(drop,'hit',ball,1) end
    assert(rec.boost==17 and drop.triggers.fork==1)
    local child=drop.sim.active[2]
    assert(child.data.charge==9 and child.data.alias==3-id and child.bounce==.61)
    M.event(drop,'hit',child,1)
    assert(drop.records[2].boost==12 and #drop.sim.active==2)
end
for _,id in ipairs({3,5}) do
    local firstPin=1
    for i,p in ipairs(Board.pegs) do if p.kind=='bumper' then firstPin=i break end end
    local origin=Board.pegs[firstPin]
    local distance={}
    for i,p in ipairs(Board.pegs) do
        distance[i]=(p.x-origin.x)^2+(p.y-origin.y)^2
    end
    local gilded={}
    for i,p in ipairs(Board.pegs) do if p.kind=='peg' and i%2==0 then gilded[i]=true end end
    local drop,ball,rec=launch(id,8-id,{nova=true,gild=true,arc=true,frost=true},gilded)
    M.event(drop,'hit',ball,firstPin)
    assert(rec.gain==11 and rec.contacts==1 and rec.hits==3 and #rec.novaPins==2)
    assert(not drop.triggers.gild and not drop.triggers.frost and not drop.triggers.arc)
    local seen,furthest,sum={[firstPin]=true},0,0
    for _,j in ipairs(rec.novaPins) do
        assert(not seen[j] and distance[j]>=furthest)
        local kind=gilded[j] and 'lit' or Board.pegs[j].kind
        sum=sum+({lit=7,bumper=11,peg=1})[kind]
        seen[j],furthest=true,distance[j]
    end
    for j,dist in ipairs(distance) do assert(seen[j] or dist>=furthest) end
    assert(rec.novaGain==sum and rec.boost==21+sum)
    M.event(drop,'hit',ball,2)
    assert(rec.gain==7 and drop.triggers.nova==1 and drop.triggers.arc==1)
end

-- A mirrored pocket reads the lamp, relay and rainbow as they stood before
-- this landing. It must not trigger a second pocket or score twice.
for _,id in ipairs({4,6}) do
    for slot=1,5 do
        local drop,ball,rec=launch(id,10-id,{mirrorboard=true,relay=true,rainbowrail=true})
        local mirror=6-slot
        drop.lamp,drop.rainbow,drop.bonus[mirror]=mirror,0.5,1
        local base=({2.5,1,5,1,2.5})[slot]
        local actual=base+0.5+(slot==mirror and 3 or 0)
        local extra=math.floor(17*(base+3.5)/4)
        M.event(drop,'land',ball,slot)
        M.event(drop,'land',ball,slot)
        assert(rec.multiplier==actual and rec.mirrorPoints==extra)
        assert(drop.total==math.floor(17*actual)+extra and drop.landed==1)
        assert(drop.triggers.mirror==1 and drop.triggers.mirrorboard==1 and drop.triggers.relay==1)
        assert(drop.triggers.rainbowrail==1 and drop.rainbow==1)
    end
end
print('OK: 30 directional colour pairs, mixed launches, fork/nova/reflection items and 1x/2x/4x replay')

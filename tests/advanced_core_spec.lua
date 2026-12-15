-- Compare each unlock against independent, explicitly ordered physical
-- trios, including edited strips with duplicate centre stops.
local C=require('src.cores')
local R=require('src.relics')
local M=require('src.marbles')
local Strips=require('src.strips')
local Run=require('src.voyage')
local function first() return 1 end
local function equal(a,b)
    assert(#a==#b)
    for i,v in ipairs(b) do assert(a[i]==v) end
end

local function check(core,plan,strips,stops)
    local mid,up,down={},{},{}
    local spec=C.layouts[core]
    for i=1,spec.cols do
        local strip,stop=strips[i],stops[i]
        mid[i]=strip[stop]
        up[i]=strip[stop%#strip+1]
        down[i]=strip[(stop-2)%#strip+1]
    end
    local result=C.evaluate(core,mid,plan,1,2,0,strips,stops)
    local rows,columns,levels
    if core=='cross' then
        rows={{up[1],mid[2],down[3]},mid,{down[1],mid[2],up[3]}}
        levels={{1,2,3},{2,2,2},{3,2,1}}
    elseif core=='cascade' then
        local rank=R.evaluate(mid,plan,1,2,0).kind
        rows={mid}
        if rank~='miss' then rows[2]=up end
        if rank=='triple' then rows[3]=down end
        levels={{2,2,2},{1,1,1},{3,3,3}}
    else
        rows={{mid[1],mid[2],mid[3]},{mid[2],mid[3],mid[4]},
            {mid[3],mid[4],mid[1]},{mid[4],mid[1],mid[2]}}
        columns={{1,2,3},{2,3,4},{3,4,1},{4,1,2}}
    end
    assert(#result.lines==#rows and not next(result.doubled))
    local scores,hits,sum,cannons={},{},0,0
    for i=1,spec.rows do scores[i],hits[i]=0,{} end
    local batch=M.make(result,mid,plan.board,plan.fusion)
    for i,trio in ipairs(rows) do
        local line=result.lines[i]
        local want=R.evaluate(trio,plan,1,2,0,i,#rows)
        equal(line.symbols,trio)
        equal(line.mask,want.mask)
        local row=core=='orbit' and 1 or core=='cascade' and levels[i][1] or i
        assert(line.row==row and line.label and line.kind==want.kind and line.score==want.score)
        if line.active.cannon then cannons=cannons+1 end
        for id in pairs(want.active) do assert(line.active[id] and result.active[id]) end
        for k,cell in ipairs(line.cells) do
            local c=columns and columns[i][k] or k
            local r=levels and levels[i][k] or 1
            assert(cell.col==c and cell.row==r)
            if want.mask[k] then hits[r][c]=true end
        end
        scores[row]=scores[row]+want.score
        sum=sum+want.score
        local source,count,id=M.source(line,mid,core,i)
        local seen,n,energy=false,0,0
        for _,ball in ipairs(batch) do
            if ball.line==i then
                assert(line.cells[ball.column])
                local physical=trio[ball.column]
                assert(ball.symbol==physical or (line.wild and ball.symbol==line.match))
                assert(ball.alias==plan.fusion[ball.symbol])
                if line.match then assert(want.mask[ball.column]) else assert(ball.column==2) end
                if ball.symbol==id and ball.column==source then seen=true end
                n,energy=n+1,energy+ball.charge
            end
        end
        assert(seen and n==count and energy==line.score)
    end
    assert(cannons==1 and sum==result.score and sum==M.energy(batch))
    equal(result.rowScores,scores)
    for y=1,spec.rows do
        local mask=spec.rows==3 and result.mask[y] or result.mask
        for x=1,spec.cols do assert(mask[x]==(hits[y][x] or false)) end
    end
    return result
end

local map={0,0,5,0,0,4}
local plan=R.build('dicecup',{'mask','flag','buoy','ticket','chain','ring'},{'cannon','solo'},map)
local edited={{2,2,5,4},{3,4,5},{6,6,1,3,4},{5,1,4,4,5,3,1}}
local n=0
for offset,core in ipairs({'cross','cascade','orbit'}) do
    assert(C.order[C.initial+offset]==core and C.playable==6)
    local width=C.layouts[core].cols
    for k=0,6^width-1 do
        local stops={}
        for i=1,width do stops[i]=1+math.floor(k/6^(i-1))%6 end
        check(core,plan,Strips,stops)
        n=n+1
    end
    for a=1,#edited[1] do
        for b=1,#edited[2] do
            for c=1,#edited[3] do
                check(core,plan,edited,{a,b,c,1+(a+b+c)%#edited[4]})
                n=n+1
            end
        end
    end
end

local base=R.build()
-- A triple on the added top line never recursively opens the bottom.
local strips={{1,6,4},{1,6,4},{2,6,4}}
local result=C.evaluate('cascade',{1,1,2},base,1,0,0,strips,{1,1,1})
assert(#result.lines==2 and result.lines[2].kind=='triple' and result.rowScores[3]==0)
assert(#C.evaluate('cascade',{1,2,3},base,1).lines==1)
assert(#C.evaluate('cascade',{6,4,3},plan,1).lines==3) -- 6→4 and 3→5 wild
assert(#C.evaluate('cascade',{6,4,3},R.build(nil,{},nil,map),1).lines==2)
local four=C.evaluate('orbit',{6,6,6,6},base,1)
assert(four.score==4*R.triples[6] and not next(four.doubled))

-- Use the real release and landing path at the largest new batch size.
local u=Run.new(first,first,true,C.playable)
assert(u:setCore('orbit') and u:choose(1))
u.items={'split','fork'}
u:enter(1)
u.rng=function() return 6 end
assert(u:spin() and u:finish(0,347) and #u.batch==13)
assert(u:updateDrop(40) and #u.batch==15 and u.drop.landed==15)
assert(u.lastWin==u.drop.total and u.score==u.lastWin)
print('OK: '..n..' cross/cascade/orbit outcomes, physical masks, fusion, wildcard, labels, ball sources and charges')

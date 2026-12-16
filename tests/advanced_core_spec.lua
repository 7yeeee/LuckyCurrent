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
    local base=spec.cols*spec.rows
    local expected,charges,owners=base,{},{}
    local visible=spec.rows==3 and {up,mid,down} or {mid}
    for y,row in ipairs(visible) do
        for x,symbol in ipairs(row) do
            local b=batch[(y-1)*spec.cols+x]
            assert(b.col==x and b.row==y and b.symbol==symbol and not b.bonus)
            assert(b.alias==plan.fusion[symbol])
        end
    end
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
        local remaining=want.kind=='triple' and 2 or want.kind=='pair' and 1 or 0
        for k,cell in ipairs(line.cells) do
            local index=(cell.row-1)*spec.cols+cell.col
            if not charges[index] or want.score>charges[index] then
                charges[index],owners[index]=want.score,i
            end
            if remaining>0 and want.mask[k] then
                expected=expected+1
                local b=batch[expected]
                assert(b.bonus and b.line==i and b.charge==want.score)
                assert(b.row==cell.row and b.col==cell.col)
                assert(b.symbol==want.match or b.alias==want.match)
                remaining=remaining-1
            end
        end
        assert(remaining==0)
    end
    for j=1,base do
        assert(batch[j].charge==(charges[j] or 4) and batch[j].line==(owners[j] or 0))
    end
    assert(#batch==expected and cannons==1 and sum==result.score)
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
    assert(C.order[3+offset]==core and C.playable==6)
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

-- A full orbit awards four original balls, four double bonuses and a copy.
local u=Run.new(first,first,true,C.playable)
assert(u:setCore('orbit') and u:choose(1))
u.items={'split','fork'}
u:enter(1)
u.rng=function() return 6 end
assert(u:spin() and u:finish(0,347) and #u.batch==13)
assert(u:updateDrop(40) and #u.batch==15 and u.drop.landed==15)
assert(u.lastWin==u.drop.total and u.score==u.lastWin)
-- The maximum table needs room for all nine cells, three doubles, a
-- first-ball copy and two children, including their individual landings.
local grid=Run.new(first,first,true,C.playable)
assert(grid:setCore('grid') and grid:choose(1))
grid.items={'split','fork'}
grid:enter(1)
for i=1,3 do
    grid.strips[i]={1,1,1}
    grid.modified[i]=true
end
assert(grid:spin() and grid:finish(0,347) and #grid.batch==16)
assert(grid:updateDrop(40) and #grid.batch==18 and grid.drop.landed==18)
assert(grid.batch[2].copy and grid.batch[17].child and grid.batch[18].child)
assert(grid.lastWin==grid.drop.total and grid.score==grid.lastWin)
print('OK: '..n..' cross/cascade/orbit outcomes, physical masks, fusion, wildcard, labels, ball sources and charges')

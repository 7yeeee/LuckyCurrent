-- Stable independent rolls: changing the order of equipped items or
-- revisiting a receipt cannot reroll an effect. Values stay exact in Lua 5.1.
local F=require('src.fusion')
local C={}
local MOD=2147483647
local function mix(n,v) return (n*48271+v)%MOD end
function C.roller(plan,spin,line,id)
    local h=plan.seed or 1
    for i=1,#id do h=mix(h,id:byte(i)) end
    h=mix(h,plan.stage or 1)
    return function(n,scope,draw)
        local x=mix(h,scope=='stage' and 0 or spin)
        x=mix(x,scope and 0 or line)
        x=mix(x,draw or 1)
        -- Decorrelate adjacent draws without overflowing exact integers.
        for _=1,3 do x=(x*(17+x%65521)+7919)%MOD end
        return 1+math.floor(n*x/MOD)
    end
end

-- Always use a real stop. A missing tile, a held column or an unchanged
-- result is a no-op. A successful redirect appears on the actual reels.
function C.redirect(u,row,stops)
    local events={}
    local map=u.plan.fusion
    local function roll(id) return C.roller(u.plan,u.spins,0,id) end
    local function same(a,b) return F.same(map,row[a],row[b]) end
    local function follow(id,to,from,partner)
        if u.locked[to] then return false end
        local candidates={}
        for pos,value in ipairs(u.strips[to]) do
            if partner and F.common(map,value,row[from],row[partner])
                or not partner and F.same(map,value,row[from]) then
                candidates[#candidates+1]=pos
            end
        end
        if #candidates==0 then return false end
        stops[to]=candidates[roll(id)(#candidates,nil,2)]
        row[to]=u.strips[to][stops[to]]
        events[#events+1]={id=id,column=to,symbol=row[to]}
        return true
    end
    local flags=u.plan.reels
    if flags.windmill and roll('windmill')(3)==1 then
        local unique=true
        for i=1,#row-1 do if same(i,#row) then unique=false end end
        if unique then follow('windmill',#row,1) end
    end
    if flags.shuffler and not same(1,2) and not same(1,3) and not same(2,3)
        and roll('shuffler')(2)==1 then
        local start=roll('shuffler')(3,nil,3)
        for k=0,2 do
            local i=(start+k-1)%3+1
            if follow('shuffler',i,i%3+1) or follow('shuffler',i,(i+1)%3+1) then break end
        end
    end
    if flags.horseshoe and roll('horseshoe')(4)==1 and not F.common(map,row[1],row[2],row[3]) then
        for i=1,3 do
            local a,b=i%3+1,(i+1)%3+1
            if same(a,b) and follow('horseshoe',i,a,b) then break end
        end
    end
    return events
end

-- Permanent strip edits share the normal budget accounting and limits.
local function edit(u,id,col,symbol,pos)
    local row=u.strips[col]
    local op=symbol and 'add' or 'remove'
    local replaced
    if symbol and #row>=12 then
        -- A full drum can still benefit from a new module. Protect its
        -- visible stop and prefer spending non-favoured tiles.
        local others,spares={},{}
        for i,v in ipairs(row) do
            if i~=u.stops[col] and v~=symbol then
                local pool=F.has(u.plan.fusion,v,u.favorite) and spares or others
                pool[#pool+1]=i
            end
        end
        local choices=#others>0 and others or spares
        if #choices==0 then return end
        pos=choices[C.roller(u.plan,0,col,id..'Replace')(#choices,nil,u.used+1)]
        op,replaced='replace',row[pos]
    end
    local value=symbol or row[pos]
    u.maxEdits,u.edits=u.maxEdits+1,u.edits+1
    assert(u:edit(col,pos or #row,op,symbol))
    u.changes[#u.changes+1]={source=id,column=col,symbol=value,amount=symbol and 1 or -1,replaced=replaced}
end

function C.prepare(u)
    if u.gear=='parrot' then
        local symbol=C.roller(u.plan,0,0,'parrot')(6)
        for col=1,#u.strips do
            for i=1,u.plan.starterBoost do edit(u,'parrot',col,symbol) end
        end
    end
    local flags=u.plan.reels
    if flags.spyglass then
        local roll=C.roller(u.plan,0,0,'spyglass')
        for j=1,2 do
            local choices={}
            for col,row in ipairs(u.strips) do
                for i,id in ipairs(row) do
                    if #row>3 and not F.has(u.plan.fusion,id,u.favorite) then choices[#choices+1]={col,i} end
                end
            end
            if #choices==0 then break end
            local choice=choices[roll(#choices,nil,j)]
            edit(u,'spyglass',choice[1],nil,choice[2])
        end
    end
    for _,id in ipairs({'barrel','stamp'}) do
        if flags[id] then
            local roll=C.roller(u.plan,0,0,id)
            local columns,partial={},{}
            for col,row in ipairs(u.strips) do
                if #row<=10 then columns[#columns+1]=col
                elseif #row==11 then partial[#partial+1]=col end
            end
            if #columns==0 then columns=partial end
            local col=#columns>0 and columns[roll(#columns)] or roll(#u.strips)
            for j=1,2 do edit(u,id,col,id=='stamp' and u.symbols[col] or roll(6,nil,j+1)) end
        end
    end
    for _=1,u.plan.redSevens do
        local free={}
        for i,row in ipairs(u.strips) do
            if #row<12 then free[#free+1]=i end
        end
        local col=#free>0 and free[u.lootRng(#free)] or u.lootRng(#u.strips)
        edit(u,'chart',col,6)
    end
end
return C

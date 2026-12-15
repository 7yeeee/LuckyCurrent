-- A physical ball keeps its own colour and can acquire one extra identity.
-- A -> B never grants B -> A or extends to a third colour through B.
local F={limit=2,colors={'绿','黄','橙','蓝','紫','红'}}
function F.new() return {0,0,0,0,0,0} end

function F.count(map)
    local used=0
    for _,to in ipairs(map) do if to~=0 then used=used+1 end end
    return used
end
function F.full(map) return F.count(map)>=F.limit end

function F.alias(map,id) return map and map[id] or 0 end

function F.has(map,id,target)
    return id==target or (target~=0 and F.alias(map,id)==target)
end

function F.same(map,a,b)
    if a==b then return true end
    local x,y=F.alias(map,a),F.alias(map,b)
    return x==b or y==a or (x~=0 and x==y)
end

-- Pairwise overlap alone cannot establish a three- or four-of-a-kind.
function F.common(map,a,b,c,d)
    local function shared(color)
        return color~=0 and F.has(map,b,color) and F.has(map,c,color)
            and (not d or F.has(map,d,color))
    end
    return shared(a) or shared(F.alias(map,a))
end

function F.reward(stage,map)
    return (stage==1 or stage==3 or stage==5) and not F.full(map)
end

-- Roll three complete rules with distinct source colours. A passed offer
-- never takes up a slot. Installed rules are permanent for this run.
function F.offers(map,rng)
    if F.full(map) then return {} end
    local sources,offers={},{}
    for from=1,#F.colors do
        if F.alias(map,from)==0 then sources[#sources+1]=from end
    end
    for i=1,3 do
        local from=table.remove(sources,rng(#sources))
        local to=rng(#F.colors-1)
        if to>=from then to=to+1 end
        offers[i]={from=from,to=to}
    end
    return offers
end

function F.install(map,rule)
    if F.full(map) or type(rule)~='table' then return false end
    local from,to=rule.from,rule.to
    if not F.colors[from] or not F.colors[to] or from==to or F.alias(map,from)~=0 then return false end
    map[from]=to
    return true
end

return F

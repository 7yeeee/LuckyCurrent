local R=require('src.relics')
local F=require('src.fusion')

local function line(row,items,modules,map,starter)
    return R.evaluate(row,R.build(starter,items,modules,map),1,1,0)
end
local function value(result,id,op)
    for _,e in ipairs(result.entries) do
        if e.id==id then
            assert(e.op==op and result.active[id],id)
            return e.value
        end
    end
    assert(not result.active[id],id)
end

-- Red keeps its own colour even when matching a diamond. Two aliases can
-- bridge a line without requiring a single three-of-a-kind.
local colors=F.new()
assert(F.install(colors,{from=6,to=4}))
assert(F.install(colors,{from=4,to=2}))
local items={'palette','waxseal','film','macaron','sunmoon','chain'}
local unlinked=line({6,4,2},items)
assert(unlinked.bonus==10+9+28 and unlinked.factor==1)
local linked=line({6,4,2},items,nil,colors)
assert(linked.kind=='pair')
assert(value(linked,'palette','add')==24 and value(linked,'chain','add')==28)
assert(value(linked,'film','add')==9 and not linked.active.waxseal)
assert(value(line({6,2,3},items,nil,colors),'film','add')==12)
assert(value(line({6,4,1},items,nil,colors),'film','add')==12)
assert(value(line({6,4,4},items,nil,colors),'waxseal','factor')==1.5)
assert(value(line({6,6,6},items,nil,colors),'waxseal','factor')==2.5)
assert(value(line({6,3,4},items,nil,colors),'macaron','factor')==2.5)
assert(not line({6,2,4},items,nil,colors).active.macaron)
assert(not line({3,6,2},items).active.sunmoon)
assert(value(line({3,6,2},items,nil,colors),'sunmoon','add')==28)
assert(value(line({5,4,6},{'mask','palette'}),'palette','add')==24)

-- Ordinary add/factor echoes, not wildcard or equipment recursion.
local solo=line({1,3,5},{'mask','cherry'},{'solo','boost'})
assert(value(solo,'solo','add')==8 and not solo.active.boost)
assert(value(line({2,3,4},{'prism'},{'solo'}),'solo','factor')==1.5)
local pair=line({1,3,4},{'cherry','prism'},{'solo','coupler','duet'})
assert(not pair.active.solo and pair.factor==1.5*2*2)
assert(not line({1,3,4},{'ruby','prism'},{'duet'}).active.duet)
assert(not line({1,3,4},{'cherry','bell'},{'coupler'}).active.coupler)
assert(value(line({1,3,4},{'cherry','bell'},{'boost'}),'boost','factor')==1.25)
assert(value(line({3,3,3},{'bell','twin','shell'},{'boost'}),'boost','factor')==2)
assert(value(line({1,2,3},{'bell','cherry','ticket'},{'duet'}),'duet','factor')==2)
local fallback=line({1,2,3},{'ring','arc','mask'},{'safety','pilot'},nil,'sail')
assert(fallback.score==4+15+10)
local wildcard=line({1,2,5},{'ring','arc','mask'},{'safety','pilot'},nil,'sail')
assert(not wildcard.active.safety and value(wildcard,'pilot','factor')==1.5)

-- All six effects in each set have a use even before obtaining a fusion.
local both={'solo','coupler','safety','boost','duet','pilot'}
local hit={}
for a=1,6 do
    for b=1,6 do
        for c=1,6 do
            for _,id in ipairs(items) do
                local test=line({a,b,c},{id,'cherry','bell'},both,nil,'sail')
                for effect in pairs(test.active) do hit[effect]=true end
            end
        end
    end
end
for _,group in ipairs({items,both}) do
    for _,id in ipairs(group) do assert(hit[id],id) end
end
print('OK: spectrum positions, primary and fused colours, six crew synergies and non-recursive equipment')

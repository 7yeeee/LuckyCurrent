-- Every directional fusion, including chains and cycles, is a one-hop
-- alias. Score actual positions and keep the physical reel symbols intact.
local R=require('src.relics')
local Cores=require('src.cores')
local Marbles=require('src.marbles')
local Chance=require('src.chance')
local F=require('src.fusion')

local function evaluate(row,map,items,modules)
    local plan=R.build(nil,items,modules,map)
    return Cores.evaluate('standard',row,plan,1)
end
local function value(result,id)
    for _,entry in ipairs(result.entries) do
        if entry.id==id then return entry.value end
    end
    return 0
end

-- Enumerate the allowed substitutions independently of the line resolver.
-- A tile eligible for both a wildcard and a direct match still counts once.
for from=1,6 do
    for to=1,6 do
        if from~=to then
            local map=F.new()
            assert(F.install(map,{from=from,to=to}))
            for _,mask in ipairs({false,true}) do
                local plan=R.build(nil,mask and {'mask'} or nil,nil,map)
                for k=0,215 do
                    local row={1+k%6,1+math.floor(k/6)%6,1+math.floor(k/36)}
                    local res=R.evaluate(row,plan,1)
                    local best,match=4,nil
                    for target=1,6 do
                        local count=0
                        for _,v in ipairs(row) do
                            local extra=v==from and to
                            if v==target or extra==target or mask and (v==5 or extra==5) then count=count+1 end
                        end
                        local base=count==3 and R.triples[target] or count==2 and 14 or 4
                        if base>=best and base>4 then best,match=base,target end
                    end
                    assert(res.match==match and res.base==best)
                    for pos,v in ipairs(row) do
                        local extra=v==from and to or 0
                        local hit=v==match or extra==match or mask and (v==5 or extra==5)
                        assert(res.mask[pos]==hit)
                    end
                    local balls=Marbles.make(res,row,plan.board,map)
                    local count=best==4 and 3 or best==14 and 4 or 5
                    for i,ball in ipairs(balls) do
                        assert(ball.charge==res.score and ball.alias==map[ball.symbol])
                        if i<=3 then
                            assert(not ball.bonus and ball.symbol==row[i] and ball.col==i)
                        else
                            assert(ball.bonus and res.mask[ball.col])
                            assert(ball.symbol==match or ball.alias==match)
                        end
                    end
                    assert(#balls==count and Marbles.energy(balls)==count*res.score)
                end
            end
        end
    end
end

local map={0,0,0,0,0,4}
local items={'prism','seven','ring','joystick','tiara'}
local triple=evaluate({6,4,4},map,items)
assert(triple.kind=='triple' and triple.match==4 and triple.fusionHit)
assert(triple.base==50 and triple.bonus==33 and triple.factor==6)
assert(table.concat(triple.symbols)=='644' and R.notice(triple):find('蓝色三同'))
assert(evaluate({4,4,4},map,items).bonus==24) -- blue does not become red
local pair=evaluate({6,2,4},map,{'mirror','flag','buoy'})
assert(pair.kind=='pair' and pair.match==4 and pair.mask[1] and pair.mask[3] and not pair.mask[2])
assert(pair.active.mirror and pair.active.buoy and not pair.active.flag)
map[4]=1
assert(pair.fusion[4]==0) -- receipt must retain the previous map
assert(evaluate({6,2,1},map).kind=='miss') -- red to blue to green does not chain

local shared={4,4,0,0,0,4}
local group=evaluate({6,1,2},shared)
assert(group.kind=='triple' and group.match==4 and group.fusionHit)
local quad=Cores.evaluate('quad',{1,2,6,4},R.build(nil,nil,nil,shared),1)
assert(quad.doubled[1] and quad.score==200)
local overlap={2,3,1,0,0,0}
local cycle=Cores.evaluate('quad',{1,2,3,1},R.build(nil,nil,nil,overlap),1)
assert(not cycle.doubled[1] and cycle.kind=='pair' and cycle.score==28)
assert(not F.common(overlap,1,2,3))

-- Sets, presence checks and slot-based effects all use the same identities.
local fruit=evaluate({1,3,6},{2,0,0,0,0,0},{'cone','citrus','lemon','lime','soda','headset'})
assert(not fruit.active.cone and not fruit.active.headset)
assert(value(fruit,'citrus')==4 and value(fruit,'lemon')==6 and value(fruit,'lime')==9 and value(fruit,'soda')==12)
assert(evaluate({1,2,3},{2,0,0,0,0,0},{'cone'}).active.cone)
assert(evaluate({6,3,4},{0,0,0,0,0,1},{'ruby'}).bonus==5)
assert(not evaluate({6,3,4},{0,0,0,0,0,5},{'cartridge'}).active.cartridge)
local star=evaluate({4,2,3},{0,0,0,5,0,0},{'mask','comet','nebula'},{'stardust'})
assert(star.wild==5 and star.kind=='pair' and not star.active.comet)
assert(value(star,'stardust')==6 and value(star,'nebula')==9)
local sides=evaluate({6,4,5},{0,0,0,3,3,3},{'crab','shell','joystick','mirror','twin'})
assert(sides.active.crab and sides.active.joystick and sides.active.mirror and sides.active.twin)
assert(value(sides,'shell')==24)
assert(evaluate({2,6,1},shared,{'mint','rocket','coral'}).active.mint)
assert(evaluate({2,6,1},shared,{'mint','rocket','coral'}).active.rocket)

-- A horseshoe can find a physical stop carrying only an alias of the pair.
-- Existing pairs cannot be broken by a windmill or shuffler reroll.
local successes=0
for seed=1,100 do
    local plan=R.build(nil,nil,{'windmill','shuffler','horseshoe'},{4,0,0,0,0,4})
    plan.seed=seed
    local u={plan=plan,spins=1,locked={},strips={{6,3,3},{4,3,3},{2,1,2}}}
    local row,stops={6,4,2},{1,1,1}
    local events=Chance.redirect(u,row,stops)
    if #events>0 and events[1].id=='horseshoe' then
        assert(row[3]==1 and stops[3]==2 and R.evaluate(row,plan,1).kind=='triple')
        successes=successes+1
    end
    u.locked[3]=true
    assert(#Chance.redirect(u,{6,4,2},{1,1,1})==0)
    u.locked={}
    u.strips={{2,3,3},{4,2,3},{6,1,2}}
    assert(#Chance.redirect(u,{2,4,6},{1,1,1})==0)
end
assert(successes>0)
print('OK: 30 directional aliases, 12960 line/wild outcomes, union counts, positions, redirects and quad')


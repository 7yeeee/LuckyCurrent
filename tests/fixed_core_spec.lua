-- The opening choice fixes both the layout and the six-island difficulty.
local Run=require('src.voyage')
local Cores=require('src.cores')
local function first() return 1 end
local targets={
    quad={110,185,300,430,620,790},
    grid={165,280,440,620,890,1110},
    lock={62,105,170,250,370,480}
}

local marbleGoals={
    quad={1650,3400,6500,11400,20500,34000},
    grid={3200,7000,13100,23500,45000,75000},
    lock={1200,2300,4300,7600,14000,22500}
}

for _,marble in ipairs({false,true}) do
    for core,goals in pairs(targets) do
        local u=Run.new(first,first,marble,3)
        assert(not u:setCore('unknown'))
        assert(u:setCore(core) and u:choose(1))
        local layout=Cores.layouts[core]
        assert(u:edit(1,1,'add',1))
        local custom=table.concat(u.strips[1])
        for stage,base in ipairs(goals) do
            assert(u.phase=='ready' and u.stage==stage and u.score==0)
            assert(u.core==core and u.layout==layout and not u:setCore('standard'))
            assert(u.target==(marble and marbleGoals[core][stage] or base))
            assert(#u.symbols==layout.cols and #u.strips==layout.cols and #u.stops==layout.cols)
            assert(table.concat(u.strips[1])==custom)
            assert(#u.items==stage-1 and #u.modules==math.floor((stage-1)/2))
            if stage>1 then assert(u.edits==u.maxEdits and u.used==0) end
            u.target=1
            assert(u:spin() and not u:setCore('standard') and u:finish(0,stage))
            if marble then
                assert(u.phase=='drop' and not u:setCore('standard') and u:updateDrop(25))
            end
            if stage<6 then
                assert(u.phase=='reward' and not u:setCore('standard'))
                local total=u:total()
                assert(u:pick(1))
                if stage==2 or stage==4 then
                    assert(u.phase=='dock' and not u:setCore('standard') and u:pick(3))
                elseif marble and stage<5 then
                    assert(u.phase=='fusion' and not u:setCore('standard') and u:pick(2))
                end
                assert(u.stage==stage+1 and u.phase=='ready' and u:total()==total)
            end
        end
        assert(u.phase=='won' and #u.history==6 and not u:setCore('standard'))
        u:reset()
        assert(u.phase=='outfit' and u.core=='standard' and not u.selected)
        assert(#u.strips==3 and #u.strips[1]==6 and u:setCore(core))
    end
end
print('OK: three fixed cores in both rulesets, six targets each, two docks and reset')

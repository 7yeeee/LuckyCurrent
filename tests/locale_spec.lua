-- Only test storage is used. Settings must not modify a live run or the
-- other two preferences when the language changes.
return function(storage,check)
    local L=require('src.locale')
    local R=require('src.relics')
    local C=require('src.cores')
    local M=require('src.marbles')
    local cards=require('src.english_cards')
    assert(not L.en())
    local failed={read=function() return 'invalid' end,write=function() return false end}
    assert(not L.toggle(failed) and L.en())
    L.load(failed)
    assert(not L.en())
    assert(L.toggle(storage) and L.en())
    L.load(storage)
    assert(L.en())
    local n=0
    for _,group in ipairs(R.groups) do check(L.group(group)) end
    for id in pairs(cards) do assert(R.info[id],id) end
    for _,pool in ipairs({C.info,R.info}) do
        for id,v in pairs(pool) do
            n=n+1
            local name=L.name(v)
            check(name)
            assert(#name>0 and name~=v.name,id)
            for _,marble in ipairs({false,true}) do
                for i=1,2 do
                    local text=M.description({marble=marble},v,i)
                    assert(type(text)=='string' and #text>0,id)
                    check(text)
                end
            end
            if v.kind=='item' then
                assert(L.note('复刻'..v.name)=='Copy '..name)
                assert(L.note('独奏·'..v.name)=='Solo '..name)
            end
        end
    end
    assert(n==136)
    assert(L.name(R.info.diver)=='Trio Lens')
    for i=1,6 do
        check(L.ball(i)); check(L.color(i)); check(L.rule(i)); check(L.island(i))
        check(L.note('指向'..M.types[i].name))
    end
    assert(L.note('第3轮 铃铛+1')=='Reel 3 Bell+1')
    assert(L.note('点名红七')=='Parrot Red 7')
    assert(L.note('助推')=='Boost')
    assert(L.note('鹦鹉 · 红七-1 星星+1')=='Parrot · Red 7-1 Star+1')
    assert(L.toggle(storage) and not L.en())
    L.load(storage)
    assert(not L.en() and L.island(1)=='樱桃街')
end

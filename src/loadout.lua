-- Read-only compendium for the current voyage.
local P=require('src.pixel')
local R=require('src.relics')
local t,b=P.text,P.box
local ink,white,gold,mint,dim='10182c','fff8da','ffdc50','79efd2','a9cbd1'
local Cores=require('src.cores')
local Marbles=require('src.marbles')
local M={coreTab=#R.groups+1}
function M.build()
    local icons=require('src.gear_icons').build()
    for id,icon in pairs(require('src.core_icons').build()) do icons[id]=icon end
    return icons
end

local function inside(x,y,l,u,w,h)
    return x>=l and y>=u and x<l+w and y<u+h
end

local function tabs(a)
    local equipment=a.book==0 or a.book==M.coreTab or R.groups[a.book].kind=='module'
    local list=equipment and {M.coreTab,0} or {}
    for i,group in ipairs(R.groups) do
        if (group.kind=='module')==equipment then list[#list+1]=i end
    end
    return list,math.floor(530/#list),equipment
end

function M.hit(a,x,y)
    if inside(x,y,168,26,144,26) then return 'tab1' end
    if inside(x,y,328,26,144,26) then return 'tab0' end
    local list,step=tabs(a)
    for pos,i in ipairs(list) do
        if inside(x,y,58+step*(pos-1),59,step-6,25) then return 'tab'..i end
    end
    if inside(x,y,548,27,30,26) then return 'close' end
    if not inside(x,y,48,18,544,319) then return 'outside' end
end

local function entry(a,x,y,id,icons,owned)
    local info=R.info[id]
    b(owned and gold or '466678',x,y,251,65,5)
    b(owned and '27474d' or '10253a',x+2,y+2,247,61,4)
    b('243950',x+7,y+7,51,51,5)
    P.blit(icons[id],x+33,y+32,info.group and 1.8 or 1.15)
    t(info.name,x+150,y+14,info.color,1,ink,true)
    t(Marbles.description(a.game,info,1),x+150,y+33,white)
    t(Marbles.description(a.game,info,2),x+150,y+49,white)
    if id==a.game.trial then
        b(mint,x+6,y+45,53,16,3)
        t('试用中',x+32,y+53,ink,1,nil,true)
    elseif owned then P.spark(gold,x+239,y+11,4) end
end

-- The left column contains the starting machines. The right column shows
-- the next three rewards, in the same order as the permanent unlocks.
local function coreGallery(a,icons)
    local u=a.game
    local unlocked=u.unlocked or Cores.initial
    for i=1,Cores.playable do
        local id=Cores.order[i]
        local info=Cores.info[id]
        local x,y=64+261*math.floor((i-1)/3),94+70*((i-1)%3)
        local installed=u.core==id
        local locked=i>unlocked
        local tint=installed and gold or locked and 'b1c2da' or info.color
        local status=installed and '已装入' or locked and ('通关 '..(i-Cores.initial)..' 次解锁')
            or i<=Cores.initial and '初始机芯' or '已解锁'
        b(installed and gold or locked and '394d67' or '547386',x,y,251,65,5)
        b(installed and '27474d' or locked and '151e34' or '10253a',x+2,y+2,247,61,4)
        b(locked and '202c44' or '243950',x+7,y+7,51,51,5)
        P.blit(icons[id],x+33,y+32,1.15,0,locked and 'a0aec4' or 'ffffff')
        if locked then
            -- Keep the reward visible behind a small brass lock.
            b(ink,x+40,y+38,14,15,4)
            b(gold,x+42,y+40,10,10,3)
            b(ink,x+44,y+42,6,7,1)
            b(ink,x+38,y+46,18,14,3)
            b(gold,x+40,y+48,14,10,2)
            P.rect('fff4ac',x+42,y+48,10,1)
            P.disc(ink,x+47,y+52,1)
            P.rect(ink,x+46,y+53,2,3)
        elseif installed then
            P.spark(white,x+55,y+10,4)
        end
        t(info.name,x+102,y+14,tint,1,ink,true)
        b(installed and gold or locked and '28344b' or '153b50',x+145,y+5,98,18,3)
        t(status,x+194,y+14,installed and ink or locked and 'ffd794' or mint)
        for n=1,2 do
            t(Marbles.description(u,info,n),x+154,y+17+n*16,locked and 'b0bfd3' or white)
        end
    end
    local note=unlocked<Cores.playable and '每次通关六岛解锁一枚' or '重新开局可更换机芯'
    t('已解锁 '..unlocked..' / '..Cores.playable..'   ·   '..note..'   ·   开局选定后本局固定',320,316,white)
end

function M.gallery(a,icons,frame)
    frame(48,18,544,319)
    local list,step,equipment=tabs(a)
    for i,label in ipairs({'道具  '..(#R.list+#R.board), '机芯与装备  '..(Cores.playable+#R.gear+#R.modules)}) do
        local x=168+(i-1)*160
        local active=(i==2)==equipment
        b(active and gold or '10263c',x,26,144,26,4)
        t(label,x+72,39,active and ink or white,1,nil,true)
    end
    b('ba3841',548,27,30,26,4)
    t('×',563,39,white,2,ink)
    for pos,i in ipairs(list) do
        local group=R.groups[i]
        local color=group and group.color or gold
        local x=58+(pos-1)*step
        local active=a.book==i
        b(active and color or a.hover=='tab'..i and '426477' or '112739',x,59,step-6,25,3)
        t(group and group.name or i==M.coreTab and '机芯' or '起始装备',x+(step-6)/2,71,active and ink or color,1,nil,active)
    end
    if a.book==M.coreTab then
        coreGallery(a,icons)
    elseif a.book==0 then
        for i,id in ipairs(R.gear) do
            entry(a,64+261*((i-1)%2),94+70*math.floor((i-1)/2),id,icons,a.game.gear==id)
        end
        t('开局随机抽出 3 件，选择 1 件  ·  第 2、4 关后各选一件船坞装备',320,315,white)
    else
        for i,id in ipairs(R.groups[a.book].ids) do
            entry(a,64+261*((i-1)%2),94+70*math.floor((i-1)/2),id,icons,a.game:has(id))
        end
        local source=equipment and '第 2、4 关后各三选一' or '关中补给与过关奖励'
        if R.groups[a.book].kind=='board' then source='道具第 3 张或本关试用' end
        t(source..'   ·   金框表示已拥有   ·   ← → 切换类别',320,316,dim)
    end
end

return M

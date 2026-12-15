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

function M.gallery(a,icons,frame)
    frame(48,18,544,319)
    local list,step,equipment=tabs(a)
    for i,label in ipairs({'道具  '..(#R.list+#R.board), '机芯与装备  '..(#Cores.order+#R.gear+#R.modules)}) do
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
        for i,id in ipairs(Cores.order) do
            local x,y=64+261*((i-1)%2),94+104*math.floor((i-1)/2)
            local info=Cores.info[id]
            local installed=id~='standard' and a.game.core==id
            b(installed and gold or '547386',x,y,251,96,5)
            b('10253a',x+2,y+2,247,92,4)
            P.blit(icons[id],x+38,y+47,1.55)
            t(info.name,x+156,y+18,info.color,1,ink,true)
            t(Marbles.description(a.game,info,1),x+156,y+39,white)
            t(Marbles.description(a.game,info,2),x+156,y+55,white)
            t(installed and '已装入' or id=='standard' and '仅供对照' or Cores.board(id),x+156,y+76,installed and gold or dim)
        end
        t('开局三选一  ·  本局机芯固定，重新开局时可更换',320,314,white)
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

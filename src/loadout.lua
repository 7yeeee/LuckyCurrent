-- Read-only compendium for the current voyage.
local P=require('src.pixel')
local R=require('src.relics')
local L=require('src.locale')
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
    -- Five-letter item tabs need 30 pixels plus the bold selection stroke.
    -- Use the same geometry for drawing and hit testing.
    local step=math.floor(530/#list)
    local gap=L.en() and not equipment and 2 or 6
    return list,step,equipment,step-gap
end

function M.hit(a,x,y)
    if inside(x,y,168,26,144,26) then return 'tab1' end
    if inside(x,y,328,26,144,26) then return 'tab0' end
    local list,step,_,width=tabs(a)
    for pos,i in ipairs(list) do
        if inside(x,y,58+step*(pos-1),59,width,25) then return 'tab'..i end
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
    t(L.name(info),x+150,y+14,info.color,1,ink,true,164)
    for n=1,2 do
        t(Marbles.description(a.game,info,n),x+150,y+17+n*16,white,1,nil,nil,176)
    end
    if id==a.game.trial then
        b(mint,x+6,y+45,53,16,3)
        t(L('试用中','Trial'),x+32,y+53,ink,1,nil,true)
    elseif owned then P.spark(gold,x+239,y+11,4) end
end

-- The standard reels are fitted before the first win. Show them beside
-- the unlock hint without counting them as a seventh selectable core.
local function standardFooter(icons)
    local width=L.en() and 216 or 152
    local title=L('已装入  ','Installed  ')..L.name(Cores.info.standard)..L('',' (3 reels)')
    b(gold,64,304,width,25,4)
    b('27474d',65,305,width-2,23,3)
    P.blit(icons.standard,79,316,.55)
    t(title,77+width/2,316,gold,1,ink,true,width-34)
    local hint=L('首次打通六关解锁四轴机芯，之后每次解锁一枚',
        'Clear all 6 stages for Quad, then 1 per win')
    t(hint,324+width/2,316,white,1,nil,nil,504-width)
end

-- Unlock order runs down the left column, then down the right.
local function coreGallery(a,icons)
    local u=a.game
    local unlocked=u.unlocked or 0
    for i=1,Cores.playable do
        local id=Cores.order[i]
        local info=Cores.info[id]
        local x,y=64+261*math.floor((i-1)/3),94+70*((i-1)%3)
        local locked=i>unlocked
        local installed=not locked and u.core==id
        local tint=installed and gold or locked and 'b1c2da' or info.color
        local status=installed and L('已装入','Installed') or L('已解锁','Unlocked')
        if locked then
            local wins=Cores.unlockAt[id]
            status=wins==1 and L('首通解锁','First win')
                or L('通关 '..wins..' 次解锁',wins..' wins total')
        end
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
        t(L.name(info),x+102,y+14,tint,1,ink,true,78)
        b(installed and gold or locked and '28344b' or '153b50',x+145,y+5,98,18,3)
        t(status,x+194,y+14,installed and ink or locked and 'ffd794' or mint,1,nil,nil,92)
        for n=1,2 do
            t(Marbles.description(u,info,n),x+154,y+17+n*16,locked and 'b0bfd3' or white,1,nil,nil,176)
        end
    end
    if unlocked==0 then return standardFooter(icons) end
    local note=unlocked<Cores.playable and L('每次打通六关解锁一枚','Clear all 6 stages to unlock a core')
        or L('重新开局可更换机芯','Start a new run to switch cores')
    local count=L('已解锁 ','Unlocked ')..unlocked..' / '..Cores.playable
    t(count..'   ·   '..note..'   ·   '..L('开局选定后本局固定','One core per run'),320,316,white,1,nil,nil,518)
end

function M.gallery(a,icons,frame)
    frame(48,18,544,319)
    local list,step,equipment,width=tabs(a)
    local labels={L('道具','Items')..'  '..(#R.list+#R.board),
        L('机芯与装备','Cores & Gear')..'  '..(Cores.playable+#R.gear+#R.modules)}
    for i,label in ipairs(labels) do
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
        local label=group and L.group(group) or i==M.coreTab and L('机芯','Cores') or L.group('起始装备')
        b(active and color or a.hover=='tab'..i and '426477' or '112739',x,59,width,25,3)
        t(label,x+width/2,71,active and ink or color,1,nil,active,width-3)
    end
    if a.book==M.coreTab then
        coreGallery(a,icons)
    elseif a.book==0 then
        for i,id in ipairs(R.gear) do
            entry(a,64+261*((i-1)%2),94+70*math.floor((i-1)/2),id,icons,a.game.gear==id)
        end
        t(L('开局随机抽出 3 件，选择 1 件  ·  第 2、4 关后各选一件进阶装备',
            'Pick 1 of 3 random starters  ·  Choose pro gear after stages 2 and 4'),320,315,white,1,nil,nil,518)
    else
        for i,id in ipairs(R.groups[a.book].ids) do
            entry(a,64+261*((i-1)%2),94+70*math.floor((i-1)/2),id,icons,a.game:has(id))
        end
        local source=equipment and L('第 2、4 关后各三选一','Pick 1 of 3 after stages 2 and 4')
            or L('关中补给与过关奖励','Supplies and stage rewards')
        if R.groups[a.book].kind=='board' then
            source=L('道具第 3 张或本关试用','Third item card or stage trial')
        end
        local guide=L('金框表示已拥有   ·   ← → 切换类别','Gold border = owned   ·   ← → Switch groups')
        t(source..'   ·   '..guide,320,316,dim,1,nil,nil,518)
    end
end

return M

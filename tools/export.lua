-- Export a standalone offline reference using the actual rendered sprites.
local C=require('src.catalog')
local P=require('src.pixel')
local Cores=require('src.cores')
local M=require('src.marbles')
local F=require('src.fusion')
local kind={board='弹珠道具',ball='弹珠',fusion='弹珠融合',core='机芯',starter='起始装备',module='船坞装备',item='图案道具'}
local op={launch='出球',wall='传送',field='力场',contact='触碰',pocket='落槽',impact='碰撞',spring='弹性',slot='落槽',machine='机台结构',starter='开局规则',setup='机制',reel='转轮机制',echo='复合加成',wild='百搭',add='加分',factor='倍率',alias='单向融合'}
local source={board='弹珠模式道具第 3 张，或融合满额后限本关试用',ball='每次停轮后',fusion='偶数关补给或奇数关过关后，每局最多 2 次',core='初始可选，整局固定',starter='开局从 6 件中随机抽 3 件，选 1 件',module='第 2、4 关选完道具后三选一',item='前五关过关后，弹珠模式另有奇数关补给'}
local function escape(s)
    return (s:gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('"','&quot;'))
end
return function(icons,folder)
    local html=assert(love.filesystem.read('tools/catalog.html'))
    local rows={}
    local origin={standard='基础盘面，仅供对照'}
    for i=Cores.initial+1,Cores.playable do
        origin[Cores.order[i]]='六岛通关 '..(i-Cores.initial)..' 次后永久解锁'
    end
    local balls,fusions,definitions={},{},{}
    local ops={'impact','spring','impact','slot','impact','slot'}
    local targets={'前三次碰撞','弹跳','弹力鼓','两端槽','金钉','中央槽'}
    local orbs=require('src.pin_table').art.orbs
    for i,info in ipairs(M.types) do
        local id='marble_'..i
        balls[i]=id
        definitions[id]={kind='ball',name=info.name..'球',color=info.color,target=targets[i],
            op=ops[i],lines={info.rule,F.colors[i]..'色球可额外算作其他五色中的一种'},icon=orbs.large[i]}
    end
    -- List each direction separately, using the exact split tint from play.
    for from,src in ipairs(M.types) do
        for to,dest in ipairs(M.types) do
            if from~=to then
                local id='fusion_'..from..'_'..to
                fusions[#fusions+1]=id
                definitions[id]={kind='fusion',name=F.colors[from]..'色也算'..F.colors[to]..'色',
                    color=dest.color,target=dest.name,op='alias',
                    lines={src.name..'球也算'..dest.name..'球，保留原色和能力。',
                        '额外获得'..dest.name..'球属性（'..dest.rule..'）'},
                    icon=orbs.fusedLarge[from][to]}
            end
        end
    end
    for _,pool in ipairs({balls,fusions,Cores.order,C.gear,C.modules,C.list,C.board}) do
        for _,id in ipairs(pool) do
            local card=C.info[id] or Cores.info[id] or definitions[id]
            local group=card.kind=='ball' and '基础弹珠' or card.kind=='fusion' and '定向融合' or card.kind=='core' and Cores.board(id) or card.group and C.groups[card.group].name or '开局'
            local icon=card.icon or icons[id]
            local w,h=icon:getDimensions()
            local _,data=P.canvas(w,h,function() P.blit(icon,w/2,h/2) end)
            local png=data:encode('png')
            local encoded=love.data.encode('string','base64',png)
            rows[#rows+1]=([[
<article data-kind="%s" data-group="%s" data-target="%s" data-op="%s" style="--accent:#%s">
<div class="icon"><img alt="" width="48" height="48" src="data:image/png;base64,%s"></div>
<div class="identity"><small>%s · %s</small><h2>%s</h2><code>%s</code></div>
<div class="rules">%s<br>%s</div>
<div class="tags"><span>%s</span><span>%s</span></div><div class="source">%s</div>
</article>]]):format(kind[card.kind],group,card.target,op[card.op],card.color,encoded,
                kind[card.kind],group,escape(card.name),escape(id),escape(card.lines[1]),
                escape(card.lines[2]),card.target,op[card.op],origin[id] or source[card.kind])
        end
    end
    html=html:gsub('<!%-%-ROWS%-%->',function() return table.concat(rows,'\n') end)
    local file=assert(io.open((folder or '.')..'/LuckyTide-catalog.html','wb'))
    assert(file:write(html))
    assert(file:close())
    print('OK: exported '..#rows..' entries')
end

-- Export a standalone offline reference using the actual rendered sprites.
local C=require('src.catalog')
local P=require('src.pixel')
local Cores=require('src.cores')
local M=require('src.marbles')
local F=require('src.fusion')
local kind={board='弹珠道具',ball='弹珠',fusion='弹珠融合',core='机芯',starter='起始装备',module='进阶装备',item='图案道具'}
local op={launch='出球',wall='传送',field='力场',contact='触碰',pocket='落槽',impact='碰撞',spring='弹性',slot='落槽',machine='机台结构',starter='开局规则',setup='机制',reel='转轮机制',echo='复合加成',wild='百搭',add='加分',factor='倍率',alias='单向融合'}
local source={board='弹珠模式道具第 3 张，或融合满额后限本关试用',ball='每次停轮后',fusion='偶数关补给或奇数关过关后，每局最多 2 次',starter='开局从 6 件中随机抽 3 件，选 1 件',module='第 2、4 关选完道具后三选一',item='前五关过关后，弹珠模式另有奇数关补给'}
local kinds={board='Pinball Items',ball='Balls',fusion='Fusions',core='Cores',starter='Starter Gear',module='Pro Gear',item='Reel Items'}
local opsEN={launch='Launch',wall='Warp',field='Field',contact='Contact',pocket='Bin',impact='Hit',spring='Bounce',slot='Bin',machine='Layout',starter='Start',setup='Mechanic',reel='Reels',echo='Combo bonus',wild='Wild',add='Bonus',factor='Multiplier',alias='One-way fusion'}
local sources={
    board='Third item in Pinball or a Trial when Fusion is full',ball='After each spin',
    fusion='Even stage supply or odd stage clear, twice per run',
    starter='Pick 1 of 3 from a pool of 6',module='Pick 1 of 3 after the item on Stages 2 and 4',
    item='Clear Stages 1–5 or claim an odd stage supply in Pinball'
}
local targetsEN={
    ['上半场']='Upper half',['下半场']='Lower half',['侧墙']='Walls',['全部槽']='All bins',['出球']='Launch',
    ['单色球']='Single-color balls',['同槽']='Same bin',['图案']='Symbols',['图案道具']='Reel items',['基础分']='Base score',
    ['弹力鼓']='Bumpers',['改造']='Edits',['方位']='Position',['星星']='Star',['本转图案']='Spin symbols',
    ['每条线']='Each line',['相邻槽']='Adjacent bins',['碰撞']='Hits',['第 2、4 槽']='Bins 2 and 4',['组合']='Sets',
    ['落槽']='Bin',['落点槽']='Launch bin',['落袋']='Landing',['融合球']='Fused balls',['装备']='Gear',
    ['计分线']='Lines',['起始装备']='Starter gear',['转次']='Spins',['转轮']='Reels',['道具']='Items',
    ['金钉']='Gold pegs',['银钉']='Silver pegs',['锁定']='Lock',['随机槽']='Random bin',['首撞']='First hit',
    ['前三次碰撞']='First 3 hits',['弹跳']='Bounce',['两端槽']='Edge bins',['中央槽']='Center bin'
}
local function escape(s)
    return (s:gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('"','&quot;'))
end
local function label(zh,en,tag,cls)
    tag=tag or 'span'
    return ('<%s class="%s" data-en="%s">%s</%s>'):format(tag,cls or '',escape(assert(en,zh)),escape(zh),tag)
end
-- The three diagrams use the same no-gear rolls as the Standard cabinet.
local function launches()
    local plan=require('src.relics').build()
    local examples={}
    for _,row in ipairs({{1,4,3},{1,4,1},{6,6,6}}) do
        local result=Cores.evaluate('standard',row,plan,1)
        local batch=M.make(result,row)
        local output={}
        for i,ball in ipairs(batch) do output[i]=ball.symbol end
        examples[#examples+1]=('["%s",[%s],[%s],%d]'):format(
            result.kind,table.concat(row,','),table.concat(output,','),batch[1].charge)
    end
    return table.concat(examples,',')
end
return function(icons,folder)
    -- A private locale keeps export independent of the player's settings.
    local en=assert(love.filesystem.load('src/locale.lua'))()
    en.load({read=function() return 'en' end})
    local html=assert(love.filesystem.read('tools/catalog.html'))
    local rows={}
    local origin={standard='首次打通六关前自动装入'}
    local originEN={standard='Used until your first full clear'}
    for i=1,Cores.playable do
        local wins=Cores.unlockAt[Cores.order[i]]
        origin[Cores.order[i]]='累计通关 '..wins..' 次后永久解锁'
        originEN[Cores.order[i]]='Permanent after '..wins..' full '..(wins==1 and 'clear' or 'clears')
    end
    local balls,fusions,definitions={},{},{}
    local ops={'impact','spring','impact','slot','impact','slot'}
    local targets={'前三次碰撞','弹跳','弹力鼓','两端槽','金钉','中央槽'}
    local orbs=require('src.pin_table').art.orbs
    for i,info in ipairs(M.types) do
        local id='marble_'..i
        balls[i]=id
        definitions[id]={kind='ball',name=info.name..'球',color=info.color,target=targets[i],
            english={en.ball(i)..' Ball',en.rule(i),en.color(i)..' can also count as one of the other five colors.'},
            op=ops[i],lines={info.rule,F.colors[i]..'色球可额外算作其他五色中的一种'},icon=orbs.large[i]}
    end
    -- List each direction separately, using the exact split tint from play.
    for from,src in ipairs(M.types) do
        for to,dest in ipairs(M.types) do
            if from~=to then
                local id='fusion_'..from..'_'..to
                fusions[#fusions+1]=id
                definitions[id]={kind='fusion',name=F.colors[from]..'色也算'..F.colors[to]..'色',
                    color=dest.color,target=dest.name,op='alias',targetEN=en.ball(to),
                    english={en.color(from)..' → '..en.color(to),
                        en.ball(from)..' also counts as '..en.ball(to)..' and keeps its color and ability.',
                        'Also gains the '..en.ball(to)..' effect ('..en.rule(to)..')'},
                    lines={src.name..'球也算'..dest.name..'球，保留原色和能力。',
                        '额外获得'..dest.name..'球属性（'..dest.rule..'）'},
                    icon=orbs.fusedLarge[from][to]}
            end
        end
    end
    for _,pool in ipairs({balls,fusions,Cores.order,C.gear,C.modules,C.list,C.board}) do
        for _,id in ipairs(pool) do
            local card=C.info[id] or Cores.info[id] or definitions[id]
            local k=card.kind
            local layout=Cores.layouts[id]
            local size=layout and layout.cols..'×'..layout.rows
            local group=k=='ball' and '基础弹珠' or k=='fusion' and '定向融合' or size or card.group and C.groups[card.group].name or '开局'
            local groupEN=k=='ball' and 'Base Balls' or k=='fusion' and 'One-way Fusion' or size or card.group and en.group(group) or 'Start'
            local text=card.english or {en.name(card),en.description({},card,1),en.description({},card,2)}
            local icon=card.icon or icons[id]
            local w,h=icon:getDimensions()
            local _,data=P.canvas(w,h,function() P.blit(icon,w/2,h/2) end)
            local png=data:encode('png')
            local encoded=love.data.encode('string','base64',png)
            rows[#rows+1]=([[
<article data-kind="%s" data-group="%s" data-target="%s" data-op="%s" style="--accent:#%s">
<div class="icon"><img alt="" width="48" height="48" src="data:image/png;base64,%s"></div>
<div class="identity"><small>%s · %s</small>%s<code>%s</code></div>
<div class="rules">%s<br>%s</div>
<div class="tags">%s%s</div>%s
</article>]]):format(kind[k],group,card.target,op[card.op],card.color,encoded,
                label(kind[k],kinds[k],'span','kind'),label(group,groupEN,'span','group'),
                label(card.name,text[1],'h2'),escape(id),label(card.lines[1],text[2]),label(card.lines[2],text[3]),
                label(card.target,card.targetEN or targetsEN[card.target],'span','target'),label(op[card.op],opsEN[card.op],'span','op'),
                label(origin[id] or source[k],originEN[id] or sources[k],'div','source'))
        end
    end
    html=html:gsub('/%*LAUNCHES%*/',launches)
    html=html:gsub('<!%-%-ROWS%-%->',function() return table.concat(rows,'\n') end)
    local file=assert(io.open((folder or '.')..'/RellAndRoll-catalog.html','wb'))
    assert(file:write(html))
    assert(file:close())
    print('OK: exported '..#rows..' entries')
end

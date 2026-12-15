-- Every path is read in play order, so a positional item and a launched
-- ball both refer to the same cell even across the end of a reel bank.
local Strips=require('src.strips')
local Relics=require('src.relics')
local Fusion=require('src.fusion')
-- Standard is the internal reference layout, never a playable unlock.
local C={order={'quad','grid','lock','cross','cascade','orbit','standard'},initial=3,playable=6}
C.info={
    quad={name='四轴机芯',color='61f4ca',target='转轮',
        lines={'加装第 4 轮，左右各算三枚','同一行四枚相同，行分翻倍'}},
    grid={name='三层机芯',color='d5a0ff',target='计分线',
        lines={'上中下三行同时计分','上下行取转轮相邻格'}},
    lock={name='锁轮机芯',color='ffb06a',target='锁定',
        lines={'中排对子自动保留两列','下一转只换其余列'}},
    cross={name='交叉机芯',color='ff8196',target='计分线',
        lines={'中行和两条斜线计分','中心格参与全部三线'}},
    cascade={name='追潮机芯',color='64deff',target='计分线',
        lines={'中行对子加算上行','中行三同加算上下行'}},
    orbit={name='环轨机芯',color='ffe064',target='转轮',
        lines={'四轮首尾相连算四线','每轮起算连续三枚'}},
    standard={name='标准三轮',color='a1cbdc',target='转轮',
        lines={'单行三轮，保留原版关卡','中排三枚组成一条线'}}
}
for _,info in pairs(C.info) do
    info.kind,info.op='core','machine'
end

-- One layout and one set of targets for all six islands.
C.layouts={
    standard={cols=3,rows=1,targets={56,94,150,215,315,400}},
    quad={cols=4,rows=1,targets={110,185,300,430,620,790}},
    grid={cols=3,rows=3,targets={165,280,440,620,890,1110}},
    lock={cols=3,rows=1,lock=true,targets={62,105,170,250,370,480}},
    cross={cols=3,rows=3,targets={165,280,440,620,890,1110}},
    cascade={cols=3,rows=3,targets={82,145,230,330,490,640}},
    orbit={cols=4,rows=1,targets={220,370,590,840,1190,1500}}
}

-- Physical cells are immutable. A receipt groups ordinary horizontal
-- windows by row, and gives each diagonal its own subtotal.
local function path(label,row,cols,rows)
    local p={label=label,row=row,cells={}}
    for i=1,3 do
        p.cells[i]={col=cols and cols[i] or i,row=rows and rows[i] or row}
    end
    return p
end
local upper,middle,lower=path('上行',1),path('中行',2),path('下行',3)
local paths={
    quad={path('左',1),path('右',1,{2,3,4})},
    grid={upper,middle,lower},
    cross={path('下斜',1,nil,{1,2,3}),middle,path('上斜',3,nil,{3,2,1})},
    cascade={middle,upper,lower},
    orbit={path('123',1),path('234',1,{2,3,4}),path('341',1,{3,4,1}),path('412',1,{4,1,2})}
}

function C.board(core)
    local spec=C.layouts[core]
    local count=core=='cascade' and '1~3' or paths[core] and #paths[core] or 1
    return spec.cols..'×'..spec.rows..'  '..count..'线'..(spec.lock and '  自动锁轮' or '')
end

local function readLine(p,spec,symbols,strips,stops)
    local trio={}
    for i,cell in ipairs(p.cells) do
        local col=cell.col
        local strip=strips and strips[col] or Strips[col]
        local stop=stops and stops[col] or Strips.index(col,symbols[col])
        local offset=spec.rows==3 and 2-cell.row or 0
        trio[i]=strip[(stop-1+offset)%#strip+1]
    end
    return trio
end

local cascadeCount={miss=1,pair=2,triple=3}
function C.evaluate(core,symbols,plan,spin,used,remaining,strips,stops)
    local spec=C.layouts[core]
    local routes=paths[core]
    if not routes then
        local line=Relics.evaluate(symbols,plan,spin,used,remaining)
        line.symbols={unpack(symbols)}
        return line
    end
    local total={lines={},active={},kind='miss',score=0,mask={},rowScores={},doubled={}}
    for row=1,spec.rows do
        total.rowScores[row]=0
        local hits={}
        for col=1,spec.cols do hits[col]=false end
        if spec.rows==1 then total.mask=hits else total.mask[row]=hits end
    end
    local count=#routes
    if core=='cascade' then
        -- Probe only the centre. The pure resolver includes wildcards and
        -- fusion. Real equipment rolls must use the final active line count.
        local trio=readLine(middle,spec,symbols,strips,stops)
        count=cascadeCount[Relics.evaluate(trio,plan,spin,used,remaining).kind]
    end
    for index=1,count do
        local p=routes[index]
        local trio=readLine(p,spec,symbols,strips,stops)
        local line=Relics.evaluate(trio,plan,spin,used,remaining,index,count)
        line.label,line.row,line.symbols=p.label,p.row,trio
        if core~='quad' and core~='grid' then line.cells=p.cells end
        total.lines[index]=line
        if line.kind=='triple' or total.kind=='miss' then total.kind=line.kind end
        for id in pairs(line.active) do total.active[id]=true end
        for i,cell in ipairs(p.cells) do
            local hits=spec.rows==3 and total.mask[cell.row] or total.mask
            hits[cell.col]=hits[cell.col] or line.mask[i]
        end
        total.rowScores[p.row]=total.rowScores[p.row]+line.score
        total.score=total.score+line.score
    end
    -- The four-of-a-kind multiplier belongs only to the two-window quad.
    if core=='quad' and Fusion.common(plan.fusion,symbols[1],symbols[2],symbols[3],symbols[4]) then
        total.doubled[1]=true
        total.score=total.score*2
        total.rowScores[1]=total.score
    end
    return total
end
return C

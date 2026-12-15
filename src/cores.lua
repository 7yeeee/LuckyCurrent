-- A core changes the physical machine. Effects still consume one three-tile
-- line at a time, so positional items and wildcards have unambiguous inputs.
local Strips=require('src.strips')
local Relics=require('src.relics')
local Fusion=require('src.fusion')
-- The last entry is a reference layout in the compendium only.
local C={order={'quad','grid','lock','standard'}}
C.info={
    quad={name='四轴机芯',color='61f4ca',target='转轮',
        lines={'加装第 4 轮，左右各算三枚','同一行四枚相同，行分翻倍'}},
    grid={name='三层机芯',color='d5a0ff',target='计分线',
        lines={'上中下三行同时计分','上下行取转轮相邻格'}},
    lock={name='锁轮机芯',color='ffb06a',target='锁定',
        lines={'中排对子自动保留两列','下一转只换其余列'}},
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
    lock={cols=3,rows=1,lock=true,targets={62,105,170,250,370,480}}
}

function C.board(core)
    local spec=C.layouts[core]
    return spec.cols..'×'..spec.rows..'  '..((spec.cols-2)*spec.rows)..'线'..(spec.lock and '  自动锁轮' or '')
end

function C.evaluate(core,symbols,plan,spin,used,remaining,strips,stops)
    local spec=C.layouts[core]
    if spec.cols==3 and spec.rows==1 then
        local line=Relics.evaluate(symbols,plan,spin,used,remaining)
        line.symbols={unpack(symbols)}
        return line
    end
    local total={lines={},active={},kind='miss',score=0,mask={},rowScores={},doubled={}}
    local names={'上行','中行','下行'}
    for y=1,spec.rows do
        local row={}
        local dir=spec.rows==3 and 2-y or 0
        for i,v in ipairs(symbols) do
            local strip=strips and strips[i] or Strips[i]
            local stop=stops and stops[i] or Strips.index(i,v)
            row[i]=strip[(stop-1+dir)%#strip+1]
        end
        local hits={}
        local score=0
        for x=1,spec.cols-2 do
            local trio={row[x],row[x+1],row[x+2]}
            local line=Relics.evaluate(trio,plan,spin,used,remaining,#total.lines+1,(spec.cols-2)*spec.rows)
            line.label=spec.rows==3 and names[y] or (x==1 and '左' or '右')
            line.row,line.symbols=y,trio
            total.lines[#total.lines+1]=line
            if line.kind=='triple' or total.kind=='miss' then total.kind=line.kind end
            for id in pairs(line.active) do total.active[id]=true end
            for j=1,3 do hits[x+j-1]=hits[x+j-1] or line.mask[j] end
            score=score+line.score
        end
        -- A four-of-a-kind needs one colour shared by all four physical
        -- tiles. A wildcard only applies within its own three-tile line.
        if spec.cols==4 and Fusion.common(plan.fusion,row[1],row[2],row[3],row[4]) then
            total.doubled[y]=true
            score=score*2
        end
        if spec.rows==3 then total.mask[y]=hits else total.mask=hits end
        total.rowScores[y]=score
        total.score=total.score+score
    end
    return total
end
return C

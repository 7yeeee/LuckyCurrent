-- A positive step brings the tile above the payline into the centre.
-- Use indices, not symbol IDs, to distinguish duplicated tiles.
local L=require('src.locale')
local S={
    {1, 5, 6, 2, 4, 3},
    {6, 3, 4, 1, 2, 5},
    {4, 1, 3, 5, 6, 2},
    {2, 6, 1, 4, 5, 3}
}

function S.index(i,symbol)
    for j,id in ipairs(S[i]) do
        if id==symbol then return j end
    end
    error("invalid reel symbol")
end

function S.next(i,symbol,direction)
    local row=S[i]
    return row[(S.index(i,symbol)-1+direction)%#row+1]
end

-- Build the next immutable strip and adjust the current stop together.
function S.preview(row,stop,slot,op,symbol)
    if not row or not row[slot] then return nil,L('请选择转轮上的一格','Choose a reel slot') end
    local copy={unpack(row)}
    if op=='add' or op=='replace' then
        if type(symbol)~='number' or symbol<1 or symbol>6 or symbol%1~=0 then
            return nil,L('请选择要增加的图案','Choose a symbol to add')
        end
        if op=='replace' then
            copy[slot]=symbol
            return {strip=copy,stop=stop}
        end
        if #row>=12 then return nil,L('每轮最多 12 格','Maximum 12 slots per reel') end
        table.insert(copy,slot+1,symbol)
        if slot<stop then stop=stop+1 end
    elseif op=='remove' then
        if #row<=3 then return nil,L('每轮至少保留 3 格','Keep at least 3 slots per reel') end
        table.remove(copy,slot)
        if slot<stop then stop=stop-1 end
        if stop>#copy then stop=1 end
    else return nil,L('请选择增加或移除','Choose add or remove') end
    return {strip=copy,stop=stop}
end

return S

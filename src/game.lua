-- A single payline. All multipliers include the stake.
local Game = {}
Game.__index = Game

Game.bets = {1, 2, 5, 10, 20}
-- Cherry, lemon, bell, diamond, star, red seven.
Game.payouts = {5, 7, 10, 15, 20, 30}
Game.pairPayout = 2

function Game.evaluate(symbols)
    local a, b, c = symbols[1], symbols[2], symbols[3]
    if a == b and b == c then
        return Game.payouts[a], {true, true, true}
    end
    if a == b or a == c or b == c then
        return Game.pairPayout, {a == b or a == c, b == a or b == c, c == a or c == b}
    end
    return 0, {false, false, false}
end

function Game.new(rng)
    local self = setmetatable({rng = rng or love.math.random}, Game)
    self:reset()
    return self
end

function Game:reset()
    if self.spinning then return false end
    self.spinning = false
    self.balance = 100
    self.bet = Game.bets[3]
    self.round = 0
    self.lastBet, self.lastWin, self.lastMultiplier = 0, 0, 0
    self.symbols = {1, 6, 4}
    return true
end

function Game:canSpin()
    return not self.spinning and self.balance >= self.bet
end

function Game:changeBet(delta)
    if self.spinning or self.balance == 0 then return false end
    local index, highest = 1, 1
    for i, amount in ipairs(Game.bets) do
        if amount == self.bet then index = i end
        if amount <= self.balance then highest = i end
    end
    local nextBet = Game.bets[math.max(1, math.min(highest, index + delta))]
    if not nextBet or nextBet == self.bet then return false end
    self.bet = nextBet
    return true
end

function Game:spin()
    if not self:canSpin() then return nil end
    local n = #Game.payouts
    local a, b, c = self.rng(n), self.rng(n), self.rng(n)
    self.pending = {a, b, c}
    self.spinning = true
    self.balance = self.balance - self.bet
    self.round = self.round + 1
    self.lastBet, self.lastWin, self.lastMultiplier = self.bet, 0, 0
    -- The reels can animate their copy without changing the pending result.
    return {a, b, c}
end

function Game:finish()
    if not self.spinning then return false end
    self.symbols, self.pending = self.pending, nil
    self.spinning = false
    self.lastMultiplier = Game.evaluate(self.symbols)
    self.lastWin = self.lastBet * self.lastMultiplier
    self.balance = self.balance + self.lastWin

    -- Lower the stake only after the payout. At zero keep the last stake.
    if self.balance > 0 and self.balance < self.bet then
        self:changeBet(-1)
    end
    return true
end

return Game

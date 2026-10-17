function makeTurn ()
  local card1 = table.remove (Players[1].cards)
  local card2 = table.remove (Players[2].cards)
  if card1 and card2 then
    table.insert (WarCards, 1, card1)
    table.insert (WarCards, math.random (1, 2), card2)
    local winCard, index = getHigherCard (card1, card2)
    if winCard then
      table.insert (Statistics, 1, Turn .. '  Player ' .. index .. ' get ' .. #WarCards .. ' cards: ' .. card1.name .. ' vs ' .. card2.name)

      for iCard = #WarCards, 1, -1 do
        table.insert (Players[index].cards, 1, table.remove (WarCards))
      end
    elseif (#Players[1].cards > 0) and (#Players[2].cards > 0) then
    -- start war
      table.insert (Statistics, 1, Turn .. '  War: ' .. card1.name .. ' vs ' .. card2.name)
      table.insert (WarCards, table.remove (Players[1].cards))
      table.insert (WarCards, table.remove (Players[2].cards))
    else
      local index = 2
      if #Players[1].cards == 0 then index = 1 end
      table.insert (Statistics, 1, Turn .. '  Player ' .. index .. ' has no cards for this war.')
--      GameOver = true
    end
    Turn = Turn + 1
  elseif GameOver then
    GameOver = false
    newGame ()
  else
    local index = 2
    if #Players[1].cards > #Players[2].cards then index = 1 end
    table.insert (Statistics, 1, Turn .. '  Player ' .. index .. ' wins the game!')
    GameOver = true
  end
end

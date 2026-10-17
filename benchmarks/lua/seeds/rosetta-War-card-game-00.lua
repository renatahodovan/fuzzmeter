function newGame ()
  -- new deck
  local deck = {}
  for iSuit = 1, #CardSuits do
    for iRank = 1, #CardRanks do
      local card = {
        iSuit = iSuit,
        iRank = iRank,
        suit = CardSuits[iSuit],
        rank = iRank,
        name = CardRanks[iRank] .. CardSuits[iSuit]
      }
      local i = math.random (#deck + 1)
      table.insert (deck, i, card)
    end
  end

  -- new deal
  Players = {
    {index = 1, cards = {}},
    {index = 2, cards = {}},
  }
  for i = 1, #deck/#Players do
    for iPlayer = 1, #Players do
      table.insert (Players[iPlayer].cards, table.remove(deck))
    end
  end
  WarCards = {}
  Turn = 1
  Statistics = {}
end

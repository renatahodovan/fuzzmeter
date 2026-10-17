function getHigherCard (cardA, cardB)
  if cardA.rank > cardB.rank then
    return cardA, 1
  elseif cardA.rank < cardB.rank then
    return cardB, 2
  else
    return nil
  end
end

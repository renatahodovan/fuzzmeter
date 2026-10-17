function rng()
    state = (214013 * state + 2531011) % two31
    return bit32.rshift(state, 16)
end
function initdeck()
    for i, r in ipairs(rank) do
        for j, s in ipairs(suit) do
            table.insert(deck, r .. s)
        end
    end
end

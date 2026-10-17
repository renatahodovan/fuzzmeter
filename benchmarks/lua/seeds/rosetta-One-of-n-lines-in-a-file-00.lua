math.randomseed(os.time())
local n = 10
local trials = 1000000
function one(n)
    local chosen = 1
    for i = 1, n do
        if math.random() < 1/i then
            chosen = i
        end
    end

    return chosen
end
local results = {}

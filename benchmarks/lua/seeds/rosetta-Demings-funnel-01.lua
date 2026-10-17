local dys = {
    0.136, 0.717, 0.459, -0.225, 1.392, 0.385, 0.121, -0.395, 0.49, -0.682,
    -0.065, 0.242, -0.288, 0.658, 0.459, 0.0, 0.426, 0.205, -0.765, -2.188,
    -0.742, -0.01, 0.089, 0.208, 0.585, 0.633, -0.444, -0.351, -1.087, 0.199,
    0.701, 0.096, -0.025, -0.868, 1.051, 0.157, 0.216, 0.162, 0.249, -0.007,
    0.009, 0.508, -0.79, 0.723, 0.881, -0.508, 0.393, -0.226, 0.71, 0.038,
    -0.217, 0.831, 0.48, 0.407, 0.447, -0.295, 1.126, 0.38, 0.549, -0.445,
    -0.046, 0.428, -0.074, 0.217, -0.822, 0.491, 1.347, -0.141, 1.23, -0.044,
    0.079, 0.219, 0.698, 0.275, 0.056, 0.031, 0.421, 0.064, 0.721, 0.104,
    -0.729, 0.65, -1.103, 0.154, -1.72, 0.051, -0.385, 0.477, 1.537, -0.901,
    0.939, -0.411, 0.341, -0.411, 0.106, 0.224, -0.947, -1.424, -0.542, -1.032
}
local function funnel(dxs, rule)
    local x = 0  -- Initial state (e.g., current position or error)
    local rxs = {}  -- Table to store resulting positions
    for i, dx in ipairs(dxs) do
        rxs[i] = x + dx  -- Observed value = current state + displacement
        x = rule(x, dx)  -- Update internal state using the provided rule
    end
    return rxs
end
local function stddev(xs)
    local m = moses.mean(xs)  -- Compute mean of the input list
    -- Map each element to squared deviation from mean, sum them, divide by count, then
    -- sqrt
    return math.sqrt(moses.sum(moses.map(xs, function (x)
        return (x - m) ^ 2
    end))/(#xs))
end

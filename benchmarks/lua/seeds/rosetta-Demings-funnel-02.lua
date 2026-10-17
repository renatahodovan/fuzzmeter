local function experiment(label, rule)
    local rxs, rys = funnel(dxs, rule), funnel(dys, rule)
    print(label)
    print("Mean of (x, y): "..string.format("%.8f, %.8f", moses.mean(rxs), moses.mean(rys)))
    print("Standard derivation of (x, y): "..string.format("%.8f, %.8f", stddev(rxs), stddev(rys)))
end

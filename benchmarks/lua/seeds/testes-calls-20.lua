assert(assert(load("return XX + ...", nil, nil, {XX = 13}))(4) == 17)
XX = nil

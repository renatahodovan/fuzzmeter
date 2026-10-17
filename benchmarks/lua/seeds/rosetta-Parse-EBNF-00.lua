local EBNFParser = {}
EBNFParser.__index = EBNFParser
function EBNFParser:new()
    local self = setmetatable({}, EBNFParser)
    self.src = ""
    self.ch = ""
    self.sdx = 1  -- Lua uses 1-based indexing
    self.token = nil
    self.err = false
    self.idents = {}
    self.ididx = {}
    self.productions = {}
    self.extras = {}
    self.results = {"pass", "fail"}
    return self
end
function EBNFParser:btoi(b)
    return b and 1 or 0
end
function EBNFParser:invalid(msg)
    self.err = true
    print(msg)
    self.sdx = #self.src + 1  -- set to eof
    return -1
end

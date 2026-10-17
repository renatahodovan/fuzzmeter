assert(_ENV == _G)
local dummy
local _ENV = (function (...) return ... end)(_G, dummy)   -- {

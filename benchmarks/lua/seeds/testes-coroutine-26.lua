assert(not pcall(co))   -- coroutine should be dead
_G.ctx = nil

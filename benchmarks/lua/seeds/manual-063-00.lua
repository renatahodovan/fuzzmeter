x = string.gsub("hello world", "(%w+)", "%1 %1")
x = string.gsub("hello world", "%w+", "%0 %0", 1)
x = string.gsub("hello world from Lua", "(%w+)%s*(%w+)", "%2 %1")

local function Read(handler) -- NR, line, comment, option, parameters
	local line = handler:read"l"
	if line==nil or line=="" or line:sub(1,1)=="#" or line:find"^;?%s*$"
	then
		return line,nil,nil,true
	end
	local comment, option, param = line:match"^(;?)%s*(%S*)%s*(.*)$"
	comment = comment==";"
	if not comment then
		param = param=="" and true or tonumber(param) or param
	end
	return line, option, param, comment
end
local function LoadConfig(H)
	local options = {}
	for line, option, param, comment in Read,H do
		if not comment and option then
			options[option] = param
		end
	end
	H:close()
	return options
end

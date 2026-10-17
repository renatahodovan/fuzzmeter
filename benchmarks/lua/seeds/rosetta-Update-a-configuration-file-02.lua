	local OUT = io.open(fileS, "w+")
	local saved = {} -- for appending after
		if option then
			local val = options[option]
			saved[option] = true
			if val~=param then
				line = MakeLine(option,val)
			end
		end

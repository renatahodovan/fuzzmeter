local function MakeLine(k,v)
	return v==false and "; " .. k
		or v==true and k
		or v and k .. " " .. v
end

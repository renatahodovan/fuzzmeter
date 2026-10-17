local function mpq_for(buf, op, n)
	for i=0,n-1 do
		op(buf[i])
	end
end

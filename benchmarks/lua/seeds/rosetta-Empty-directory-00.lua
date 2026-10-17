function isemptydir(directory)
	return #scandir(directory) == 0
end

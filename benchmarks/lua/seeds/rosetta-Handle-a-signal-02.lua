while loop do
	int = int+1
	print(int)
	posix.time.nanosleep{tv_sec=0,tv_nsec=500*1000*1000}
end

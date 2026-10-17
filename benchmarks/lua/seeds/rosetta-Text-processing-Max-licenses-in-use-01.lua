    if dispensed and n_out >= max_out then
       if n_out > max_out then
            max_out = n_out
            occurr_dates = {}
       end
       occurr_dates[#occurr_dates+1] = string.match( line, "@ ([%d+%p]+)" )
    end

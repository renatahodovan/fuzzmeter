function add_up (its, max, excl)

   local sack_items = {}
   local sack = {}
   local this_weight = 0
   local this_value  = 0

   for i = 1,#its do
      it = its[i]

      -- is same table?
      --    lua has no continue keyword
      if it == excl then goto continue end

      -- unpack into vars
      local name,wt,val,q,wv = table.unpack(it)
      local count  = 0
      local w      = 0
      for j = 1, q do
        local t_wt = wt +this_weight
        if t_wt < max then
           this_value  = this_value + val
           this_weight = t_wt
           count = count + 1
        end
      end

      if this_weight >= max then break end

      if count > 0 then
        _s = {name, count}
        table.insert (sack, _s)
      end

      ::continue::  --skip item, continue
   end  -- for items

   -- go through chosen sack
   -- make sack of items
      for s = 1,#sack do
        local s_item  = sack[s]
        local s_name,s_count = table.unpack(s_item)

           for j = 1,#its do
           local it = its[j]
           local iname = it[1]
           if iname == s_name then
              it[4] = s_count
              table.insert(sack_items, it)
           end -- if
        end -- for j
     end -- for sack

      -- update best
      if this_value > best_value then
        best_value = this_value
        best_weight = this_weight
        best_sack = sack_items
      end
end  -- function add_up

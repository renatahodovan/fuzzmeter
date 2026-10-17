local function superd( d ) -- return the super-d numbers
   local n, found, dds = 0, {}, string.rep( tostring( d ), d )
   while # found < 10 do
      local dnd = { 1 }
      for i = 1, d do bnmul( dnd, n ) end
      bnmul( dnd, d )
      if string.find( str( dnd ), dds, 1, true ) then
         table.insert( found, n )
      end
      n = n + 1
   end
   return found
end

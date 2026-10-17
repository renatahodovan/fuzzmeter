local function bnmul( a, b ) -- multiply the base 1000000 number in a by b
   local c, r = 0, {}        -- the most significant digits are in a[ # a ]
   for _, d in ipairs( a ) do
      local h = c + d * b
      table.insert( r, h % 10000000 )
      c = math.floor(  h / 10000000 )
   end
   if c > 0 then table.insert( r, c ) end
   for i, d in ipairs( r ) do a[ i ] = d end
end
local function str( bn ) -- convert the base 1000000 number in bn to a string
   local s = tostring( bn[ # bn ] ) -- no need to 0 pad the most significant digits
   for i = # bn - 1, 1, -1 do       -- less significant digits must be 0-padded
      local h = tostring( bn[ i ] )
      s = s .. string.sub( "0000000", 1, ( 7 - # h ) ) .. h
   end
   return s
end

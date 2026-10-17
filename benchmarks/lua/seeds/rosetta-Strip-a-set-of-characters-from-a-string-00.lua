function stripchars(str, chrs)
  local s = str:gsub("["..chrs:gsub("%W","%%%1").."]", '')
  return s
end
print( stripchars( "She was a soul stripper. She took my heart!", "aei" ) )
print( stripchars( "She was a soul stripper. She took my heart!", "a-z" ) )

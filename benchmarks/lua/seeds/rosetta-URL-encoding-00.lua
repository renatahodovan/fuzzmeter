function encodeChar(chr)
  return string.format("%%%X",string.byte(chr))
end
function encodeString(str)
  local output, t = string.gsub(str,"[^%w]",encodeChar)
  return output
end
print(encodeString("http://foo bar/"))

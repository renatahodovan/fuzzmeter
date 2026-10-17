str = ""
str = ''
str = [[]]
if str == "" then
  print "The string is empty"
end
if str ~= "" then
  print "The string is not empty"
end
if string.len(str) == 0 then
  print "The library function says the string is empty."
end
if str:len() == 0 then
  print "The method call says the string is empty."
end
if #str == 0 then
  print "The unary operator says the string is empty."
end

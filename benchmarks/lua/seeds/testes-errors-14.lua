s = "\nfunction foo ()\n  local "
for j = 1,200 do
  s = s.."a"..j..", "
end
s = s.."b\n"

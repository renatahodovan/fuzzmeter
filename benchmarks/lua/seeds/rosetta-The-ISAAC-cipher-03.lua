function vigenere(msg,m)
  local msgLength = #msg;
  local destination = {};
  for i = 1,msgLength do
    destination[i] = string.char( caesar(m, msg:byte(i,i), getRandomChar(), 95, 32) );
  end
  return table.concat(destination);
end

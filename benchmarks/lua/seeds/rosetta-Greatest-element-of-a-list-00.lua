while new_val do
  values[#values+1] = new_val
  new_val = io.read"*n"
end

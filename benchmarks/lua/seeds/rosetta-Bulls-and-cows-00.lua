function createNewNumber ()
   math.randomseed(os.time())
   local numbers = {1, 2, 3, 4, 5, 6, 7, 8, 9}
   local tNumb = {} -- list of numbers
   for i = 1, 4 do
      table.insert(tNumb, math.random(#tNumb+1), table.remove(numbers, math.random(#numbers)))
   end
   return tNumb
end
TNumber = createNewNumber ()
print ('(right number: ' .. table.concat (TNumber) .. ')')

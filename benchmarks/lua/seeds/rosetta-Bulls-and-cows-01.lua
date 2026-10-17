function isValueInList (value, list)
   for i, v in ipairs (list) do
      if v == value then return true end
   end
   return false
end

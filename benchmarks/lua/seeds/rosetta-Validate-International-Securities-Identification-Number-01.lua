function checkISIN (isin)
 return isin:match(isinPattern) and luhn(Isin2CCN(isin)) or false
end

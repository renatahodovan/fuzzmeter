items =  {
   {"map",                 9,  150,  1},
   {"compass",          13,   35,    1},
   {"water",           153,  200,  2},
   {"sandwich",            50,   60,    2},
   {"glucose",          15,   60,    2},
   {"tin",               68,   45,   3},
   {"banana",           27,   60,    3},
   {"apple",            39,   40,    3},
   {"cheese",           23,   30,    1},
   {"beer",              52,   10,   3},
   {"suntan cream",        11,   70,    1},
   {"camera",           32,   30,    1},
   {"t-shirt",          24,   15,    2},
   {"trousers",            48,   10,    2},
   {"umbrella",            73,   40,    1},
   {"waterproof trousers",    42,   70,    1},
   {"waterproof overclothes", 43,   75,    1},
   {"note-case",        22,   80,  1},
   {"sunglasses",        7,   20,  1},
   {"towel",            18,   12,    2},
   {"socks",             4,   50,    1},
   {"book",              30,   10,   2},
}
function print_as_sack(its)
   if its == nil then return end

   -- format columns
   -- [20                  |8     |8     |8     ]
   local head_fmt = "%-20s\t%-8s\t%-8s\t%-8s"
   local data_fmt = "%-20s\t%-8d\t%-8d\t%-8d"

   local head_table =
      string.format(head_fmt, "item", "weight", "value", "quantity")

   io.write(head_table, "\n")
   line = string.rep("-" , 64)
   io.write(line, "\n")

   for n=1,#its do
      it = its[n]
      local name,wt,val,q = table.unpack(it)

      local fmt_table =
    string.format(data_fmt, name, wt, val, q)
      io.write(fmt_table, "\n")
   end
   io.write(line, "\n")
end
function append_wv (its)

   for index, it in pairs(its) do
      local name,wt,val,q = table.unpack(it)
      wv  =  val / wt
      it[#it+1] = wv -- append
   end
end

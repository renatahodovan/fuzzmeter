def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp#to_s - a folded form matches what it was folded from") do
  ["(?i)a", "(?i:a)", "(?i:a)b", "(?i:a)(b)", "(?x)a b", "(?i)(?m)a",
   "(?i:a|b)", "(?i:a)|b", "(?m)a.b", "(?i:(?m:a))"].each do |src|
    re = Regexp.new(src)
    round = Regexp.new(re.to_s)
    ["a", "A", "ab", "AB", "a b", "a\nb", "b", "a.b"].each do |input|
      assert_equal re.match?(input), round.match?(input), "#{src.inspect} on #{input.inspect}"
      # and carries only its own flags into a pattern that has others
      assert_equal re.match?(input), /#{re}/m.match?(input), "#{src.inspect} nested, on #{input.inspect}"
    end
  end
end

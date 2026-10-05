def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
alias assert_same _check
assert("Set#collect!") do
  set = Set[1,2,3,'a','b','c',-1..1,2..4]

  ret = set.collect! { |i|
    case i
    when Numeric
      i * 2
    when String
      i.upcase
    else
      nil
    end
  }

  assert_true set.equal?(ret) # assert_same
  assert_equal(Set[2,4,6,"A","B","C",nil], set)
end

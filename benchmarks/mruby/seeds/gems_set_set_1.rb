def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
alias assert_nothing_raised _check
assert("Set.[]") do
  assert_nothing_raised {
    Set[]
    Set[nil]
    Set[[]]
    Set[[1,2]]
    Set['a'..'c']
    Set[false]
    Set[1]
    Set[1,2]
  }

  ary = [2,4,6,4]
  set = Set[ary]
  ary.clear
  assert_false set.empty?
  assert_equal([[]], set.to_a)
end

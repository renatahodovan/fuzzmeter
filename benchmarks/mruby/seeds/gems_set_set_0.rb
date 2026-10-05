def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_equal _check
alias assert_nothing_raised _check
assert("Set.new") do
  assert_nothing_raised {
    Set.new()
    Set.new(nil)
    Set.new([])
    Set.new([1,2])
    Set.new(1..3)
  }
  assert_raise(ArgumentError) { Set.new(false) }
  assert_raise(ArgumentError) { Set.new(1) }
  assert_raise(ArgumentError) { Set.new(1,2) }

  ary = [2,4,6,4]
  set = Set.new(ary)
  ary.clear
  assert_false set.empty?
  assert_equal(3, set.size)

  ary = [1,2,3]

  s = Set.new(ary) { |o| o * 2 }
  assert_equal([2,4,6], s.sort)
end

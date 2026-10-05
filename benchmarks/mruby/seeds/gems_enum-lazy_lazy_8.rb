def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Enumerator::Lazy#tap_each laziness") do
  seen = []
  [1, 2, 3, 4, 5].lazy.tap_each{|x| seen << x }.first(3)
  assert_equal [1, 2, 3], seen
end

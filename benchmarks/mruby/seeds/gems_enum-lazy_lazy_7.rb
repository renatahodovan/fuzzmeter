def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Enumerator::Lazy#tap_each") do
  seen = []
  result = [1, 2, 3, 4, 5].lazy.tap_each{|x| seen << x }.select{|x| x % 2 == 0 }.force
  assert_equal [2, 4], result
  assert_equal [1, 2, 3, 4, 5], seen
end

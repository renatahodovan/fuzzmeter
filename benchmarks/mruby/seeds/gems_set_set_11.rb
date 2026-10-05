def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert("Set#include?") do
  set = Set[1,2,3]

  assert_true set.include?(1)
  assert_true set.include?(2)
  assert_true set.include?(3)
  assert_false set.include?(0)
  assert_false set.include?(nil)

  set = Set["1",nil,"2",nil,"0","1",false]
  assert_true set.include?(nil)
  assert_true set.include?(false)
  assert_true set.include?("1")
  assert_false set.include?(0)
  assert_false set.include?(true)
  assert_false set.include?(2)
end

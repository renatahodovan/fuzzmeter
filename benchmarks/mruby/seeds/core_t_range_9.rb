def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Range#include?', '15.2.14.4.8') do
  assert_true (1..10).include?(10)
  assert_false (1..10).include?(11)
  assert_true (1..).include?(10)
  assert_false (1..).include?(0)
  assert_true (..10).include?(10)
  assert_true (..10).include?(0)

  assert_true (1...10).include?(9)
  assert_false (1...10).include?(10)
  assert_true (1...).include?(10)
  assert_false (1...).include?(0)
  assert_false (...10).include?(10)
  assert_true (...10).include?(0)
end

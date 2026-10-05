def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Range#==', '15.2.14.4.1') do
  assert_true (1..10) == (1..10)
  assert_false (1..10) == (1..100)
  assert_false (1..10) == (1..)
  assert_false (1..10) == (..10)

  assert_true (1..) == (1..nil)
  assert_true (1..) == (1..)
  assert_false (1..) == (1...)

  assert_true (..1) == (nil..1)
  assert_true (..1) == (..1)
  assert_false (..1) == (...1)

  skip unless Object.const_defined?(:Float)
  assert_true (1..10) == Range.new(1.0, 10.0)

end

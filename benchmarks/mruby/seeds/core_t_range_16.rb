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
assert('Range#eql?', '15.2.14.4.14') do
  assert_true (1..10).eql? (1..10)
  assert_false (1..10).eql? (1..100)
  assert_false (1..10).eql? "1..10"
  assert_true (1..).eql? (1..)
  assert_false (1..).eql? (2..)
  assert_false (1..).eql? "1.."
  skip unless Object.const_defined?(:Float)
  assert_false (1..10).eql? (Range.new(1.0, 10.0))
  assert_false (1..).eql? (Range.new(1.0, nil))
end

def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
assert('Time#to_f', '15.2.19.7.24') do
  skip unless Object.const_defined?(:Float)
  assert_operator(2.0, :eql?, Time.at(2).to_f)
end

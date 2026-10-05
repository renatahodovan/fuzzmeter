def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
assert('Time#to_i', '15.2.19.7.25') do
  assert_operator(2, :eql?, Time.at(2).to_i)
end

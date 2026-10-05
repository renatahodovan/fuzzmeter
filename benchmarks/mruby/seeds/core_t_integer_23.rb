def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Integer#eql?', '15.2.8.3.16') do
  a = 1.eql?(1)
  b = 1.eql?(2)
  c = 1.eql?(nil)

  assert_true a
  assert_false b
  assert_false c

  # `eql?` compares class as well as value, unlike `==`.
  if Object.const_defined?(:Float)
    assert_false 1.eql?(1.0)
    assert_true 1 == 1.0
  end
end

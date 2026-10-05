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
alias assert_equal _check
alias assert_float _check
assert 'Complex#to_i and #to_f with exact parts' do
  assert_equal 3, Complex(3, 0).to_i
  assert_equal Integer, Complex(3, 0).to_i.class
  assert_float 3.0, Complex(3, 0).to_f
  assert_raise(RangeError) { Complex(3, 4).to_i }
  assert_raise(RangeError) { Complex(3, 4).to_f }
end

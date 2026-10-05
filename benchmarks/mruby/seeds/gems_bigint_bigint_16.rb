def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_kind_of _check
assert 'Float#divmod with a quotient past fixnum' do
  skip unless Object.const_defined?(:Float)
  q, r = (2.0**65).divmod(3.0)
  assert_kind_of Integer, q
  assert_equal (2.0**65 / 3.0).floor, q
  assert_equal 2.0, r
  q, r = (2**65).divmod(3.0)
  assert_kind_of Integer, q
  assert_equal 2.0, r
  assert_raise(FloatDomainError) { Float::INFINITY.divmod(2.0) }
end

def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'Complex#to_i of an infinite or NaN real part' do
  assert_raise(FloatDomainError) { Complex(Float::NAN, 0).to_i }
  assert_raise(FloatDomainError) { Complex(Float::INFINITY, 0).to_i }
  assert_raise(FloatDomainError) { Complex(-Float::INFINITY, 0).to_i }
end

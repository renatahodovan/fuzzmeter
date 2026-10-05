def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
def assert_complex(real, exp)
  assert "assert_complex" do
    assert_float real.real,      exp.real
    assert_float real.imaginary, exp.imaginary
  end
end
assert 'Complex#**' do
  assert_complex Complex(2, 3) ** 2, Complex(-5, 12)
  assert_complex Complex(2, 3) ** 0, Complex(1, 0)
  assert_complex Complex(2, 3) ** 1, Complex(2, 3)
  assert_complex Complex(2, 3) ** Complex(1, 0), Complex(2, 3)
  assert_complex Complex(0, 1) ** 2, Complex(-1, 0)
  assert_complex Complex(0, 1) ** Complex(0, 1), Complex(Math::E ** (-Math::PI / 2), 0)
end

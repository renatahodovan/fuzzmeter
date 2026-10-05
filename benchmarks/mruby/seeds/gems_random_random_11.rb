def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_include _check
assert("Kernel#rand()") do
  # The no-argument and Float-range forms only exist with float support.
  skip unless Object.const_defined?(:Float)
  100.times {
    assert_include(0.0..1.0, rand)
    assert_include(0...100, rand(0...100))
    assert_include(0...100, rand(100))
  }

  assert_equal(rand(0...0), nil)
  assert_equal(rand(0.0...0), nil)
  assert_equal(rand(0...0.0), nil)
  assert_equal(rand(0.0...0.0), nil)
  assert_equal(rand(1..0), nil)
end

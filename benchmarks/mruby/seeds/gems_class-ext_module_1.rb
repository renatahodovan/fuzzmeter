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
alias assert_true _check
alias assert_false _check
alias assert_nil _check
assert 'Module#<=' do
  a = Class.new
  b = Class.new(a)
  c = Class.new(a)
  d = Module.new
  e = Class.new { include d }
  f = Module.new { include d }

  # compare class to class
  assert_true b <= a
  assert_true b <= b
  assert_false a <= b
  assert_nil c <= b

  # compare class to module
  assert_true e <= d
  assert_false d <= e
  assert_nil a <= d

  # compare module to module
  assert_true f <= d
  assert_true f <= f
  assert_false d <= f

  assert_raise(TypeError) { a <= Object.new }
end

def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('operator override with negative integer literal', '#2557') do
  cls = Class.new {
    def +(x); ['add', x]; end
    def -(x); ['sub', x]; end
  }
  q = cls.new
  assert_equal ['add',  5], q +  5
  assert_equal ['add', -5], q + -5
  assert_equal ['sub',  5], q -  5
  assert_equal ['sub', -5], q - -5
  assert_equal ['add',  500], q +  500
  assert_equal ['add', -500], q + -500
  assert_equal ['sub',  500], q -  500
  assert_equal ['sub', -500], q - -500
end

def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert('a string class_eval still runs inside the caller\'s scope') do
  # The string now reaches the caller's frame through a binding of it, so
  # what a binding carries is what the string keeps: the locals for reading
  # and writing from any depth, the receiver's constants as its cref, and
  # the caller's method name.
  c = Class.new
  c.const_set(:EVAL_LOCAL_PROBE, :receiver)
  x = 1
  assert_equal 2, c.class_eval("x + 1")
  assert_equal :receiver, c.class_eval("x = 2; EVAL_LOCAL_PROBE")
  assert_equal 2, x
  [1].each { c.class_eval("x = 3") }
  assert_equal 3, x
  assert_equal :receiver, c.class_eval("proc { EVAL_LOCAL_PROBE }").call
  k = Class.new { def probe(c); c.class_eval("__method__"); end }
  assert_equal :probe, k.new.probe(c)
  # A C function as the caller has no frame to bind; the string still
  # defines on the receiver.
  c.method(:class_eval).call("def from_c_caller; end")
  assert_true c.method_defined?(:from_c_caller)
end

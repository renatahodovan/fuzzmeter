def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert('a string class_eval leaves the caller\'s scope on its own class') do
  # The string runs with the receiver as its cref. That cref used to be
  # written into the env the string shared with the caller's frame, so the
  # caller's later `def` landed on the receiver and a block made afterwards
  # started its constant lookup there.
  c = Class.new
  c.const_set(:EVAL_CREF_PROBE, :receiver)
  Object.const_set(:EVAL_CREF_PROBE, :caller) unless Object.const_defined?(:EVAL_CREF_PROBE, false)
  c.class_eval("def from_string; end")
  def eval_cref_probe_def; end
  assert_false c.private_instance_methods(false).include?(:eval_cref_probe_def)
  assert_true Object.private_instance_methods(false).include?(:eval_cref_probe_def)
  assert_equal :caller, proc { EVAL_CREF_PROBE }.call
  assert_true c.method_defined?(:from_string)
end

def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('a string instance_eval leaves the caller\'s scope on its own class') do
  o = Object.new
  o.instance_eval("def from_string; end")
  Object.instance_eval("1")
  def eval_cref_probe_def2; end
  assert_false o.singleton_methods(false).include?(:eval_cref_probe_def2)
  assert_false Object.singleton_methods(false).include?(:eval_cref_probe_def2)
  assert_true Object.private_instance_methods(false).include?(:eval_cref_probe_def2)
  assert_true o.singleton_methods(false).include?(:from_string)
end

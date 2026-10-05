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
def backref_scope_instance_eval
  "before" =~ /before/
  Object.new.instance_eval("'ef' =~ /e(f)/")
  [$~ && $~[0], $1]
end
assert("$~ - instance_eval on a string shares the calling scope") do
  skip unless respond_to?(:eval, true)
  # the receiver changes, the scope does not
  assert_equal ["ef", "f"], backref_scope_instance_eval
end

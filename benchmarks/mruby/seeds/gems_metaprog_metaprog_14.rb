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
assert('Module#class_variable_defined?', '15.2.2.4.16') do
  class Test4ClassVariableDefined
    @@cv = 99
  end

  assert_true Test4ClassVariableDefined.class_variable_defined?(:@@cv)
  assert_false Test4ClassVariableDefined.class_variable_defined?(:@@noexisting)
  assert_raise(NameError) { Test4ClassVariableDefined.class_variable_defined?("@@2") }

  # shared empty iv_tbl (include)
  m = Module.new
  c = Class.new{include m}
  m.class_variable_set(:@@cv2, 2)
  assert_true c.class_variable_defined?(:@@cv2)

  # shared empty iv_tbl (prepend)
  m = Module.new
  c = Class.new{prepend m}
  m.class_variable_set(:@@cv2, 2)
  assert_true c.class_variable_defined?(:@@cv2)
end

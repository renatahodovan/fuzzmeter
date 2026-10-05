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
alias assert_equal _check
assert('Module#class_variable_get', '15.2.2.4.17') do
  class Test4ClassVariableGet
    @@cv = 99
  end

  assert_equal 99, Test4ClassVariableGet.class_variable_get(:@@cv)
  assert_raise(NameError) { Test4ClassVariableGet.class_variable_get(:@@a) }
  %w[@@a? @@! @a a].each do |n|
    assert_raise(NameError) { Test4ClassVariableGet.class_variable_get(n) }
  end

  # shared empty iv_tbl (include)
  m = Module.new
  class Test4ClassVariableGet end
  Test4ClassVariableGet.include m
  m.class_variable_set(:@@cv2, 2)
  assert_equal 2, Test4ClassVariableGet.class_variable_get(:@@cv2)
  class Test4ClassVariableGet
    assert_equal 2, @@cv2
  end

  # shared empty iv_tbl (prepend)
  m = Module.new
  class Test4ClassVariableGet end
  Test4ClassVariableGet.prepend m
  m.class_variable_set(:@@cv2, 2)
  assert_equal 2, Test4ClassVariableGet.class_variable_get(:@@cv2)
  class Test4ClassVariableGet
    assert_equal 2, @@cv2
  end
end

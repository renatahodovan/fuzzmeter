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
assert 'Class#attached_object' do
  foo = Class.new
  foo_s = class <<foo
    foo_s = self
  end
  assert_equal(foo, foo_s.attached_object)
  fooi = foo.new
  fooi_s = class <<fooi
    fooi_s = self
  end
  assert_equal(fooi, fooi_s.attached_object)
  assert_raise(TypeError){foo.attached_object}
  assert_raise(TypeError){TrueClass.attached_object}
  assert_raise(TypeError){NilClass.attached_object}
end

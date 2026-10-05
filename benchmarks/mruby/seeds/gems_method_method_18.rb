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
alias assert_kind_of _check
assert 'Kernel#method' do
  c1 = Class.new {
    def foo; :foo; end
  }
  o = c1.new
  assert_kind_of Method, o.method(:foo)
  assert_kind_of Method, o.method('foo')
  assert_raise(TypeError) { o.method(nil) }
  assert_raise(NameError) { o.method('bar') }
  assert_raise(NameError) { o.method(:bar) }
end

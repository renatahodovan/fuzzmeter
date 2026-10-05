def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('peephole optimization does not eliminate move whose result is reused') do
  assert_raise LocalJumpError do
    def method
      yield
    end
    method(&a &&= 0)
  end
end

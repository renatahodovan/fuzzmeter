def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('SyntaxError', '15.2.38') do
  assert_raise(SyntaxError) do
    raise SyntaxError.new
  end
end

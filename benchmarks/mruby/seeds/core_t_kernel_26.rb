def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Kernel#raise', '15.3.1.3.40') do
  assert_raise RuntimeError do
    raise
  end

  assert_raise RuntimeError do
    raise RuntimeError.new
  end
end

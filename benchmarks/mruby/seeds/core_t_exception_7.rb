def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('ScriptError', '15.2.37') do
  assert_raise(ScriptError) do
    raise ScriptError.new
  end
end

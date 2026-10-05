def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Call to MRB_ARGS_NONE method') do
  assert_raise(ArgumentError) { nil.__id__ 1 }
  assert_raise(ArgumentError) { nil.__id__ opts: 1 }
end

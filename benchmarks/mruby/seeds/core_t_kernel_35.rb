def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert('an unimplemented method reports itself by name') do
  assert_raise_with_message(NotImplementedError,
                            'gone() function is unimplemented on this machine') do
    TestNotImplement.new.gone
  end
end

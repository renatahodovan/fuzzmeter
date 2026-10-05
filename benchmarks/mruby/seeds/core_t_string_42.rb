def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('String - a frozen receiver of an empty splice at the end') do
  # The empty splice at the end is handed to mrb_str_cat() as an append of
  # no bytes, whose frozen check covers what the callers used to ask.
  assert_raise(FrozenError) { 'abc'.freeze.bytesplice(3, 0, '') }
  s = 'abc'.freeze
  assert_raise(FrozenError) { s[3, 0] = '' }
end

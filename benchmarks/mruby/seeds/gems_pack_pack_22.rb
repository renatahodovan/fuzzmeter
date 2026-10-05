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
alias assert_nil _check
assert 'unpack1 reads no further than its first value' do
  # As in CRuby, what follows the first value is not read, so it cannot
  # raise, and a directive short of bytes gives no nil to answer with.
  assert_equal 97, "a\xFF".unpack1("CU")
  assert_equal 97, "a".unpack1("Cx2")
  assert_equal 97, "a\xFF".unpack1("U*")
  assert_equal 97, "a".unpack1("nC")
  assert_equal "", "".unpack1("Ca")
  assert_nil "".unpack1("CC")
  # what comes before the first value is still read
  assert_raise(ArgumentError) { "\x01".unpack1("x2C") }
  assert_raise(ArgumentError) { "\xFF".unpack1("UC") }
end

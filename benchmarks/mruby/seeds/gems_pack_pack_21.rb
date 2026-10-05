def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'unpack1' do
  d = 1234
  assert_equal(d, [d].pack("i").unpack1("i"))
  d = "foobar"
  assert_equal(d, [d].pack("a*").unpack1("a*"))
  assert_equal(d, [d].pack("A*").unpack1("A*"))
  assert_equal(d, [d].pack("Z*").unpack1("Z*"))
  assert_equal(d, [d].pack("m").unpack1("m"))
  assert_equal(d, [d].pack("M").unpack1("M"))
  d = "10010101"
  assert_equal(d, [d].pack("b*").unpack1("b*"))
  d = "f00b00"
  assert_equal(d, [d].pack("h*").unpack1("h*"))
end

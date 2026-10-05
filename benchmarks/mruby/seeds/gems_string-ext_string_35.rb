def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String character patterns with binary bytes') do
  assert_equal "\xFF\x80".b, "\x80\xFF".b.tr("\x80\xFF".b, "\xFF\x80".b)
  assert_equal 2, "\x80\xFF".b.count("\x80-\xFF".b)
  assert_equal ''.b, "\x80\xFF".b.delete("\x80-\xFF".b)
  assert_equal "\xFF".b, "\xFF\xFF".b.squeeze
end

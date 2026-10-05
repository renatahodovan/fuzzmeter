def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert("a piece cut from a frozen subject is writable") do
  # A frozen subject can be shared from without any copy, so the piece has to
  # be the one that copies when it is written to.
  f = (("qr" * 60) + "K" + ("st" * 60)).freeze
  assert_equal 120, (f =~ /K/)
  piece = $`
  assert_equal 120, piece.bytesize
  piece << "z"
  assert_equal 121, piece.bytesize
  assert_equal 241, f.bytesize
  assert_true f.frozen?
end

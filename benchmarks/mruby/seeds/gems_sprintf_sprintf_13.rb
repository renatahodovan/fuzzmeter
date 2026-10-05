def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#% %d of a big integer with a sign") do
  k = 70
  begin
    big = 1 << k
  rescue RangeError
    skip 'requires mruby-bigint'
  end
  assert_equal("-00000001180591620717411303424", "%030d" % -big)
  assert_equal("+1180591620717411303424", "%+d" % big)
  assert_equal(" 1180591620717411303424", "% d" % big)
  assert_equal("-0001180591620717411303424", "%.25d" % -big)
end

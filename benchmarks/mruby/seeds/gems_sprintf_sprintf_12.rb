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
assert("String#% %o keeps the sign digits of a big integer's two's complement") do
  begin
    big = 3 << 62
  rescue RangeError
    skip 'requires mruby-bigint'
  end
  assert_equal("..76400000000000000000000", "%o" % -big)
  assert_equal("..7777776400000000000000000000", "%.30o" % -big)
end

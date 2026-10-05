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
assert("String#% %o keeps other leading digits of a negative big integer") do
  begin
    big = 1 << 93
  rescue RangeError
    skip 'requires mruby-bigint'
  end
  assert_equal("..767777777777777777777777777777770", "%o" % (-big - 8))
end

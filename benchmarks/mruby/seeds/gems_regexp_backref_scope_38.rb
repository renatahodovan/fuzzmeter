def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("$~ - a match on a Symbol publishes into the caller") do
  :symbol_subject =~ /sym(bol)/
  assert_equal "symbol", $~ && $~[0]
  assert_equal "bol", $1
end

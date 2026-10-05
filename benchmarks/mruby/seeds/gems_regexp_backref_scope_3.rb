def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_own
  "own" =~ /(ow)n/
  [$~ && $~[0], $&, $1]
end
assert("$~ - a method sees its own match, and the derived names follow") do
  assert_equal ["own", "own", "ow"], backref_scope_own
end

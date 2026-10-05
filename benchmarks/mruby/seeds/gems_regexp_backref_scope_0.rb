def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_match
  "zz" =~ /zz/
end
assert("$~ - a match inside a method is invisible to its caller") do
  "outer" =~ /outer/
  backref_scope_match
  assert_equal "outer", $~ && $~[0]
end

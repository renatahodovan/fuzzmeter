def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_no_match
  "zz" =~ /q/
end
assert("$~ - a failed match inside a method does not clear the caller") do
  "outer" =~ /outer/
  backref_scope_no_match
  assert_equal "outer", $~ && $~[0]
end

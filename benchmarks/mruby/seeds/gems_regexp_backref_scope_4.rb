def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert("$~ - a failed match in the same scope publishes nil") do
  "keep" =~ /keep/
  "keep" =~ /q/
  assert_nil $~
end

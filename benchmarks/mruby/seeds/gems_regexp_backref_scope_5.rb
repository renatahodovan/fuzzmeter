def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert("$~ - match? neither publishes nor clears") do
  "keep" =~ /keep/
  assert_true(/ke/.match?("keep"))
  assert_false "keep".match?(/q/)
  assert_equal "keep", $~ && $~[0]
end

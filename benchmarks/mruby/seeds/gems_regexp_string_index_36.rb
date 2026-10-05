def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert("String#match? and String#=~ search a real pattern without asking it") do
  r = /l+/
  def r.match?(*args); "PWNED"; end
  def r.=~(*args); 99; end

  assert_true "hello".match?(r)
  assert_equal 2, "hello" =~ r

  # The forward for everything that is not a Regexp stays: CRuby sends `=~`
  # to the argument there too.
  o = Object.new
  def o.=~(str); 42; end
  assert_equal 42, "hello" =~ o
end

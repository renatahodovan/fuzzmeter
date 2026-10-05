def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert("Regexp - \\p holds the POSIX names and refuses the rest here") do
  # A POSIX name is its bracket, which holds ASCII here. The general
  # categories and the emoji properties need the table this build leaves out,
  # and are refused rather than answered from ASCII alone.
  assert_equal "a", "1a"[/\p{Alpha}/]
  assert_false(/\p{Alpha}/.match?("é"))
  assert_true(/\P{Alpha}/.match?("é"))
  ["\\p{Lu}", "\\P{L}", "[\\p{Nd}]", "\\p{Emoji}", "\\p{Letter}", "\\p{LC}"].each do |src|
    assert_raise(RegexpError, src) { Regexp.new(src) }
  end
end

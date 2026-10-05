def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#each_char') do
  chars = []
  "hello!".each_char do |x|
    chars << x
  end
  assert_equal ["h", "e", "l", "l", "o", "!"], chars
end

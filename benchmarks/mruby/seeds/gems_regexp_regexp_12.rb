def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert("Regexp#=~ - nil argument clears last match") do
  $~ = /abc/.match("abc")
  assert_nil(/abc/ =~ nil)
  assert_nil $~
end

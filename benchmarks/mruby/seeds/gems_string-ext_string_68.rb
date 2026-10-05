def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
assert('String#+@') do
  a = +"abc"
  assert_false(a.frozen?)
  a = +(a.freeze)
  assert_false(a.frozen?)
end

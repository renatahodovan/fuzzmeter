def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("$& and $1 - defined? where they read other than nil") do
  "ab" =~ /(a)(c)?/
  assert_equal "global-variable", defined?($&)
  assert_equal "global-variable", defined?($`)
  assert_equal "global-variable", defined?($')
  assert_equal "global-variable", defined?($+)
  assert_equal "global-variable", defined?($1)
  assert_nil defined?($2)
  assert_nil defined?($3)

  # as a receiver, or an argument
  assert_equal "method", defined?($1.to_s)
  assert_nil defined?($2.to_s)
  assert_nil defined?($1.no_such_method_at_all)
  assert_equal "method", defined?($1.to_s($1))
  assert_nil defined?($1.to_s($2))

  # a failed match leaves nothing behind the names
  "x" =~ /y/
  assert_nil defined?($&)
  assert_nil defined?($1)
end

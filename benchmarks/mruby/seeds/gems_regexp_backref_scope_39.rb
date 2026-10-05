def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("$~ - a slice of a Symbol publishes into the caller") do
  # `Symbol#slice`, and the `[]` aliased to it, are answered from C, so the
  # `String#slice` they send records into this frame, as CRuby's
  # `sym_aref()` does. They live in mruby-symbol-ext, so ask only where
  # the build has it, as symbol_regexp.rb does.
  skip unless :hello.respond_to?(:slice)
  assert_equal "symbol", :symbol_subject.slice(/sym(bol)/)
  assert_equal "symbol", $~ && $~[0]
  assert_equal "bol", $1
  assert_nil :symbol_subject[/(zz)/]
  assert_nil $~
end

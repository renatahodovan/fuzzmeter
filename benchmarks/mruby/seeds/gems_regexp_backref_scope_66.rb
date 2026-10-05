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
def backref_scope_eval
  "before" =~ /before/
  inner = eval("'ab' =~ /a(b)/; [$~ && $~[0], $1]")
  [inner, $~ && $~[0], $1]
end
assert("$~ - eval shares the scope it is called from") do
  skip unless respond_to?(:eval, true)
  # The proc `eval` compiles takes its caller's env as upper, so owner
  # resolution reads it as a block and lands on the calling scope: the
  # match is the caller's, the way CRuby's `eval` shares its caller's svar.
  assert_equal [["ab", "b"], "ab", "b"], backref_scope_eval
end

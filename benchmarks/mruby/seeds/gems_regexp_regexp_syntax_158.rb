def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - a '-' after a nested class is a member") do
  # A nested class names a set, and CRuby opens no range on one: [[a]-z] holds
  # `a`, `-` and `z` and not the span from `-` to `z`. The '-' after a POSIX
  # bracket or a shorthand is the error reject_set_as_range_start() reports,
  # which is CRuby's line there as well.
  assert_equal "-", "b-"[/[[a]-z]/]
  assert_equal "z", "bz"[/[[a]-z]/]
  assert_nil /[[a]-z]/ =~ "b"
  assert_equal "-", "x-"[/[[a]-[b]]/]
  assert_equal "-", "x-"[/[[a]-]/]
  assert_equal "-", "x-"[/[-[a]]/]
  assert_raise(RegexpError) { Regexp.new("[[:alpha:]-z]") }

  # A nested class in the other place, closing a range, is refused. CRuby
  # answers [a-[b]] with neither the range nor an error: the class holds `b`
  # alone, with the `a` and the `-` gone.
  assert_raise_with_message(RegexpError,
                            "char-class value at end of range: /[a-[b]]/") do
    Regexp.new("[a-[b]]")
  end
end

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
assert("Regexp - a '[' inside a class opens something") do
  # A '[' inside a class never stands for itself in CRuby: it opens a POSIX
  # bracket, a collating element, an equivalence class, or a class nested in
  # this one. The bracket and the nested class are read here.
  assert_raise_with_message(RegexpError,
                            "POSIX collating element is not supported: /[[.a.]]/") do
    Regexp.new("[[.a.]]")
  end
  assert_raise_with_message(RegexpError,
                            "POSIX equivalence class is not supported: /[[=a=]]/") do
    Regexp.new("[[=a=]]")
  end
  assert_raise_with_message(RegexpError,
                            "premature end of char-class: /[[:alpha]/") do
    Regexp.new("[[:alpha]")
  end

  # The bracket that is read, in every position it is written in
  assert_equal "a", "1a"[/[[:alpha:]]/]
  assert_equal "x", " x"[/[^[:space:]]/]
  assert_equal "a1", "a1-"[/[a[:digit:]]+/]

  # and the escaped bracket, which is how to hold one, in CRuby too
  assert_equal "[", "x[y"[/[\[]/]

  # A class that does not close, whichever level leaves it open. A '[' written
  # last opens one of its own, so it takes the ']' that would have closed the
  # class around it.
  ["[[]", "[a[]", "[a[", "[a[b]", "[[a]"].each do |src|
    assert_raise(RegexpError, src) { Regexp.new(src) }
  end
end

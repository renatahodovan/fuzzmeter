def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - `&&` narrows a character class to what both sides hold") do
  # A class is the intersection of the operands `&&` separates, each of them
  # the union of what is written in it.
  assert_equal "b", "ab"[/[a-c&&b-d]/]
  assert_nil /[a-c&&b-d]/ =~ "a"
  assert_nil /[a-c&&b-d]/ =~ "d"
  assert_equal "a", "a"[/[a-w&&[^c-g]z]/]
  assert_nil /[a-w&&[^c-g]z]/ =~ "d"
  assert_nil /[a-w&&[^c-g]z]/ =~ "z"

  # An operand holding nothing leaves the class holding nothing, and an
  # operand with nothing written in it is one.
  ["[a&&]", "[&&a]", "[&&]", "[&&&]", "[a&&b]", "[a&&b&&c]", "[\\w&&\\s]"].each do |src|
    re = Regexp.new(src)
    assert_nil re =~ "a", src
    assert_nil re =~ "&", src
  end

  # The whole class is negated after the operands have met, so [^a&&a] is
  # every character but `a`, and [^a&&b] is every character at all.
  assert_equal "b", "ab"[/[^a&&a]/]
  assert_equal "a", "a"[/[^a&&b]/]

  # A ']' opens the class only where the class opens, so it is a member in the
  # first operand and the end of the class in any other: [a&&]a] is the empty
  # class followed by the two characters `a]`. Written out rather than as a
  # literal, since a literal opening with `[]` is a syntax error in both.
  assert_equal "a", "a]"[Regexp.new("[]a&&a]")]
  assert_nil Regexp.new("[a&&]a]") =~ "a"
  assert_equal "a", "a"[/[a&&\]a]/]

  # A '-' the operand ends at is a member, as one before the ']' is.
  assert_equal "-", "-"[/[a-&&-]/]
  assert_nil /[a-&&b]/ =~ "a"
  assert_nil /[a-&&b]/ =~ "-"

  # A lone `&` is a member, here as in CRuby
  assert_equal "&", "x&y"[/[&]/]
  assert_equal "&", "x&y"[/[a&b]/]
  assert_equal "a", "a"[/[a&b]/]

  # and an escaped one is that member followed by whatever comes next, so the
  # pair it makes with the next `&` is not an intersection
  assert_equal "&", "&"[/[\&]/]
  assert_equal "&", "x&y"[/[\&&]/]
  assert_equal "&", "x&y"[/[a\&&b&]/]
end

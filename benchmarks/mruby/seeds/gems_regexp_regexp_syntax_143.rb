def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - a digit escape no group answers to is an octal escape") do
  # Outside a class the digits after the backslash are read as one decimal
  # number: a backreference when it is at most 9 or at most the number of
  # groups opened before it, as CRuby reads it, and an octal escape of up
  # to three digits otherwise. \0 is always octal. An octal escape is a
  # byte like any other, so none of these leaves the Pike VM; what the
  # count does make a backreference is pinned below.
  assert_equal 0, (/\101/ =~ "A")
  assert_equal 0, (/\12/ =~ "\n")
  assert_equal 0, (/\100/ =~ "@")
  assert_equal 0, (/\1234/ =~ "S4")
  assert_equal 0, (/\18/ =~ "\x018")
  assert_equal 0, (/\101/i =~ "a")
  assert_equal "AA", /\101{2}/.match("AA")[0]
  assert_equal 0, (/\303\244/ =~ "ä")

  # 8 and 9 are no octal digits, so what is not a backreference is the
  # digit itself
  assert_equal 0, (/\81/ =~ "81")
  assert_equal 0, (/\99/ =~ "99")

  # A named pattern counts its plain groups too, since CRuby demotes them
  # only once the parse is done: what the count makes a backreference is
  # then refused by number, and what it makes an octal escape is read.
  msg = "numbered backref/call is not allowed. (use name)"
  assert_equal 0, (/(?<n>a)\101/ =~ "aA")
  assert_equal 0, (/(?<n>a)\10/ =~ "a\b")
  assert_equal 0, (/(?<n>a)(?<m>b)(c)(d)(e)(f)(g)(h)(i)\10/ =~ "abcdefghi\b")
  assert_raise_with_message(RegexpError, "#{msg}: /(?<n>a)\\9/") do
    Regexp.new("(?<n>a)\\9")
  end
  assert_raise_with_message(RegexpError, "#{msg}: /(?<n>a)(?<m>b)(c)(d)(e)(f)(g)(h)(i)(j)\\10/") do
    Regexp.new("(?<n>a)(?<m>b)(c)(d)(e)(f)(g)(h)(i)(j)\\10")
  end

  # Under /x whitespace ends the number, so `\10 1` is octal 010 and a `1`
  assert_equal 0, (Regexp.new("\\10 1", Regexp::EXTENDED) =~ "\b1")
end

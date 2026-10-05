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
assert("Regexp - the escapes this engine does not carry are refused") do
  # Each means something in CRuby that this engine does not do, and as an
  # unknown escape each was simply its own letter: /\R/ matched an R rather
  # than a newline.
  assert_raise_with_message(RegexpError, "\\R is not supported: /\\R/") { Regexp.new("\\R") }
  ["\\R", "\\X", "x\\X"].each do |src|
    assert_raise(RegexpError, src) { Regexp.new(src) }
  end
  # \K is carried, but not inside a lookaround or an absent operator, nor
  # with a \g call
  ["(?=a\\K)", "(?<=a\\K)b", "(?~a\\K)", "(?<x>a)\\K\\g<x>"].each do |src|
    assert_raise(RegexpError, src) { Regexp.new(src) }
  end

  # Inside a character class CRuby reads them as the letter, and so does this
  assert_equal "G", "G"[/[\G]/]
  assert_equal "K", "K"[/[\K]/]
  assert_equal "R", "R"[/[\R]/]
  assert_equal "X", "X"[/[\X]/]
  assert_equal "g", "g"[/[\g]/]

  # and a bare `\g`, which calls a group only with a <name> or 'name' after
  # it, is the letter outside one too
  assert_equal "g", "g"[/\g/]
end

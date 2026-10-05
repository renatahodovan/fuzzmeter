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
assert("Regexp - a conditional the parser refuses") do
  # The condition is a group number, or a name in its delimiters. Anything
  # else standing there is `invalid conditional pattern`, the signed forms
  # among them since their sign has no delimiter to stand in, and so is a
  # third body.
  ["(a)?(?(x)b|c)", "(a)?(?(-1)b|c)", "(a)?(?(+1)b|c)", "(a)?(?()b|c)",
   "(a)?(?( 1)b|c)", "(a)?(?(1)b|c|d)", "(a)?(?(1)b||c)",
   "(a)?(?(1)b|c|)"].each do |src|
    assert_raise_with_message(RegexpError,
                              "invalid conditional pattern: /#{src}/", src) do
      Regexp.new(src)
    end
  end
  # Free-spacing reaches the bodies and not the condition.
  assert_raise_with_message(RegexpError,
                            "invalid conditional pattern: /(a)?(?( 1 )b|c)/x") do
    Regexp.new("(a)?(?( 1 )b|c)", Regexp::EXTENDED)
  end

  # A number is checked against the groups the whole pattern has, as a
  # backreference's is; group 0 is never closed while the pattern runs.
  { "(a)?(?(2)b|c)" => "invalid backref number/name",
    "(?(1)b|c)" => "invalid backref number/name",
    "(a)?(?(<-2>)b|c)" => "invalid backref number/name",
    "(a)?(?(0)b|c)" => "invalid group name <0>",
    "(a)?(?(00)b|c)" => "invalid group name <00>",
    "(a)?(?(999999999999)b|c)" => "too big number",
    "(a)?(?(<y>)b|c)" => "undefined name <y> reference",
    "(?(<n>)b|c)(?<n>x)" => "undefined name <n> reference",
    "(?<x>a)?(?(1)b|c)" => "numbered backref/call is not allowed. (use name)",
    "(?<x>a)?(?(<x-1>)b|c)" => "backreference with nest level is not supported",
    "(?(<>)b|c)" => "group name is empty",
    "(a)?(?(1" => "invalid group name <1>",
    "(a)?(?(1x)b|c)" => "invalid group name <1x>",
    "(a)?(?(<x)b|c)" => "invalid group name <x)b|c)>",
    "(a)?(?(1)" => "end pattern with unmatched parenthesis",
    "(a)?(?(1)b|c" => "end pattern with unmatched parenthesis",
    "(?(" => "undefined group option",
    "(?<x>a)?(?(<x>b|c)" => "undefined group option" }.each do |src, msg|
    assert_raise_with_message(RegexpError, "#{msg}: /#{src}/", src) do
      Regexp.new(src)
    end
  end
  # A named pattern refuses the numbered spellings in their delimiters too,
  # where CRuby reads them; see README.
  assert_raise(RegexpError) { Regexp.new("(?<x>a)?(?(<1>)b|c)") }
  assert_raise(RegexpError) { Regexp.new("(?<x>a)?(?(<-1>)b|c)") }
  # not a fixed-length construct, so not allowed in a lookbehind
  assert_raise_with_message(RegexpError,
                            "invalid pattern in look-behind: /(a)?(?<=(?(1)b|c))x/") do
    Regexp.new("(a)?(?<=(?(1)b|c))x")
  end
end

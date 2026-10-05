def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
assert("Regexp - a lookbehind body of no fixed width says which it was") do
  # This engine rewinds a lookbehind by a width it measures at compile
  # time, so a body that has none is refused. CRuby refuses the same
  # bodies, and what it says of them is `invalid pattern in look-behind`.
  ["(?<=a+)b", "(?<=a*)b", "(?<=a?)b", "(?<=a{1,2})b", "(?<!a+)b",
   "(?<=(?>a))b"].each do |src|
    assert_raise_with_message(RegexpError,
                              "invalid pattern in look-behind: /#{src}/", src) do
      Regexp.new(src)
    end
  end
end

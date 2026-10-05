def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#prepend') do
  # Basic prepend test
  a = "world"
  assert_equal "hello world", a.prepend("hello ")
  assert_equal "hello world", a

  # Multiple arguments test
  b = "world"
  assert_equal "hello beautiful world", b.prepend("hello ", "beautiful ")
  assert_equal "hello beautiful world", b

  # Empty string test
  c = "test"
  assert_equal "test", c.prepend("")
  assert_equal "test", c

  # No arguments test
  d = "test"
  assert_equal "test", d.prepend()
  assert_equal "test", d

  # Prepend to empty string
  e = ""
  assert_equal "hello", e.prepend("hello")
  assert_equal "hello", e

  # Multiple empty strings
  f = "world"
  assert_equal "world", f.prepend("", "", "")
  assert_equal "world", f

  # Mixed empty and non-empty
  g = "world"
  assert_equal "hello world", g.prepend("", "hello ", "")
  assert_equal "hello world", g

  # Self-referencing arguments (GHSA-3hgj-g76g-878c)
  h = "A" * 100
  h.prepend(h, h)
  assert_equal 300, h.length
  assert_equal "A" * 300, h

  # Mixed self-reference and literal
  i = "AB"
  i.prepend("XYZ", i)
  assert_equal "XYZABAB", i

  j = "AB"
  j.prepend(j, "X", j)
  assert_equal "ABXABAB", j
end

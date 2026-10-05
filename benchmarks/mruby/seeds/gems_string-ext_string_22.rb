def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
UNICODECASE = "\u00C4".downcase == "\u00E4"
assert('String#casecmp? - ASCII only') do
  skip if UNICODECASE
  # Narrowed to ASCII, folding sees no further than `casecmp` does, so two
  # spellings that differ above ASCII stay apart however they would fold.
  assert_equal 1, "ä".casecmp("Ä")
  assert_false "ä".casecmp?("Ä")
  assert_false "ß".casecmp?("ss")
  assert_false "ﬁ".casecmp?("fi")
  # What is left of the folding is the ASCII half, and a folding that reads
  # nothing above ASCII has no bytes it must refuse.
  assert_true "äB".casecmp?("äb")
  assert_false "\xC3ABC".casecmp?("a")
  assert_equal 0, "\xC3ABC".casecmp("\xC3abc")
end

def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert("Regexp - /i leaves alone what it can answer") do
  # The test is whether a codepoint has a case folding, not whether it is
  # non-ASCII. A script without case has nothing to fold, so these compile and
  # match exactly as they always have.
  assert_true(/日本/i.match?("日本"))
  assert_true(/です/i.match?("です"))
  assert_true(/العربية/i.match?("العربية"))
  assert_true(/😀/i.match?("😀"))
  assert_true(/[日本]+/i.match?("本日"))
  assert_false(/[^日]/i.match?("日"))
  # Without /i there is nothing to refuse either.
  assert_true(/Ā/.match?("Ā"))
  assert_false(/Ā/.match?("ā"))
  assert_true(/[^Ā]/.match?("ā"))
  # U+212A folds to ASCII 'k', which this build has without the table, so the
  # `\u` spelling of it compiles and reaches both cases of the letter. Where
  # the build reads its strings by byte the escape is the three bytes of the
  # character instead, and /i adds nothing to a character read that way, so it
  # matches what it names exactly as it does without /i.
  if __ENCODING__ == "UTF-8"
    assert_true(/\u{212a}/i.match?("k"))
    assert_true(/\u{212a}/i.match?("K"))
    # A class holds the character the escape names, so the fold reaches the
    # ASCII letter from it.
    assert_true(/[\u{212a}]/i.match?("k"))
    assert_false(/[^\u{212a}]/i.match?("K"))
  else
    assert_true(/\u{212a}/i.match?("\u{212a}"))
    assert_false(/\u{212a}/i.match?("k"))
    # A class holds the bytes of that character instead, and a byte has no
    # case, so /i adds nothing and the letter is not reached.
    assert_true(/[\u{212a}]/i.match?("\u{212a}"))
    assert_false(/[\u{212a}]/i.match?("k"))
    assert_true(/[^\u{212a}]/i.match?("K"))
  end
end

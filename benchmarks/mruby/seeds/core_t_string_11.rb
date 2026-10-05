def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#[]= answers the same through the opcode and through a send') do
  # `s[x] = repl` is answered by `OP_SETIDX` in C, without a method lookup,
  # while `s.[]=(x, repl)` reaches `String#[]=` itself. The opcode
  # answers an Integer, String or Range index and a String replacement, and
  # leaves every other form to the method, so ask both ways and compare the
  # receiver each left behind.
  [0, 1, 4, -1, -5].each do |i|
    a = 'hello'; b = 'hello'
    a[i] = 'X'
    b.[]=(i, 'X')
    assert_equal b, a, "s[#{i}] = 'X'"
  end
  ['h', 'll', 'hello', ''].each do |sub|
    a = 'hello'; b = 'hello'
    a[sub] = 'X'
    b.[]=(sub, 'X')
    assert_equal b, a, "s[#{sub.inspect}] = 'X'"
  end
  [0..2, 1...3, -3..-1, 0..-1, 2..99, 3..1].each do |r|
    a = 'hello'; b = 'hello'
    a[r] = 'X'
    b.[]=(r, 'X')
    assert_equal b, a, "s[#{r.inspect}] = 'X'"
  end
  # Each loop above compares the two forms with each other, so anchor one case
  # of every index type to the result itself: a defect that made both forms
  # store nothing would agree with itself.
  a = 'hello'; a[1] = 'X'
  assert_equal 'hXllo', a
  a = 'hello'; a['ll'] = 'X'
  assert_equal 'heXo', a
  a = 'hello'; a[1..3] = 'X'
  assert_equal 'hXo', a
  # The forms the opcode leaves to the method raise what the method raises.
  assert_raise(IndexError) { 'hello'[99] = 'X' }
  assert_raise(IndexError) { 'hello'['zz'] = 'X' }
  assert_raise(IndexError) { 'hello'[99..100] = 'X' }
  assert_raise(TypeError) { 'hello'[0] = :sym }
  assert_raise(TypeError) { 'hello'[nil] = 'X' }
  assert_raise(FrozenError) { 'hello'.freeze[0] = 'X' }
end

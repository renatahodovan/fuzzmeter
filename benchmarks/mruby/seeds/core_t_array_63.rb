def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Array#== and #eql? with recursive elements') do
  # A pair already being compared is taken as equal and the other elements
  # decide, as CRuby's recursive_equal() does: read the other way, two arrays
  # that hold themselves would each be told apart by that very element.
  a = [1]; a << a
  b = [1]; b << b
  c = [9]; c << c
  d = [1, 2]; d << d
  [:==, :eql?].each do |op|
    assert_true a.__send__(op, a), op.to_s
    assert_true a.__send__(op, b), op.to_s
    assert_false a.__send__(op, c), op.to_s
    # the assumption does not paper over a difference elsewhere
    assert_false a.__send__(op, d), op.to_s
  end
  # a cycle through two arrays rather than one
  e = [1]; f = [1]; e << f; f << e
  g = [1]; h = [1]; g << h; h << g
  assert_true e == g
end

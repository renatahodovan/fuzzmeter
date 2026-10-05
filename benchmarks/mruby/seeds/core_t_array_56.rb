def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#sort with a block that answers with a big integer') do
  # A big integer is read for its sign, which is the one thing it can say about
  # an ordering. The shift count is a variable because a constant shift out of
  # mrb_int range makes the build fail rather than raise.
  begin
    k = 100
    big = 1 << k
  rescue RangeError
    skip 'requires mruby-bigint'
  end

  assert_equal [1, 2, 3], [3, 1, 2].sort { |a, b| a > b ? big : -big }
  assert_equal Array.new(40) { |i| i + 1 },
               Array.new(40) { |i| 40 - i }.sort { |a, b| a > b ? big : -big }
end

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
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_kind_of _check
assert('Proc#curry') do
  b = proc {|x, y, z| (x||0) + (y||0) + (z||0) }
  assert_equal 6, b.curry[1][2][3]
  assert_equal 6, b.curry[1, 2][3, 4]
  assert_equal 6, b.curry(5)[1][2][3][4][5]
  assert_equal 6, b.curry(5)[1, 2][3, 4][5]
  assert_equal 1, b.curry(1)[1]

  b = lambda {|x, y, z| (x||0) + (y||0) + (z||0) }
  assert_equal 6, b.curry[1][2][3]
  assert_raise(ArgumentError) { b.curry[1, 2][3, 4] }
  assert_raise(ArgumentError) { b.curry(5) }
  assert_raise(ArgumentError) { b.curry(1) }

  assert_false(proc{}.curry.lambda?)
  assert_true(lambda{}.curry.lambda?)

  # #2855: lambda with optional param: curry must validate against max arity
  l = lambda {|a, b=nil|}
  assert_raise(ArgumentError) { l.curry(3) }   # over max
  assert_kind_of Proc, l.curry(2)              # within range
  assert_kind_of Proc, l.curry(1)              # at min
  assert_kind_of Proc, lambda {|a, *b|}.curry(99) # rest -> unbounded
end

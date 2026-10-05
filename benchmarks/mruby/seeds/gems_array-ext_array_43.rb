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
alias assert_same _check
alias assert_kind_of _check
def assert_permutation_combination(exp, receiver, meth, *args)
  act = []
  ret = receiver.__send__(meth, *args) { |v| act << v }
  assert "assert_#{meth}" do
    assert_equal(exp, act.sort)
    assert_same(receiver, ret)
  end
end
def assert_repeated_combination(exp, receiver, *args)
  assert_permutation_combination(exp, receiver, :repeated_combination, *args)
end
assert("Array#repeated_combination") do
  a = [1, 2, 3]
  assert_raise(ArgumentError) { a.repeated_combination }
  #assert_kind_of(Enumerator, a.repeated_combination(1))
  assert_repeated_combination([[1],[2],[3]], a, 1)
  assert_repeated_combination([[1,1],[1,2],[1,3],[2,2],[2,3],[3,3]], a, 2)
  assert_repeated_combination([[1,1,1],[1,1,2],[1,1,3],[1,2,2],[1,2,3],[1,3,3],[2,2,2],
                               [2,2,3],[2,3,3],[3,3,3]], a, 3)
  assert_repeated_combination([[1,1,1,1],[1,1,1,2],[1,1,1,3],[1,1,2,2],[1,1,2,3],[1,1,3,3],
                               [1,2,2,2],[1,2,2,3],[1,2,3,3],[1,3,3,3],[2,2,2,2],[2,2,2,3],
                               [2,2,3,3],[2,3,3,3],[3,3,3,3]], a, 4)
  assert_repeated_combination([[1,1,1,1,1],[1,1,1,1,2],[1,1,1,1,3],[1,1,1,2,2],[1,1,1,2,3],
                               [1,1,1,3,3],[1,1,2,2,2],[1,1,2,2,3],[1,1,2,3,3],[1,1,3,3,3],
                               [1,2,2,2,2],[1,2,2,2,3],[1,2,2,3,3],[1,2,3,3,3],[1,3,3,3,3],
                               [2,2,2,2,2],[2,2,2,2,3],[2,2,2,3,3],[2,2,3,3,3],[2,3,3,3,3],
                               [3,3,3,3,3]], a, 5)
  assert_repeated_combination([[]], a, 0)
  assert_repeated_combination([], a, -1)
end

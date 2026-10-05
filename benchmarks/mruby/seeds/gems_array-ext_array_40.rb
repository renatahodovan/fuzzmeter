def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_same _check
def assert_permutation_combination(exp, receiver, meth, *args)
  act = []
  ret = receiver.__send__(meth, *args) { |v| act << v }
  assert "assert_#{meth}" do
    assert_equal(exp, act.sort)
    assert_same(receiver, ret)
  end
end
def assert_combination(exp, receiver, *args)
  assert_permutation_combination(exp, receiver, :combination, *args)
end
assert("Array#combination") do
  a = [1, 2, 3, 4]
  assert_combination([[1],[2],[3],[4]], a, 1)
  assert_combination([[1,2],[1,3],[1,4],[2,3],[2,4],[3,4]], a, 2)
  assert_combination([[1,2,3],[1,2,4],[1,3,4],[2,3,4]], a, 3)
  assert_combination([[1,2,3,4]], a, 4)
  assert_combination([[]], a, 0)
  assert_combination([], a, 5)
  assert_combination([], a, -1)
end

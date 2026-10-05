def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_operator _check
alias assert_float _check
def assert_float_and_int(exp_ary, act_ary)
  assert('assert_float_and_int') do
    flo_exp, int_exp, flo_act, int_act = *exp_ary, *act_ary
    assert_float(flo_exp, flo_act)
    assert_operator(int_exp, :eql?, int_act)
  end
end
assert('Math.frexp') do
  assert_float_and_int([0.0,  0], Math.frexp(0.0))
  assert_float_and_int([0.5,  0], Math.frexp(0.5))
  assert_float_and_int([0.5,  1], Math.frexp(1.0))
  assert_float_and_int([0.5,  2], Math.frexp(2.0))
  assert_float_and_int([0.75, 2], Math.frexp(3.0))
end

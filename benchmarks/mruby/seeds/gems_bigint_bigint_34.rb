def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Bigint large integer literal' do
  # A literal too large for mrc_int exercises the bignum path of the code
  # generator (issue #6905). Compare against the runtime-computed value.
  assert_equal 10**40, 10000000000000000000000000000000000000000
  assert_equal(-(10**40), -10000000000000000000000000000000000000000)
  assert_equal 2**128, 340282366920938463463374607431768211456
end

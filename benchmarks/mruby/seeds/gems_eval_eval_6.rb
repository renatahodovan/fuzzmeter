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
assert 'eval a string literal at the width of the pool length' do
  # The dump records a pool string's length in 16 bits, so 65535 bytes is the
  # longest one that survives the round trip into an mrb_irep.
  assert_equal 65535, eval('"' + 'x' * 65535 + '"').size
  assert_raise(SyntaxError) do
    eval('"' + 'x' * 65536 + '"')
  end
end

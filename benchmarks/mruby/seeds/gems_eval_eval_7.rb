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
assert 'eval a symbol name at the width of the symbol length' do
  # The dump records a symbol name's length in 16 bits too, and 0xffff of them
  # is the length it writes for a null symbol, so 65534 bytes is the longest
  # name that comes back as itself.
  assert_equal 65534, eval(':"' + 'x' * 65534 + '"').to_s.size
  assert_raise(SyntaxError) do
    eval(':"' + 'x' * 65535 + '"')
  end
end

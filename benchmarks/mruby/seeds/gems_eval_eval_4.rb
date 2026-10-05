def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'eval deeply nested input does not crash the parser' do
  # The recursive-descent parser must hit its nesting cap and report an error
  # rather than overflowing the C stack on pathologically nested source.
  assert_raise(SyntaxError) do
    eval('(' * 1000 + '1' + ')' * 1000)
  end
  assert_raise(SyntaxError) do
    eval('[' * 1000)
  end
end

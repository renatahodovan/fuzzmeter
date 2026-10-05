def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Raise in ensure') do
  assert_raise(ArgumentError) do
    begin
      raise "" # RuntimeError
    ensure
      raise ArgumentError
    end
  end
end

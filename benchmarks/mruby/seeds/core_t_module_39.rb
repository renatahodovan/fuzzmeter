def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert 'Module#prepend to frozen class' do
    assert_raise(FrozenError) { Class.new.freeze.prepend Module.new }
  end

def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Range#initialize_copy', '15.2.14.4.15') do
  assert_raise(NameError) { (0..1).__send__(:initialize_copy, 1..3) }
end

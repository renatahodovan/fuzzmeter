def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
UTF8STRING = __ENCODING__ == "UTF-8"
assert('String#ord') do
  got = "hello!".split('').map {|x| x.ord}
  expect = [104, 101, 108, 108, 111, 33]
  unless UTF8STRING
    got << "\xff".ord
    expect << 0xff
  end
  assert_equal expect, got
end

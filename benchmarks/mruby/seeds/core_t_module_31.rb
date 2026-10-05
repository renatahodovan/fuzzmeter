def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nothing_raised _check
assert('Module#prepend public') do
    assert_nothing_raised('ruby/ruby #8846') do
      Class.new.prepend(Module.new)
    end
  end

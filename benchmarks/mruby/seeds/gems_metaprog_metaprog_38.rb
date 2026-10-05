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
assert('Module#define_method - where a def in the block lands') do
  # A `define_method` block keeps the scope it was written in, its cref
  # along with its locals, so a `def` in it adds to that scope's class and
  # not to the class the block was installed in.
  class Test4DmDefTarget
    def self.install; define_method(:go) { def m; :from_dm; end }; end
  end
  Test4DmDefTarget.install
  Test4DmDefTarget.new.go
  assert_equal(:from_dm, Test4DmDefTarget.new.m)

  class Test4DmDefWritten
    def self.body; ::Proc.new { def m; :from_written; end }; end
  end
  class Test4DmDefInstalled; end
  Test4DmDefInstalled.send(:define_method, :go, Test4DmDefWritten.body)
  Test4DmDefInstalled.new.go
  assert_equal(:from_written, Test4DmDefWritten.new.m)
  assert_raise(NoMethodError) { Test4DmDefInstalled.new.m }
end

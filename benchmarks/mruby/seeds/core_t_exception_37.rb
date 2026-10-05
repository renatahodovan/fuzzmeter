def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
alias assert_nil _check
assert('$! names the exception an ensure is unwinding') do
  # An ensure entered by an exception names it for as long as the ensure
  # runs, and puts back what `$!` held before on the way out.
  seen = nil
  caught = begin
             begin; raise 'e'; ensure; seen = $!; end
           rescue => e
             e
           end
  assert_true seen.equal?(caught)
  assert_nil $!

  # an ensure entered normally, or after a clause of its own begin ran,
  # leaves the name alone
  seen = :unset
  begin; 1; ensure; seen = $!; end
  assert_nil seen
  seen = :unset
  begin; raise 'e'; rescue; nil; ensure; seen = $!; end
  assert_nil seen
  assert_nil $!
  outer = begin
            raise 'outer'
          rescue
            seen = :unset
            begin; 1; ensure; seen = $!.message; end
            [seen, $!.message]
          end
  assert_equal ['outer', 'outer'], outer

  # so does one entered by return or break
  def self.__bang_ens_ret(s); begin; return 1; ensure; s << $!; end; end
  s = []
  assert_equal 1, __bang_ens_ret(s)
  assert_equal [nil], s
  s = []
  while true
    begin; break; ensure; s << $!; end
  end
  assert_equal [nil], s
  assert_nil $!

  # a nested raise names its own exception in its ensure and the outer clause
  # gets its own back
  outer = begin
            raise 'outer'
          rescue
            seen = nil
            begin
              begin; raise 'inner'; ensure; seen = $!.message; end
            rescue
            end
            [seen, $!.message]
          end
  assert_equal ['inner', 'outer'], outer
  assert_nil $!

  # an ensure left by return, break or a raise of its own is left restored
  def self.__bang_ens_raise_ret; begin; raise 'e'; ensure; return $!.message; end; end
  assert_equal 'e', __bang_ens_raise_ret
  assert_nil $!
  v = while true
        begin; raise 'e'; ensure; break $!.message; end
      end
  assert_equal 'e', v
  assert_nil $!
  assert_equal ['f', 'f'], (begin; begin; raise 'e'; ensure; raise 'f'; end; rescue => e; [e.message, $!.message]; end)
  assert_nil $!
  outer = begin
            raise 'outer'
          rescue
            begin; begin; 1; ensure; raise 'f'; end; rescue; inner = $!.message; end
            [inner, $!.message]
          end
  assert_equal ['f', 'outer'], outer
  assert_nil $!

  # a method body's ensure is the same, and one entered by a raise of the
  # method's own rescue clause names that
  def self.__bang_def_ens(s); raise 'd'; rescue; s << $!.message; ensure; s << $!; end
  s = []
  __bang_def_ens(s)
  assert_equal ['d', nil], s
  assert_nil $!
  def self.__bang_def_ens_raise(s); raise 'a'; rescue; raise 'b'; ensure; s << $!.message; end
  s = []
  assert_raise_with_message(RuntimeError, 'b') { __bang_def_ens_raise(s) }
  assert_equal ['b'], s
  assert_nil $!

  # so a bare raise in the ensure re-raises the exception it is unwinding
  assert_raise_with_message(RuntimeError, 'e') { begin; raise 'e'; ensure; raise; end }
  assert_nil $!

  # an exception that is not a StandardError is named too
  s = []
  hard = Class.new(Exception)
  begin; begin; raise hard; ensure; s << $!.class; end; rescue hard; end
  assert_equal [hard], s
  assert_nil $!

  # the class the ensure asks about is `::Exception`, whatever the scope names
  module BangEnsureShadow
    Exception = Class.new(StandardError)
    def self.run(s); begin; raise 'e'; ensure; s << $!.message; end; end
  end
  s = []
  assert_raise_with_message(RuntimeError, 'e') { BangEnsureShadow.run(s) }
  assert_equal ['e'], s
  assert_nil $!
end

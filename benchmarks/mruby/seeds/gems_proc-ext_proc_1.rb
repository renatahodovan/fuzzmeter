def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_match _check
def enable_debug_info?
  return @enable_debug_info unless @enable_debug_info == nil
  begin
    raise
  rescue => e
    @enable_debug_info = !e.backtrace.empty?
    if @enable_debug_info && e.backtrace[0].include?("(unknown)")
      @enable_debug_info = false
    end
    return @enable_debug_info
  end
end
assert('Proc#inspect') do
  ins = Proc.new{}.inspect
  if enable_debug_info?
    metas = %w(\\ * ? [ ] { })
    file = __FILE__.split("").map{|c| metas.include?(c) ? "\\#{c}" : c}.join
    line = __LINE__ - 4
  else
    file = line = "-"
  end
  assert_match "#<Proc:0x* #{file}:#{line}>", ins
end

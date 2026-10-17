medium_gap = function()
  pause(word_length)
end
pause = function(duration)
  tmr.delay(tmr.SYS_TIMER, duration)
end
sequence = function(codes)
  if codes then
    for _,f in ipairs(codes) do
      f()
      inter_element_gap()
    end
    short_gap()
  end
end
short_gap = function()
  pause(dah_length)
end

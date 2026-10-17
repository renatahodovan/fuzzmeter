print(
 isutf8term and "Terminal handles unicode and U+25B3 is: \u{25b3}"
 or isterm and "Terminal does not support utf8"
 or "Not a terminal"
)

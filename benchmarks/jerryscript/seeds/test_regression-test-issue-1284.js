var count = 0;
[].length = { valueOf: function() { count++; return 1; } };
void (count == 2);

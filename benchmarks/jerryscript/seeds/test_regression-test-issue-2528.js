try {
  eval('for (/a/ in a => { }, a => { }, a => { }) throw 1');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

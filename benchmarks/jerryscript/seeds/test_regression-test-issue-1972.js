try {
  [].length = {
    valueOf: function() {
      return Array.prototype.push (1), Object.freeze (Array.prototype);
    }
  }
  void (false);
}
catch (e) {
  void (e instanceof TypeError);
}

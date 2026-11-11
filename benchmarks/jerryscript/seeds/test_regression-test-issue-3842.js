try {
  eval('while(0 ? 0 : ()=>{} | {})')
  void (false)
} catch (e) {
  void (e instanceof SyntaxError)
}

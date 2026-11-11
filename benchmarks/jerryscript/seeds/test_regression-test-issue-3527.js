function assertThrows(src) {
  try {
    eval(src);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

assertThrows(`function $({
  $: {
      [$.$]
  }
}) {}`);

assertThrows(`function $({
  $: {
      [$]
  }
}) {}`);

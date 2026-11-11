var B = class {}
eval = class extends B {}

try {
  eval();
  void (false);
} catch (e) {
  void (e instanceof TypeError);
}

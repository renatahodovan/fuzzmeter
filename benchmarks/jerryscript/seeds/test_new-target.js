function null_target () {
  void (new.target === undefined);
}

function demo () {
  null_target ();
  return new.target;
}

void (demo () === undefined);
void ((new demo ()) === demo);

/* new.target is only valid inside functions */
try {
  eval ("new.target");
  void (false);
} catch (ex) {
  void (ex instanceof SyntaxError);
}

try {
  var eval_other = eval;
  eval_other ("new.target");
  void (false);
} catch (ex) {
  void (ex instanceof SyntaxError);
}

/* test with arrow function */
var arrow_called = false;
function arrow () {
    void (new.target === arrow);
    var mth = () => { return new.target; }
    void (mth () === arrow);
    arrow_called = true;
}

new arrow ();
void (arrow_called === true);

/* test unary operation */
var f_called = false;
function f () {
  void (isNaN (-new.target));
  f_called = true;
}

new f ();
void (f_called === true);

/* test property access */
function fg (callback_object) {
  callback_object.value = new.target.value;
}

fg.value = 22;

var test_obj = {};
new fg (test_obj);

void (test_obj.value === 22);


/* test new.target with eval */
function eval_test () {
  var target = eval ("new.target");
  void (target === eval_test);
}

new eval_test ();

function eval_eval_test () {
  var target = eval ('eval("new.target")');
  void (target === eval_eval_test);
}

new eval_eval_test ();

/* new.target is only valid in direct eval */
function eval_test_2 () {
  var ev = eval;
  try {
    ev ("new.target");
    void (false);
  } catch (ex) {
    void (ex instanceof SyntaxError);
  }
}

new eval_test_2 ();

function eval_test_3 () {
  var ev = eval;
  try {
    eval ("ev ('new.target')");
    void (false);
  } catch (ex) {
    void (ex instanceof SyntaxError);
  }
}

new eval_test_3 ();

/* test assignment of the "new.target" */
function expect_syntax_error (src)
{
  try {
    eval (src);
    void (false);
  } catch (ex) {
    void (ex instanceof SyntaxError);
  }
}

expect_syntax_error ("function assign () { new.target = 3; }");
expect_syntax_error ("function assign () { new.target += 3; }");
expect_syntax_error ("function assign () { new.target *= 3; }");
expect_syntax_error ("function assign () { new.target -= 3; }");
expect_syntax_error ("function assign () { new.target |= 3; }");
expect_syntax_error ("function assign () { new.target &= 3; }");

expect_syntax_error ("function assign () { new.target++; }");
expect_syntax_error ("function assign () { ++new.target; }");
expect_syntax_error ("function assign () { new.target--; }");
expect_syntax_error ("function assign () { --new.target; }");

expect_syntax_error ("function synt () { new....target; }");

function delete_test () {
  void ((delete new.target) === true);
}

new delete_test ();

function binary_test_1 () {
    /*/ new.target is converted to string */
    var str = (new.target + 1);
    void (str.substring(0, 8) === "function"
            && str.substring(str.length - 2, str.length) === "}1");
}
function binary_test_2 () { void (isNaN (new.target - 3)); }
function binary_test_3 () { void (isNaN (new.target * 2)); }
function binary_test_4 () { void (isNaN (new.target / 4)); }

new binary_test_1 ();
new binary_test_2 ();
new binary_test_3 ();
new binary_test_4 ();

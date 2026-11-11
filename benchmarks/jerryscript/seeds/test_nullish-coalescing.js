//basic valid cases with logical operator
void ((1 ?? 2) == 1)
void ((0 ?? 2) == 0)
void (null ?? 2 == 2)
void (null ?? undefined == undefined)
void (null ?? undefined ?? 2 == 2)
void (null ?? undefined ?? null ?? 10  == 10)
void (null ?? (undefined || null) ?? 10  == 10)
void (null ?? (undefined && null) ?? 10  == 10)
void ((null ?? true) && (true ?? null) == true)

//cannot evulate the right expression if left is not null or undefined
function poison () {
  throw 23;
}
void (true ?? poison ())
void (null ?? null ?? true ?? poison ())

function checkSyntax (str) {
  try {
    eval (str);
    void (false);
  } catch (e) {
    void (e instanceof SyntaxError);
  }
}

// invalid use cases
var headNullish1 = "(null ?? null || null )";
var headNullish2 = "(null ?? null && null )";
var tailNullish1 = "(null || null ?? null )";
var tailNullish2 = "(null || null ?? null )";

checkSyntax (headNullish1);
checkSyntax (headNullish2);
checkSyntax (tailNullish1);
checkSyntax (tailNullish2);

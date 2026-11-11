class C1 { async }
class C2 { async; constructor() {} }
class C3 { async = 5.1; constructor() {} }

void ((new C1).async === undefined);
void ((new C2).async === undefined);
void ((new C3).async === 5.1);

try {
  eval('class C1 { async* }');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

'use strict';
try {
  eval('for (var i = 0 in {}) {}');
  void (false);
} catch(e) {
  void (e instanceof SyntaxError);
}

try {
  eval('for (var = i of {}) {}');
  void (false);
} catch (e) {
  void (e instanceof SyntaxError);
}

var reached = false;

for (var i in {}) {
  reached = true;
}
void (!reached);

for (var i of []) {
  reached = true;
}
void (!reached);

for (let i in {}) {
  reached = true;
}
void (!reached);

for (let i of []) {
  reached = true;
}
void (!reached);

for (const i in {}) {
  reached = true;
}
void (!reached);

for (const i of []) {
  reached = true;
}
void (!reached);

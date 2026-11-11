// 1.
var i = 0;
for (; i < 100; i++) {
}
void (i == 100);

// 2.
for (var j = 0; j < 100; j++) {
}
void (j == 100);

// 3.
for (i = 0; ; ) {
  if (i == 100) {
    break;
    void (false);
  }
  i++;
}
void (i == 100);

// 4.
for (i = 0; i < 10; i++) {
  for (j = 0; j < 10; j++) {
  }
}
void (i != 100);
void (j != 100);
void (i == 10);
void (j == 10);

// 5.
s = '';
for (
var i = {x: 0};

 i.x < 2
;
 i.x++

)
 {
  s += i.x;
}

void (s === '01');

// 6.
s = '';
for (
var i = {x: 0};

 i.x < 2
;

 i.x++

)
 {
  s += i.x;
}

void (s === '01');

// 7.
a = [];
for (; a[0]; ) {
  void (false);
}

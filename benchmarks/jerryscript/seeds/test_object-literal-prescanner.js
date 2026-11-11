switch (true) {
default:
  var obj = {
    value: 0,
    set
      member
      (x)
    {
      // Multiple statements.
      this.value = x + 4;
      this.value += 2;
    },
    get"member"() {
      // Multiple statements.
      this.value = this.value + 1;
      return this.value;
    },
    get 3() {
      return 3;
    }
  }
}

obj["member"] = 10;
void (obj.member === 17);
void (obj.member === 18);

void (obj[3] === 3);
void (obj["3"] === 3);

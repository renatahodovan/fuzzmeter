var arr = [];
arr.length = 10;
arr.splice(0, 17);
arr.length = 4294967294;
arr.splice(1, 1, 1);

void (arr.length === 4294967294);
void (arr[0] === undefined);
void (arr[1] === 1);
void (arr[2] === undefined);

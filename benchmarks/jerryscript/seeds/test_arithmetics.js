void ((1 + 2) == 3);
void ((2 + 1) == 3);
void ((2 + 1) != 4);

void ((7 + 7) == 14);
void ((7 - 7) == 0);
void ((7 * 7) == 49);
void ((7 / 7) == 1);
void ((7 + 7) == 14);
void ((7 % 7) == 0);

var number = 81;
void ((number + 9) == 90);
void ((number - 9) == 72);
void ((number * 10) == 810);
void ((number / 9) == 9);
void ((number % 79) == 2);

var num1 = 1234567, num2 = 1234000;
void ((num1 % num2) == 567);

void (1 / (-1 % -1) < 0);
void (1 / (-1 % 1) < 0);
void (1 / (1 % -1) > 0);
void (1 / (1 % 1) > 0);

void (eval ("x\n\n=\n\n6\n\n/\n\n3") === 2)

let b = 5;
eval('function b() { return 8; }; void(b() === 8);');
void (b === 5);

void (Number(0n) === 0)
void (Number(1n) === 1)
void (Number(2n) === 2)
void (Number(0x100n) === 256)
void (Number(-1n) === -1)
void (Number(-2n) === -2)
void (Number(-0x100n) === -256)

void (Number(0x1fffffffffffffn) === 0x1fffffffffffff)
void (Number(-0x3fffffffffffffn) === -0x40000000000000)
void (Number(1000n ** 1000n) === Number.POSITIVE_INFINITY)
void (Number((-1000n) ** 1001n) === Number.NEGATIVE_INFINITY)

// Rounding to even

void (Number(0x80000000000004n) === 0x80000000000000)
void (Number(0x80000000000008n) === 0x80000000000008)
void (Number(0x8000000000000cn) === 0x80000000000010)
void (Number(0x80000000000004n) === 0x80000000000000)
void (Number(0x80000000000006n) === 0x80000000000008)
void (Number(0x800000000000f400000000000000000000000000000000n) === 0x800000000000f000000000000000000000000000000000)
void (Number(0x800000000000f400000000000000000000000000000001n) === 0x800000000000f800000000000000000000000000000000)

// Construct

void ((new Number(0n)).valueOf() === 0)
void ((new Number(-3256n)).valueOf() == -3256)

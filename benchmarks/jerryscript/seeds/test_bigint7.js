// Bitwise not

void (~BigInt("0") === -1n)
void (~BigInt("-1") === 0n)

void (~BigInt("0xffffffff") === -0x100000000n)
void (~BigInt("0x100000000") === -0x100000001n)
void (~BigInt("0x10000ffff") === -0x100010000n)
void (~(-BigInt("0xffffffff")) === 0xfffffffen)
void (~(-BigInt("0x100000000")) === 0xffffffffn)
void (~(-BigInt("0x10000ffff")) === 0x10000fffen)

void (~BigInt("0xffffffffffffffff") === -0x10000000000000000n)
void (~BigInt("0xffffffffffffffffffffffffffffffff") === -0x100000000000000000000000000000000n)
void (~BigInt("0x100000000000000000000000000000000") === -0x100000000000000000000000000000001n)
void (~BigInt("0x100000000000000ffffffffffffffffff") === -0x100000000000001000000000000000000n)
void (~(-BigInt("0xffffffffffffffff")) === 0xfffffffffffffffen)
void (~(-BigInt("0xffffffffffffffffffffffffffffffff")) === 0xfffffffffffffffffffffffffffffffen)
void (~(-BigInt("0x100000000000000000000000000000000")) === 0xffffffffffffffffffffffffffffffffn)
void (~(-BigInt("0xffffffffffffff000000000000000000")) === 0xfffffffffffffeffffffffffffffffffn)

// Increase

var a = 0n
void (++a === 1n)
void (a === 1n)

a = -1n
void (++a === 0n)
void (a === 0n)

a = 1n
void (++a === 2n)
void (a === 2n)

a = 0xffffffffn
void (++a === 0x100000000n)
void (a === 0x100000000n)

a = { b:0xffffffffffffffffn }
void (++a.b === 0x10000000000000000n)
void (a.b === 0x10000000000000000n)

a = 0xffffffffffffffffffffffffffffffffn
void (a++ === 0xffffffffffffffffffffffffffffffffn)
void (a === 0x100000000000000000000000000000000n)

a = { b:0x100000000000000ffffffffffffffffffn }
void (a.b++ === 0x100000000000000ffffffffffffffffffn)
void (a.b === 0x100000000000001000000000000000000n)

a = -0x10000000000000001n;
for (var i = 0; i < 1; i++, a++) ;
void (a === -0x10000000000000000n)

a = { b:-0x100000000000001000000000000000000n }
for (var i = 0; i < 1; i++, ++a.b) ;
void (a.b === -0x100000000000000ffffffffffffffffffn)

// Decrease

a = 0n
void (--a === -1n)
void (a === -1n)

a = 1n
void (--a === 0n)
void (a === 0n)

a = -1n
void (--a === -2n)
void (a === -2n)

a = 0x100000000n
void (--a === 0xffffffffn)
void (a === 0xffffffffn)

a = -0xffffffffffffffffn
void (a-- === -0xffffffffffffffffn)
void (a === -0x10000000000000000n)

a = { b:0x10000000000000000n }
void (--a.b === 0xffffffffffffffffn)
void (a.b === 0xffffffffffffffffn)

a = 0x100000000000000000000000000000000n
void (a-- === 0x100000000000000000000000000000000n)
void (a === 0xffffffffffffffffffffffffffffffffn)

a = { b:0x100000000000001000000000000000000n }
void (a.b-- === 0x100000000000001000000000000000000n)
void (a.b === 0x100000000000000ffffffffffffffffffn)

a = 0x10000000000000001n;
for (var i = 0; i < 1; i++, a--) ;
void (a === 0x10000000000000000n)

a = { b:-0x100000000000000ffffffffffffffffffn }
for (var i = 0; i < 1; i++, --a.b) ;
void (a.b === -0x100000000000001000000000000000000n)

void (Number('0x10') === 16);
void (isNaN(Number('+0x10')));
void (isNaN(Number('-0x10')));
void (parseFloat('0x10') === 0);
void (parseFloat('+0x10') === 0);
void (parseFloat('-0x10') === 0);
void (0x10 === 16);
void (+0x10 === 16);
void (-0x10 === -16);

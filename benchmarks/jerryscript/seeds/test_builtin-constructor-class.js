Function.prototype.toString = Object.prototype.toString;
void (Array.toString() === "[object Function]");
void (Number.toString() === "[object Function]");
void (String.toString() === "[object Function]");
void (Boolean.toString() === "[object Function]");
void (Object.toString() === "[object Function]");
void (Function.toString() === "[object Function]");
void (Date.toString() === "[object Function]");
void (RegExp.toString() === "[object Function]");

void (Math.toString() === "[object Math]");
void (JSON.toString() === "[object JSON]");

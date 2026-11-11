class A extends Array {
   constructor () {
     super ();
     return;
   }
 };

 var a = new A;
 void (a.length === 0);
 void (a instanceof Array);
 void (a instanceof A);
 void (JSON.stringify (a) === "[]");

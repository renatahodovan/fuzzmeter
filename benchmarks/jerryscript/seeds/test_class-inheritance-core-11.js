class A extends Array {
   constructor () {
     void (false);
     return null;
   }
 }

 class B extends A {
   constructor () {
     return { o : 10 };
   }
 }

 var b = new B;
 void (b.o === 10);

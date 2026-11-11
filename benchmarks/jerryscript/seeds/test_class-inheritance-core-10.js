class A extends Array {
   constructor () {
     return null;
   }
 }

 class B extends A { }

 try {
   new B;
   void (false);
 } catch (e) {
   void (e instanceof TypeError);
 }

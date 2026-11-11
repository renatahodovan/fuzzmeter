class C {
   static a () {
     return 5;
   }
 }

 class D extends C {
   constructor () {
     super ();
   }
 }

 void (D.a () === 5);

 C.a = function () {
   return 6;
 }

 void (D.a () === 6);

 C = 5;

 void (D.a () === 6);

function isInstanceofTypedArray (instance) {
   void (instance instanceof C);
   void (instance instanceof B);
   void (instance instanceof A);
   void (instance instanceof Uint8Array);
 }

 class A extends Uint8Array {
   f () {
     return 5;
   }
 }

 class B extends A {
   g () {
     return super.f ();
   }
 }

 class C extends B {
   h () {
     return super.g ();
   }
 }

 var c = new C ([1, 2, 3, 4, 5, 6]);

 isInstanceofTypedArray (c);
 void (c.length === 6);
 void (c.f () === 5)
 void (c.g () === 5)
 void (c.h () === 5)

/* TODO: Enable these tests after Symbol has been implemented
 var mapped = c.map ((x) => x * 2);
 isInstanceofTypedArray (mapped);

 for (var i = 0; i < mapped.length; i++) {
   assert (mapped[i] == c[i] * 2);
 }

 var filtered = c.filter ((x) => x > 100);
 isInstanceofTypedArray (filtered);
 assert (filtered.length === 0);

 c.constructor = 5;

 try {
   mapped = c.map ((x) => x * 2);
   assert (false);
 } catch (e) {
   assert (e instanceof TypeError)
 }

 try {
   filtered = c.filter ((x) => x > 100);
   assert (false);
 } catch (e) {
   assert (e instanceof TypeError)
 }
*/

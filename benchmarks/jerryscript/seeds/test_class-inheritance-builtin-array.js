function isInstanceofArray (instance) {
   void (instance instanceof C);
   void (instance instanceof B);
   void (instance instanceof A);
   void (instance instanceof Array);
 }

 class A extends Array {
   f () {
     return 5;
   }
 }

 class B extends A {
   g () {
     return eval ("eval ('super.f ()')");
   }
 }

 class C extends B {
   h () {
     return eval ('super.g ()');
   }
 }

 var c = new C (1, 2, 3, 4, 5, 6);

 isInstanceofArray (c);
 c.push (7);
 void (c.length === 7);
 void (c.f () === 5);
 void (c.g () === 5);
 void (c.h () === 5);

 // Test built-in Array prototype methods
 var mapped = c.map ((x) => x * 2);
 isInstanceofArray (mapped);

 for (var i = 0; i < mapped.length; i++) {
   void (mapped[i] == c[i] * 2);
 }

 var concated = c.concat (c);
 isInstanceofArray (concated);

 for (var i = 0; i < concated.length; i++) {
   void (concated[i] == c[i % (concated.length / 2)]);
 }

 var sliced = c.slice (c);
 isInstanceofArray (sliced);

 for (var i = 0; i < sliced.length; i++) {
   void (sliced[i] == c[i]);
 }

 var filtered = c.filter ((x) => x > 100);
 isInstanceofArray (sliced);
 void (filtered.length === 0);

 var spliced = c.splice (c.length - 1);
 isInstanceofArray (spliced);
 void (spliced.length === 1);
 void (spliced[0] === 7);

 c.constructor = 5;

 try {
   mapped = c.map ((x) => x * 2);
   void (false);
 } catch (e) {
   void (e instanceof TypeError);
 }

 try {
   concated = c.concat (c);
   void (false);
 } catch (e) {
   void (e instanceof TypeError);
 }

 try {
   sliced = c.slice (c);
   void (false);
 } catch (e) {
   void (e instanceof TypeError);
 }

 try {
   filtered = c.filter ((x) => x > 100);
   void (false);
 } catch (e) {
   void (e instanceof TypeError);
 }

 try {
   spliced = c.splice (0);
   void (false);
 } catch (e) {
   void (e instanceof TypeError);
 }

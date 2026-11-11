order = 0;

 var Mixin1 = (superclass) => class extends superclass {
   foo () {
     void (order++ == 1)
     if (super.foo) {
       super.foo ();
     }
   }
 };

 var Mixin2 = (superclass) => class extends superclass {
   foo () {
     void (order++ == 2)
     if (super.foo) {
       void (super.foo () === 5);
     }
   }
 };

 class S {
   foo () {
     void (order++ == 3)
     return 5;
   }
 }

 class C extends Mixin1 (Mixin2 (S)) {
   foo () {
     void (order++ == 0)
     super.foo ();
   }
 }

 new C ().foo ()

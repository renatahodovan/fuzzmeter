try {
	eval("switch(foo){} {}");
	void (false);
} catch (e) {
	void (e instanceof ReferenceError);
}

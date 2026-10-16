/*
 * Copyright (c) 2026 Renata Hodovan, Akos Kiss.
 *
 * Licensed under the BSD 3-Clause License
 * <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
 * This file may not be copied, modified, or distributed except
 * according to those terms.
 */

/*
 * Write the coverage profile of a run that a sanitizer ends.
 *
 * The profile runtime writes its counters at exit, which never comes when a sanitizer reports an
 * error and aborts, so the coverage of a crashing input would be lost, and in a libFuzzer merge also
 * the coverage of every input that the same process ran before it. Every sanitizer report ends with
 * its summary, printed through this weak hook of the sanitizer runtime; overriding it writes the
 * counters up to the error first.
 */

#include <string.h>
#include <unistd.h>

extern int __llvm_profile_write_file(void) __attribute__((weak));

void __sanitizer_report_error_summary(const char *error_summary) {
  if (__llvm_profile_write_file)
    __llvm_profile_write_file();
  (void)!write(2, error_summary, strlen(error_summary));
  (void)!write(2, "\n", 1);
}

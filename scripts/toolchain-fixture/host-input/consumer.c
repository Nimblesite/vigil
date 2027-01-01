// [UI-BOUNDARY]: mechanical C buffer reuse, never application policy.
#include "host-input.h"
#include <stdio.h>
#include <string.h>

static void release_result(const char *value, const char *borrowed) {
#if VIGIL_HAS_STRING_RELEASE
    if (value != borrowed) osprey_release_string(value);
#else
    // Legacy compilers have no release API. The ownership assertions still run.
    (void)value;
    (void)borrowed;
#endif
}

static int copied_control(char *input) {
    const char *value = osprey_copied(input);
    memcpy(input, "xxxx", 5);
    int good = value != input && strcmp(value, "SAFE") == 0;
    printf("copied: %s alias=%d good=%d\n", value, value == input, good);
    release_result(value, input);
    return good;
}

static int retained_input(char *input) {
    osprey_remember(input);
    memcpy(input, "after!", 7);
    const char *value = osprey_remembered();
    int good = value != input && strcmp(value, "before") == 0;
    printf("retained: %s alias=%d good=%d\n", value, value == input, good);
    release_result(value, input);
    return good;
}

static int returned_input(char *input) {
    const char *value = osprey_identity(input);
    memcpy(input, "broken", 7);
    int good = value != input && strcmp(value, "stable") == 0;
    printf("identity: %s alias=%d good=%d\n", value, value == input, good);
    release_result(value, input);
    return good;
}

int main(void) {
    if (osprey_main() != 0) return 2;
    char control[] = "safe", retained[] = "before", returned[] = "stable";
    int copied = copied_control(control);
    int stored = retained_input(retained);
    int identity = returned_input(returned);
    osprey_remember("");
    return copied && stored && identity ? 0 : 1;
}

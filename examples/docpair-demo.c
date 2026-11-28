#include "sdk/exec/demo.h"

/// Add two scores.
///
/// The return value is the total score. Put the cursor on this function and
/// press Space pp, then Space pm to cycle the documentation view.
int add_score(int current, int bonus) {
    /// Keep the total available for the final return.
    int total = current + bonus;
    return total;
}

/// Start the sample.
int main(void) {
    struct DemoLibrary library = {1};
    return add_score(library.version, 2);
}

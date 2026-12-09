#include "InputGuard.h"
#include "EpochGate.h"
#include <cassert>

int main() {
    for (int reason = 0; reason < 5; ++reason) {
        ClimbCandidate candidate;
        ClimbInputState input;
        candidate.Observe(1);
        candidate.Observe(1);
        assert(candidate.Ready());
        switch (reason) {
            case 0: input.available = false; break;
            case 1: input.menuMode = true; break;
            case 2: input.craftingMenu = true; break;
            case 3: input.textInput = true; break;
            case 4: input.usingFurniture = true; break;
        }
        assert(candidate.RejectBlocked(input));
        assert(!candidate.Ready() && candidate.type == -1);
        input = {};
        assert(!candidate.RejectBlocked(input));
        assert(!candidate.Ready()); // Closing the UI cannot resurrect a cached ledge.
        candidate.Observe(2);
        assert(!candidate.Ready());
        candidate.Observe(2);
        assert(candidate.Ready());

        EpochGate gate;
        assert(gate.Claim());
        const int token = gate.serial;
        assert(candidate.Validate(gate, token, true, input));
        assert(gate.busy);
        assert(!candidate.Validate(gate, token - 1, true, input));
        assert(gate.busy); // A stale Papyrus stack cannot release another claim.
        input.textInput = true;
        assert(!candidate.Validate(gate, token, true, input));
        assert(gate.Available());
        assert(!candidate.Ready());
        input = {};
        assert(gate.Claim());
        assert(!candidate.Validate(gate, token, true, input)); // Invalidated cache stays invalid.
        assert(gate.Available());
    }
}

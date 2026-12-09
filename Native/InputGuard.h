#pragma once
#include "EpochGate.h"

// Engine state is sampled at discovery, claim and immediately before activation.
struct ClimbInputState {
    bool available = true;
    bool menuMode = false;
    bool craftingMenu = false;
    bool textInput = false;
    bool usingFurniture = false;

    bool Blocked() const {
        return !available || menuMode || craftingMenu || textInput || usingFurniture;
    }
};

struct ClimbCandidate {
    bool ready = false;
    bool previous = false;
    int type = -1;

    void Clear() { ready = previous = false; type = -1; }
    bool RejectBlocked(const ClimbInputState& input) {
        if (!input.Blocked()) return false;
        Clear();
        return true;
    }
    void Observe(int nextType) {
        previous = ready;
        type = nextType;
        ready = type >= 0;
    }
    bool Ready() const { return ready && previous && type >= 0; }
    bool Validate(EpochGate& gate, int token, bool configured, const ClimbInputState& input) {
        if (!configured || !gate.busy || token != gate.serial) return false;
        if (RejectBlocked(input) || !Ready()) {
            Clear();
            gate.Finish(token);
            return false;
        }
        return true;
    }
};

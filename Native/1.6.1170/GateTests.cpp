#include "EpochGate.h"
#include <cassert>

int main() {
    EpochGate gate;
    gate.Invalidate();
    assert(gate.Claim());
    const auto old = gate.serial;
    assert(!gate.Claim());
    gate.Finish(old);
    assert(gate.Available());
    gate.pending = true;
    assert(!gate.Claim());
    assert(!gate.Take(old - 1));
    assert(gate.Take(old));
    assert(!gate.Claim());
    gate.Ack(old);
    assert(gate.Available());
    assert(gate.Claim());
    gate.Invalidate();
    assert(gate.Claim());
    gate.Finish(old);
    assert(gate.busy);
    gate.Invalidate();
    gate.pending = true;
    gate.Ack(old);
    assert(gate.pending);
    assert(!gate.Take(old));
    assert(gate.Take(gate.serial));
    for (int i = 0; i < 10000; ++i) {
        gate.Invalidate();
        assert(gate.Claim());
        gate.Finish(gate.serial);
        assert(gate.Available());
    }
}

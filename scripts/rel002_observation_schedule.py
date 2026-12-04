"""Fixed QA schedule; it never grants freshness or starts a request.

Pacing uses the previous challenge's send time. A caller must keep checking its
original last-accepted sample age while this function waits.
"""
import time

CPU_WINDOW_SECONDS = 0.5
CHALLENGE_SPACING_SECONDS = 1.35
LOADED_HEAD_TARGET = 20


def wait_sample_slot(previous_sent, stop, cancelled):
    if previous_sent is not None:
        deadline = previous_sent + CHALLENGE_SPACING_SECONDS
        while time.monotonic() < deadline:
            if stop.is_set() or cancelled():
                return False
            stop.wait(min(0.02, max(0, deadline - time.monotonic())))
    return not stop.is_set() and not cancelled()

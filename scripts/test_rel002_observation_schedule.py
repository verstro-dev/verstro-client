import threading
import unittest
import sys
from pathlib import Path
from unittest import mock
sys.path.insert(0, str(Path(__file__).resolve().parent))
import rel002_observation_schedule as policy


class Tests(unittest.TestCase):
    def test_wait_is_based_on_sent_time_not_after_context(self):
        clock = [0.9]
        stop = threading.Event()
        def wait(seconds):
            clock[0] += seconds
        with mock.patch.object(policy.time, 'monotonic', side_effect=lambda: clock[0]), mock.patch.object(stop, 'wait', side_effect=wait):
            self.assertTrue(policy.wait_sample_slot(0.0, stop, lambda: False))
        self.assertAlmostEqual(clock[0], 1.35)

    def test_stop_or_cancel_never_opens_a_slot(self):
        stop = threading.Event()
        stop.set()
        self.assertFalse(policy.wait_sample_slot(None, stop, lambda: False))
        stop.clear()
        self.assertFalse(policy.wait_sample_slot(None, stop, lambda: True))
        with mock.patch.object(policy.time, 'monotonic', return_value=0.0), mock.patch.object(stop, 'wait', side_effect=lambda _: stop.set()):
            self.assertFalse(policy.wait_sample_slot(0.0, stop, lambda: False))

    def test_cadence_does_not_consume_160_samples_before_normal_deadline(self):
        self.assertGreaterEqual(159 * policy.CHALLENGE_SPACING_SECONDS, 210)


if __name__ == '__main__':
    unittest.main(verbosity=2)

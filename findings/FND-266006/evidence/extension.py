# The two assertions the pinned suite is missing, as they would be added to
# TestFrameworkP521.test_curve. Run against the pin and against each mutant.
import unittest
from p521 import lift_x, P

class TestLiftXGuards(unittest.TestCase):
    def test_off_curve_x_is_rejected(self):
        for x in (3, 5, 7):
            self.assertIsNone(lift_x(x), "lift_x(%d) must reject an x that is not on the curve" % x)

    def test_out_of_range_x_is_rejected(self):
        for x in (P, P + 1, 2**528 - 1):
            self.assertIsNone(lift_x(x), "lift_x must reject x >= P")

if __name__ == "__main__":
    unittest.main()

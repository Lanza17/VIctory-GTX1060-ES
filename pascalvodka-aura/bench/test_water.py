"""Modelo de slice_lit para las máscaras del parche 09. No requiere una GPU."""
import unittest


def reference(bits, zero, last):
    """A zero at index 12 means none of the first twelve words is zero."""
    if bits == 0:
        return False, 0
    reads = 0
    for i in range(12):
        present = (bits >> i) & 1
        reads += present
        word = int(i != zero) if present else 0
        if word == 0:
            return True, reads
    return bool((bits >> 12) & 1) and last, reads


def candidate(bits, zero, last):
    if bits == 0:
        return False, 0
    if (bits & 0xFFF) != 0xFFF:
        return True, 0
    for i in range(12):
        if i == zero:
            return True, i + 1
    return bool((bits >> 12) & 1) and last, 12


def check():
    # High bits only affect bits == 0. The first zero determines whether a
    # twelve-word scan can reach its tail. Later words cannot affect the answer.
    cases = saved = 0
    for upper in (0, 0x2000, 0xFFFFE000):
        for low in range(1 << 13):
            bits = upper | low
            for zero in range(13):
                for last in (False, True):
                    old, a = reference(bits, zero, last)
                    new, b = candidate(bits, zero, last)
                    if old != new or b > a:
                        raise AssertionError((bits, zero, last, old, new, a, b))
                    cases += 1
                    saved = max(saved, a - b)
    if cases != 638976 or saved != 11:
        raise AssertionError((cases, saved))
    return dict(cases=cases, mismatches=0, max_logical_reads_saved=saved)


class WaterTiles(unittest.TestCase):
    def test_slice_lit(self):
        self.assertEqual(check(), dict(cases=638976, mismatches=0, max_logical_reads_saved=11))


if __name__ == "__main__":
    unittest.main()

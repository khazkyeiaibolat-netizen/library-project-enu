"""IIN (ЖСН / ИИН) - the 12-digit Kazakhstan individual identification number.

Structure:  YYMMDD  C  NNNN  K
  YYMMDD  date of birth
  C       century + sex digit: 1/2 = 1800s, 3/4 = 1900s, 5/6 = 2000s; odd = male, even = female
  NNNN    registration serial number
  K       check digit (mod-11 checksum, see _check_digit)

The website uses the IIN as the login name. Passwords are still stored only as salted hashes.
"""
import re
from datetime import date

_W1 = (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)
_W2 = (3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2)
_CENTURY = {"1": 1800, "2": 1800, "3": 1900, "4": 1900, "5": 2000, "6": 2000}


def normalize(value):
    """Keep digits only, so '900101 300 123' and '900101300123' are the same IIN."""
    return re.sub(r"\D", "", value or "")


def _check_digit(first11):
    """Return the check digit for the first 11 digits, or None if no valid digit exists."""
    digits = [int(c) for c in first11]
    r = sum(d * w for d, w in zip(digits, _W1)) % 11
    if r == 10:                                   # second pass with shifted weights
        r = sum(d * w for d, w in zip(digits, _W2)) % 11
    return None if r == 10 else r                 # 10 again -> this number is never issued


def is_valid(value):
    """True if `value` is a well-formed IIN: 12 digits, real birth date, correct check digit."""
    s = value or ""
    if not re.fullmatch(r"\d{12}", s) or s[6] not in _CENTURY:
        return False
    try:
        d = date(_CENTURY[s[6]] + int(s[0:2]), int(s[2:4]), int(s[4:6]))
    except ValueError:
        return False
    if d > date.today():
        return False
    return _check_digit(s[:11]) == int(s[11])


def acceptable(value, strict=False):
    """What the forms accept. By default any 12 digits are fine (so a classmate or teacher can
    type any number); with strict=True the full checksum / birth-date rules of is_valid() apply."""
    value = value or ""
    if strict:
        return is_valid(value)
    return bool(re.fullmatch(r"\d{12}", value))


def make(yymmdd, century_digit, serial=1):
    """Build a valid IIN (used for the demo data and in tests)."""
    while True:
        first11 = "%s%d%04d" % (yymmdd, century_digit, serial)
        k = _check_digit(first11)
        if k is not None:
            return first11 + str(k)
        serial += 1


def mask(value):
    """'900101300123' -> '••••••••0123' for places where the full number is not needed."""
    return "•" * 8 + value[-4:] if value and len(value) == 12 else value or ""

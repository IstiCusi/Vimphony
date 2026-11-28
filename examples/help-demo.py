"""Try K, Space fm and F1 in this buffer; no need to execute the file."""
import math as m
from math import sin as wave


def square(value):
    """Return value squared; this local docstring works without importing the file."""
    return value * value


# Put the cursor on sqrt or wave and press Space fm for pydoc.
# K prefers an attached language server; without one it uses the same resolver.
result = m.sqrt(9)
signal = wave(0)
local_result = square(3)

# F1 opens the configuration guide. q closes it. Space ? searches active keys.

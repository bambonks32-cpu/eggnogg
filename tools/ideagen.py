#!/usr/bin/env python3
"""Draw random word pairs for mod brainstorming, in a way anyone can check.

    python3 tools/ideagen.py eff_large_wordlist.txt [seed-text] [pairs]

Words come from the EFF large diceware list (7,776 words, the list used for
diceware passphrases), in its published order: word n is the one at dice code
n written in base 6 with digits 1-6 (abacus = 11111 ... zoom = 66666).

Dice come from SHA-256: the seed is SHA-256 of the seed text, and roll stream
block k is SHA-256(seed || k as 8 bytes, big endian). Each byte below 252 gives
one die (byte % 6 + 1); bytes 252-255 are skipped so every face is equally
likely. Five dice make one word; two words make one pair. Same seed text, same
list, same output, on any machine.

The list checked for the 2026-12-13 draw: SHA-256
6d557f0693958fb5e650b68b5bee585eb82cf4da32965505c789e924743bc522
(xkcdpass 1.30.0 from PyPI, file xkcdpass/static/eff-long, identical in order
and content to https://www.eff.org/files/2016/07/18/eff_large_wordlist.txt).
"""
import hashlib
import sys


def dice(seed_text):
    seed = hashlib.sha256(seed_text.encode("utf-8")).digest()
    block = 0
    while True:
        for byte in hashlib.sha256(seed + block.to_bytes(8, "big")).digest():
            if byte < 252:
                yield byte % 6 + 1
        block += 1


def main():
    # EFF's own file has "11111<tab>abacus" lines; a words-only copy works too.
    words = [line.split()[-1] for line in open(sys.argv[1], encoding="utf-8") if line.strip()]
    assert len(words) == 7776, "expected the 7,776-word EFF large list"
    seed_text = sys.argv[2] if len(sys.argv) > 2 else "1800773940"
    pairs = int(sys.argv[3]) if len(sys.argv) > 3 else 20
    print("list sha256:", hashlib.sha256(("\n".join(words) + "\n").encode()).hexdigest())
    print("seed text:  ", repr(seed_text))
    print("seed sha256:", hashlib.sha256(seed_text.encode("utf-8")).hexdigest())
    roll = dice(seed_text)
    for n in range(1, pairs + 1):
        drawn = []
        for _ in range(2):
            code = "".join(str(next(roll)) for _ in range(5))
            index = 0
            for digit in code:
                index = index * 6 + (int(digit) - 1)
            drawn.append(f"{code} {words[index]}")
        print(f"{n:2d}. {drawn[0]:<22} + {drawn[1]}")


if __name__ == "__main__":
    main()

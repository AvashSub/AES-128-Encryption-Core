# Independent reference for the AES S-box.
# Method: brute-force the GF(2^8) inverse instead of using the
# generator's walking trick, so the two scripts do not share logic.

def gf_mul(a, b):
    """Multiply two bytes in GF(2^8), modulus x^8 + x^4 + x^3 + x + 1."""
    result = 0
    for i in range(8):
        if (b & 1) == 1:
            result ^= a
        a = a << 1
        if (a & 0x100) != 0:
            a ^= 0x11B
        b = b >> 1
    return result

def gf_inverse(a):
    if a == 0:
        return 0
    for c in range(1, 256):
        if gf_mul(a, c) == 1:
            return c

def affine(x):
    """Affine transform: each output bit is an XOR of 5 input bits, plus 0x63."""
    result = 0
    for i in range(8):
        bit = 0
        for p in [i, (i + 4)%8, (i + 5)%8, (i + 6)%8, (i +7)%8]:
            bit ^= (x>>p) & 1
        bit ^= (0x63 >> i) & 1
        result |= bit << i
    return result

for b in range(256):
    print(f"{affine(gf_inverse(b)):02x}")
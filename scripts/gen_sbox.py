def rotl8(x, s):
    return ((x << s) | (x >> (8 - s))) & 0xFF

sbox = [0] * 256
p = q = 1
while True:
    # multiply p by 3 in GF(2^8)
    p = (p ^ (p << 1) ^ (0x1B if p & 0x80 else 0)) & 0xFF
    # divide q by 3 in GF(2^8)
    q ^= q << 1
    q ^= q << 2
    q ^= q << 4
    q &= 0xFF
    if q & 0x80:
        q ^= 0x09
    # affine transformation, then add the constant 0x63
    x = q ^ rotl8(q, 1) ^ rotl8(q, 2) ^ rotl8(q, 3) ^ rotl8(q, 4)
    sbox[p] = x ^ 0x63
    if p == 1:
        break
sbox[0] = 0x63

for i in range(256):
    print(f"            8'h{i:02x}: out = 8'h{sbox[i]:02x};")

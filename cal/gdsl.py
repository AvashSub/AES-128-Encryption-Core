import struct,sys
def real8(b):
    return int.from_bytes(b[1:8],'big')/2**56*16.0**((b[0]&127)-64)
for f in sys.argv[1:]:
    d=open(f,'rb').read(); i=0; found=set(); layer=None
    while i+4<=len(d):
        n,rt=struct.unpack('>HH',d[i:i+4])
        if n<4: break
        b=d[i+4:i+n]
        if rt==0x0305: print(f.split('/')[-1],'metres per grid unit =',real8(b[8:16]))
        if rt==0x0D02: layer=struct.unpack('>h',b)[0]
        if rt in (0x0E02,0x1602): found.add((layer,struct.unpack('>h',b)[0]))
        i+=n
    print('  layer/type:',' '.join('%d/%d'%x for x in sorted(found)))

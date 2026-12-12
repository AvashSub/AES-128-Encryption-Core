import struct,sys,collections
d=open(sys.argv[1],'rb').read(); i=0; kind=None; layer=None; out=collections.defaultdict(list); box=''
while i+4<=len(d):
    n,rt=struct.unpack('>HH',d[i:i+4])
    if n<4: break
    b=d[i+4:i+n]; i+=n
    if rt in (0x0800,0x0900,0x0C00): kind=rt
    elif rt==0x0D02: layer=struct.unpack('>h',b)[0]
    elif rt==0x1003 and kind:
        v=struct.unpack('>%di'%(len(b)//4),b); x=v[0::2]; y=v[1::2]
        box='%d,%d %dx%d'%(min(x),min(y),max(x)-min(x),max(y)-min(y))
        if kind!=0x0C00: out[layer].append(box)
    elif rt==0x1906: out[layer].append('"%s"@%s'%(b.rstrip(b'\0').decode(),box.split()[0]))
for l in sorted(out): print(l, len(out[l]), '|', '; '.join(out[l][:8]))

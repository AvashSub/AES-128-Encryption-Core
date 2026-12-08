import struct,sys,os,glob
M={1:3,2:2,5:1,6:6,7:4,8:5,15:9,16:10,21:11,22:12,23:13}
unknown=set()
for f in glob.glob(sys.argv[1]+'/*.gds'):
    d=bytearray(open(f,'rb').read()); i=0
    while i+4<=len(d):
        n,rt=struct.unpack('>HH',d[i:i+4])
        if n<4: break
        if rt==0x0D02:
            l=struct.unpack('>h',d[i+4:i+6])[0]
            if l in M: d[i+4:i+6]=struct.pack('>h',M[l])
            elif l!=63: unknown.add(l)
        i+=n
    open(os.path.join(sys.argv[2],os.path.basename(f)),'wb').write(d)
print('cells:',len(glob.glob(sys.argv[2]+'/*.gds')),'unmapped layers:',sorted(unknown))

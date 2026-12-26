from pathlib import Path
import struct,zlib,hashlib,tarfile,sys
def tree(b):
 def u(i):return struct.unpack_from('>I',b,i)[0]
 assert u(0)==0xd00dfeed and u(4)<=len(b)
 i=u(8); strings=u(12);nodes={};path=[]
 while True:
  token=u(i);i+=4
  if token==1:
   j=b.index(0,i);path.append(b[i:j].decode());i=(j+4)&~3
   nodes['/'.join(path)]={}
  elif token==2:path.pop()
  elif token==3:
   n=u(i);p=strings+u(i+4);i+=8
   nodes['/'.join(path)][b[p:b.index(0,p)].decode()]=b[i:i+n];i=(i+n+3)&~3
  elif token==4:continue
  elif token==9:break
  else:raise ValueError(token)
 return nodes
def test(b):
 f=tree(b)
 assert f['/configurations']['default']==b'config@ac04\0'
 cfg=f['/configurations/config@ac04']
 for typ in ['kernel','fdt']:
  p='/images/'+cfg[typ].rstrip(b'\0').decode()
  data=f[p]['data']
  hashes=[v for k,v in f.items() if k.startswith(p+'/hash')]
  assert hashes
  for h in hashes:
   alg=h['algo'].rstrip(b'\0').decode()
   value=struct.pack('>I',zlib.crc32(data)) if alg=='crc32' else hashlib.new(alg,data).digest()
   assert value==h['value']
  print('PASS',p,len(data),'bytes, FIT hashes')
 dt=tree(data)
 assert b'xiaomi,ax3600\0' in dt['']['compatible']
 for name,start,size in [('0:appsbl',0x700000,0x100000),('0:art',0x800000,0x80000),('bdata',0x880000,0x80000),('ubi_kernel',0xa00000,0x23c0000),('rootfs',0x2dc0000,0xd240000)]:
  part,=[v for v in dt.values() if v.get('label')==name.encode()+b'\0']
  assert struct.unpack('>II',part['reg'])==(start,size)
  if name.startswith('0:'):assert 'read-only' in part
  print('PASS',name,hex(start),hex(size),'RO' if 'read-only' in part else '')
 rate,=[int.from_bytes(v['qcom,max-frequency'],'big') for k,v in dt.items() if k.endswith('/nss@40000000')]
 assert rate==1689600000
 print('PASS NSS DT max',rate,'Hz')
 print('Thermal trips',sum('/trips/' in k for k in dt))

def fit_dtb(fit):
    image = tree(fit)
    config = image['/configurations/config@ac04']
    fdt_name = config['fdt'].rstrip(b'\0').decode()
    return tree(image['/images/' + fdt_name]['data'])


baseline = next(Path(sys.argv[1]).glob('*initramfs-uImage.itb')).read_bytes()
expected = fit_dtb(baseline)
expected['/opp-table/opp-1651200000']['opp-supported-hw'] = struct.pack('>I', 3)
for hz in (1843200000, 1920000000, 2208000000):
    expected[f'/opp-table/opp-{hz}']['status'] = b'disabled\0'

candidate = Path(sys.argv[2])
initramfs = next(candidate.glob('*initramfs-uImage.itb')).read_bytes()
with tarfile.open(next(candidate.glob('*sysupgrade.bin'))) as archive:
    kernel = next(entry for entry in archive if entry.name.endswith('/kernel'))
    sysupgrade_fit = archive.extractfile(kernel).read()

for label, fit in (('initramfs', initramfs), ('sysupgrade', sysupgrade_fit)):
    test(fit)
    actual = fit_dtb(fit)
    if actual != expected:
        differing_nodes = sorted(
            name for name in set(actual) | set(expected)
            if actual.get(name) != expected.get(name)
        )
        raise ValueError(f'{label}: unexpected DTS differences at {differing_nodes}')
    available = []
    for path, opp in actual.items():
        if not path.startswith('/opp-table/opp-'):
            continue
        if opp.get('status') == b'disabled\0':
            continue
        if not int.from_bytes(opp['opp-supported-hw'], 'big') & 2:
            continue
        available.append(int.from_bytes(opp['opp-hz'], 'big'))
    assert max(available) == 1651200000
    print(f'PASS {label}: IPQ8071A CPU OPP ceiling 1651200000 Hz')
    print(f'PASS {label}: only CPU OPP properties differ from baseline DTB')

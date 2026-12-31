"""Public point serialization comparison. Only reads Java as text."""
from pathlib import Path
import re

# RFC 5903, section 8.3, initiator public coordinates
x = bytes.fromhex("""0015417E 84DBF28C 0AD3C278 713349DC 7DF153C8 97A1891B D98BAB43 57C9ECBE
 E1E3BF42 E00B8E38 0AEAE57C 2D107564 94188594 2AF5A7F4 601723C4 195D176C ED3E""")
y = bytes.fromhex("""017CAE20 B6641D2E EB695786 D8C94614 6239D099 E18E1D5A 514C739D 7CB4A10A
 D8A78801 5AC405D7 799DC75E 7B7D5B6C F2261A6A 7F150743 8BF01BEB 6CA3926F 9582""")
def constants(filename):
    s = Path(filename).read_text()
    return [int(h,16) for h in re.findall(r'Hex.decodeStrict\("([A-F0-9]+)"\)',s)]
p = constants("SecP521R1FieldElement.java")[0]
a,b = constants("SecP521R1Curve.java")[:2]
assert p == 2**521-1 and a == p-3
width = (p.bit_length()+7)//8
X,Y = map(lambda z:int.from_bytes(z,'big'), (x,y))
assert len(x)==len(y)==width==66 and X<p and Y<p
residue = (Y*Y-X**3-a*X-b)%p
assert residue==0
parity = Y%2
print('width',width,'equation remainder',residue,'y parity',parity)
def prefix_test(data):
    return data[:1] in (b'\x02',b'\x03')
def length_gate(data):
    if not data:
        return 'empty'
    sizes = {0:1,2:1+width,3:1+width,4:1+2*width,6:1+2*width,7:1+2*width}
    if data[0] not in sizes:
        return 'unknown'
    return 'pass length' if len(data)==sizes[data[0]] else 'wrong length'
for tag in (2,3):
    for n in (1,133):
        data = bytes([tag])+bytes(n-1)
        assert prefix_test(data) and length_gate(data)=='wrong length'
        print(data[:1].hex(),n,prefix_test(data),length_gate(data))
compressed = bytes([2+parity])+x
uncompressed = b'\x04'+x+y
hybrid = bytes([6+parity])+x+y
for data in [compressed,uncompressed,hybrid]:
    print(data[:1].hex(),len(data),prefix_test(data),length_gate(data),'matches point encoder',data in (compressed,uncompressed))
assert len(hybrid)==len(uncompressed)==133 and len(compressed)==67
assert hybrid[1:]==uncompressed[1:] and hybrid[0]==6 and hybrid[0]%2==parity
assert length_gate(hybrid)=='pass length' and hybrid not in (compressed,uncompressed)

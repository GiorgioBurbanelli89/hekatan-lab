import sys
hc=float(sys.argv[1]) if len(sys.argv)>1 else 5.0; u=float(sys.argv[2]) if len(sys.argv)>2 else 0.2
mode=sys.argv[3] if len(sys.argv)>3 else 'elastic'
def rng(a,b,s):
    out=[];x=a
    while x<=b+1e-9: out.append(x); x+=s
    return out
xs=rng(0,880,20)+rng(900,960-2*hc,2*hc)+rng(960,1000,hc); ys=rng(0,200,hc)
nx=len(xs); ny=len(ys); nid=lambda i,j:(j)*nx+i+1
els=[]
for j in range(ny-1):
    for i in range(nx-1):
        if xs[i]>=980 and ys[j]<100: continue
        els.append((nid(i,j),nid(i+1,j),nid(i+1,j+1),nid(i,j+1)))
used=sorted({n for e in els for n in e})
L=['*Heading','Petersson 3PB media viga, CPS4, malla identica a Hekatan Lab','*Node']
for j in range(ny):
    for i in range(nx):
        n=nid(i,j)
        if n in set(used) or True: pass
usedset=set(used)
for j in range(ny):
    for i in range(nx):
        n=nid(i,j)
        if n in usedset: L.append(f'{n}, {xs[i]:.6f}, {ys[j]:.6f}')
L.append('*Element, type=CPS4')
for k,e in enumerate(els,1): L.append(f'{k}, {e[0]}, {e[1]}, {e[2]}, {e[3]}')
L.append('*Elset, elset=ALL, generate'); L.append(f'1, {len(els)}, 1')
sup=nid(0,0)
sim=[nid(nx-1,j) for j in range(ny) if ys[j]>=100]
top=[nid(i,ny-1) for i in range(nx) if xs[i]>=980]
def nset(name,l):
    L.append(f'*Nset, nset={name}')
    for k in range(0,len(l),10): L.append(', '.join(map(str,l[k:k+10])))
nset('SUP',[sup]); nset('SIM',sim); nset('TOP',top)
L+=['*Solid Section, elset=ALL, material=C','1.,'.replace('1.,','50.,')]   # espesor 50
L+=['*Material, name=C','*Elastic','30000., 0.2']
if mode=='cdp':
    GF=0.124; ft=3.33
    L+=['*Concrete Damaged Plasticity','36., 0.1, 1.16, 0.6667, 0.0001',
        '*Concrete Compression Hardening','20., 0.','30., 0.002','10., 0.01',
        '*Concrete Tension Stiffening, type=DISPLACEMENT',
        f'{ft}, 0.',f'{ft/3:.5f}, {0.8*GF/ft:.6f}','0.0001, '+f'{3.6*GF/ft:.6f}',
        '*Concrete Tension Damage, type=DISPLACEMENT, compression recovery=1.',
        '0., 0.',f'{1-(1/3):.5f}, {0.8*GF/ft:.6f}','0.9999, '+f'{3.6*GF/ft:.6f}']
L+=['*Step, name=carga, nlgeom=NO'+(', inc=500' if mode=='cdp' else '')]
L+=['*Static'+('' if mode=='elastic' else ''), ('1., 1.' if mode=='elastic' else '0.02, 1., 1e-6, 0.02')]
L+=['*Boundary','SUP, 2, 2','SIM, 1, 1',f'TOP, 2, 2, {-u}']
L+=['*Output, field, variable=PRESELECT','*Element Output, directions=YES','S, E'+(', DAMAGET' if mode=='cdp' else ''),
    '*Node Output','U, RF','*Output, history','*Node Output, nset=TOP','RF2, U2','*End Step']
open(f'pet_{mode}.inp','w').write('\n'.join(L)+'\n')
print(len(els),'elementos',len(used),'nodos')

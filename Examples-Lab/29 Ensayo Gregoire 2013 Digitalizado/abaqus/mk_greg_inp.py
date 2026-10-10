# Probeta Gregoire 2013 en Abaqus 2017 (CPS4, CDP, ley exponencial en desplazamiento). Medio modelo, misma malla que Hekatan Lab.
import sys, numpy as np
hc=float(sys.argv[1]); u=float(sys.argv[2]); name=sys.argv[3]
E=37000.; nu=0.21; ft=3.9; GF=0.085; t=50.
def rng(a,b,s):
    o=[];x=a
    while x<=b+1e-9: o.append(round(x,6)); x+=s
    return o
xs=rng(0,290,10)+rng(300,350,hc); ys=rng(0,200,hc); nx=len(xs); ny=len(ys); nid=lambda i,j:j*nx+i+1
els=[(nid(i,j),nid(i+1,j),nid(i+1,j+1),nid(i,j+1)) for j in range(ny-1) for i in range(nx-1) if not (xs[i]>=350-hc-1e-9 and ys[j]<40)]
used=sorted({n for e in els for n in e}); us=set(used)
L=['*Heading','Gregoire 2013 medio modelo CPS4 CDP exponencial','*Node']
for j in range(ny):
    for i in range(nx):
        if nid(i,j) in us: L.append('%d, %.6f, %.6f'%(nid(i,j),xs[i],ys[j]))
L.append('*Element, type=CPS4')
for k,e in enumerate(els,1): L.append('%d, %d, %d, %d, %d'%((k,)+e))
L+=['*Elset, elset=ALL, generate','1, %d, 1'%len(els)]
ap=nid(xs.index(100.0),0); top=nid(nx-1,ny-1); nm=nid(xs.index(350-hc),0)
sym=[nid(nx-1,j) for j in range(ny) if ys[j]>=40]
def nset(n,l):
    L.append('*Nset, nset='+n)
    for k in range(0,len(l),10): L.append(', '.join(map(str,l[k:k+10])))
nset('AP',[ap]); nset('SYM',sym); nset('TOP',[top]); nset('MOUTH',[nm])
ws=[0,0.02,0.05,0.1,0.2,0.3,0.45,0.6,0.8,1.0,1.4,1.9]
sg=[ft*np.exp(-w*ft/GF) for w in ws]
L+=['*Solid Section, elset=ALL, material=C','%g,'%t,'*Material, name=C','*Elastic','%g, %g'%(E,nu),
    '*Concrete Damaged Plasticity','36., 0.1, 1.16, 0.6667, 0.0001',
    '*Concrete Compression Hardening','21., 0.','42.3, 0.002','10., 0.01',
    '*Concrete Tension Stiffening, type=DISPLACEMENT']+['%.6g, %.6g'%(s,w) for s,w in zip(sg,ws)]
L+=['*Concrete Tension Damage, type=DISPLACEMENT, compression recovery=1.']+['%.6g, %.6g'%(min(0.9999,1-s/ft),w) for s,w in zip(sg,ws)]
L+=['*Step, name=carga, nlgeom=NO, inc=3000','*Static','0.005, 1., 1e-7, 0.005','*Boundary','AP, 2, 2','SYM, 1, 1','TOP, 2, 2, %g'%(-u),
    '*Output, field, variable=PRESELECT','*Node Output','U, RF','*Output, history, frequency=1','*Node Output, nset=TOP','RF2, U2','*Node Output, nset=MOUTH','U1','*End Step']
open(name+'.inp','w').write('\n'.join(L)+'\n'); print(len(els),'elementos; AP',ap,'TOP',top,'MOUTH',nm)

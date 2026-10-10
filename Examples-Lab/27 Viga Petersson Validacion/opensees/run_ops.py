import sys, numpy as np, openseespy.opensees as ops
mode=sys.argv[1] if len(sys.argv)>1 else 'implex'; umax=float(sys.argv[2]); nst=int(sys.argv[3]); out=sys.argv[4]
hc=5.0; E=30000.; nu=0.2; ft=3.33; GF=0.124; t=50.
def rng(a,b,s):
    o=[];x=a
    while x<=b+1e-9: o.append(x); x+=s
    return o
xs=rng(0,880,20)+rng(900,960-2*hc,2*hc)+rng(960,1000,hc); ys=rng(0,200,hc)
nx=len(xs); ny=len(ys); nid=lambda i,j:j*nx+i+1
els=[(nid(i,j),nid(i+1,j),nid(i+1,j+1),nid(i,j+1)) for j in range(ny-1) for i in range(nx-1) if not (xs[i]>=980 and ys[j]<100)]
used=sorted({n for e in els for n in e})
lch=hc; w1=0.8*GF/ft; wu=3.6*GF/ft; x0=ft/E
pts=[(0.,0.),(x0,ft),(x0+w1/lch,ft/3),(x0+wu/lch,1e-4*ft)]
Te=[p[0] for p in pts][1:]; Ts=[p[1] for p in pts][1:]
Td=[0.]+[min(0.99999,1-p[1]/(p[0]*E)) for p in pts[2:]]
Ce=[0.001,0.01,0.05]; Cs=[30.,30.,30.]; Cd=[0.]+[1-s/(x*E) for x,s in zip(Ce[1:],Cs[1:])]
ops.wipe(); ops.model('basic','-ndm',2,'-ndf',2)
for n in used:
    i=(n-1)%nx; j=(n-1)//nx; ops.node(n,xs[i],ys[j])
args=[1,E,nu,'-Te']+Te+['-Ts']+Ts+['-Td']+Td+['-Ce']+Ce+['-Cs']+Cs+['-Cd']+Cd+['-autoRegularization',lch]
if mode=='implex': args+=['-implex','-implexControl',0.05,0.01]
ops.nDMaterial('ASDConcrete3D',*args); ops.nDMaterial('PlaneStress',2,1)
for k,e in enumerate(els,1): ops.element('quad',k,*e,t,'PlaneStress',2)
top=[nid(i,ny-1) for i in range(nx) if xs[i]>=980]
sim=[nid(nx-1,j) for j in range(ny) if ys[j]>=100]
ops.fix(nid(0,0),0,1)
for n in sim: ops.fix(n,1,0)
ops.timeSeries('Linear',1); ops.pattern('Plain',1,1)
for n in top: ops.sp(n,2,-umax)
ops.constraints('Transformation'); ops.numberer('RCM'); ops.system('UmfPack'); ops.test('NormDispIncr',1e-8,60,0)
ops.algorithm('Newton'); ops.integrator('LoadControl',1./nst); ops.analysis('Static')
rows=[]
def P():
    ops.reactions(); return -2*sum(ops.nodeReaction(n,2) for n in top)
for s in range(1,nst+1):
    ok=ops.analyze(1)
    if ok!=0:
        ops.algorithm('KrylovNewton'); ok=ops.analyze(1); ops.algorithm('Newton')
    if ok!=0:
        ops.algorithm('NewtonLineSearch',0.8); ok=ops.analyze(1); ops.algorithm('Newton')
    if ok!=0: print('FALLO en paso',s,'u=',umax*s/nst); break
    rows.append((umax*s/nst,P()))
np.savetxt(out+'_curva.csv',np.array(rows),delimiter=',',fmt='%.6f')
if mode!='implex' or True:
    with open(out+'_S.csv','w') as f:
        for k in range(1,len(els)+1):
            st=ops.eleResponse(k,'material','1','stress') if False else None
            for g in range(1,5):
                r=ops.eleResponse(k,'material',str(g),'stress')
                f.write('%d,%d,%.10g,%.10g,%.10g\n'%(k,g,r[0],r[1],r[2]))
with open(out+'_D.csv','w') as f:
    for k in range(1,len(els)+1):
        dd=[];cw=[]
        for g in range(1,5):
            r=ops.eleResponse(k,'material',str(g),'damage'); dd.append(r[0])
            try: cw.append(ops.eleResponse(k,'material',str(g),'crackWidth')[0])
            except Exception: cw.append(0.)
        f.write('%d,%.8f,%.8f'%(k,np.mean(dd),max(cw))+chr(10))
print('listo',len(rows),'pasos; P final %.2f'%rows[-1][1])

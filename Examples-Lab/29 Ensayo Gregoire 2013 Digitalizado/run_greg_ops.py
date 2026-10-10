# Probeta Gregoire 2013 en OpenSees ASDConcrete3D (juez independiente). Misma malla, mismo medio modelo, ley exponencial en tabla.
import sys, numpy as np, openseespy.opensees as ops
hc=float(sys.argv[1]); umax=float(sys.argv[2]); nst=int(sys.argv[3]); out=sys.argv[4]
E=37000.; nu=0.21; ft=3.9; GF=0.085; t=50.
def rng(a,b,s):
    o=[];x=a
    while x<=b+1e-9: o.append(x); x+=s
    return o
xs=rng(0,290,10)+rng(300,350,hc); ys=rng(0,200,hc)
nx=len(xs); ny=len(ys); nid=lambda i,j:j*nx+i+1
els=[(nid(i,j),nid(i+1,j),nid(i+1,j+1),nid(i,j+1)) for j in range(ny-1) for i in range(nx-1) if not (xs[i]>=350-hc-1e-9 and ys[j]<40)]
used=sorted({n for e in els for n in e})
lch=hc; x0=ft/E
ws=[0,0.02,0.05,0.1,0.2,0.3,0.45,0.6,0.8,1.0,1.4,1.9]    # abertura w (mm)
Te=[x0+w/lch for w in ws]; Ts=[ft*np.exp(-w*ft/GF) for w in ws]
Te=[x0]+Te[1:]; 
Td=[0.]+[min(1-1e-9,1-s/(e*E)) for e,s in zip(Te[1:],Ts[1:])]
Ce=[0.001,0.01,0.05]; Cs=[40.,40.,40.]; Cd=[0.]+[1-s/(x*E) for x,s in zip(Ce[1:],Cs[1:])]
ops.wipe(); ops.model('basic','-ndm',2,'-ndf',2)
for n in used: ops.node(n,xs[(n-1)%nx],ys[(n-1)//nx])
args=[1,E,nu,'-Te']+Te[0:1]+Te[1:]+['-Ts']+Ts[0:1]+Ts[1:]+['-Td']+Td+['-Ce']+Ce+['-Cs']+Cs+['-Cd']+Cd+['-autoRegularization',lch]+(['-implex','-implexControl',0.05,0.01] if len(sys.argv)>5 else [])
# la tabla debe empezar en (x0,ft): quitar el punto w=0 duplicado
Te2=Te[:]; Ts2=Ts[:]; Td2=Td[:]
args=[1,E,nu,'-Te']+Te2+['-Ts']+Ts2+['-Td']+Td2+['-Ce']+Ce+['-Cs']+Cs+['-Cd']+Cd+['-autoRegularization',lch]+(['-implex','-implexControl',0.05,0.01] if len(sys.argv)>5 else [])
ops.nDMaterial('ASDConcrete3D',*args); ops.nDMaterial('PlaneStress',2,1)
for k,e in enumerate(els,1): ops.element('quad',k,*e,t,'PlaneStress',2)
top=nid(nx-1,ny-1); ap=nid(xs.index(100.0),0); nm=nid(xs.index(350-hc),0)
ops.fix(ap,0,1)
for j in range(ny):
    if ys[j]>=40: ops.fix(nid(nx-1,j),1,0)
ops.timeSeries('Linear',1); ops.pattern('Plain',1,1); ops.sp(top,2,-umax)
ops.constraints('Transformation'); ops.numberer('RCM'); ops.system('UmfPack'); ops.test('NormDispIncr',1e-8,60,0)
ops.algorithm('Newton'); ops.integrator('LoadControl',1./nst); ops.analysis('Static')
rows=[]
for s in range(1,nst+1):
    ok=ops.analyze(1)
    if ok!=0: ops.algorithm('KrylovNewton'); ok=ops.analyze(1); ops.algorithm('Newton')
    if ok!=0: ops.algorithm('NewtonLineSearch',0.8); ok=ops.analyze(1); ops.algorithm('Newton')
    if ok!=0: print('FALLO paso',s,'u=',umax*s/nst); break
    ops.reactions(); rows.append((2*abs(ops.nodeDisp(nm,1)), -2*ops.nodeReaction(top,2)/1000.))
a=np.array(rows); np.savetxt(out,a,delimiter=',',fmt='%.6f')
i=a[:,1].argmax(); print('ASD pico %.2f kN a CMOD %.3f mm (%d pasos)'%(a[i,1],a[i,0],len(a)))

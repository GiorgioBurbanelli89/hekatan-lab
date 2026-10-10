# Probeta Gregoire 2013 con el OpenSees.dll COMPILADO DE hekatan-opensees (test/OpenSees.dll, 26-jun-2026), via Tcl (tkinter). Mismo modelo que run_greg_ops.py.
import sys, os, tkinter, numpy as np
os.environ['PATH']='C:/Program Files/GNU Octave/Octave-10.1.0/mingw64/bin;'+os.environ['PATH']
T=tkinter.Tcl(); DLL='C:/Users/j-b-j/Documents/Hekatan Calc 1.0.0/hekatan-opensees/test/OpenSees.dll'; T.eval('load {%s}'%DLL)
def c(*a):
    f=[]
    for x in a:
        f+= [str(v) for v in x] if isinstance(x,(list,tuple)) else [str(x)]
    return T.eval(' '.join(f))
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
args=[1,E,nu,'-Te']+Te+['-Ts']+Ts+['-Td']+Td+['-Ce']+Ce+['-Cs']+Cs+['-Cd']+Cd+(['-implex','-implexControl',0.05,0.01] if len(sys.argv)>5 else [])
c('wipe'); c('model basic -ndm 3 -ndf 3')
NN=len(xs)*len(ys); nid2=lambda n,k: n+k*NN        # k=0: z=0, k=1: z=hc  (cubos de lado hc -> lch = hc, sin envoltorio PlaneStress)
for n in used:
    for k in (0,1): c('node',nid2(n,k),xs[(n-1)%nx],ys[(n-1)//nx],k*hc)
c('nDMaterial ASDConcrete3D',args)
for q,e in enumerate(els,1): c('element stdBrick',q,[nid2(n,0) for n in e]+[nid2(n,1) for n in e],1)
top=nid(nx-1,ny-1); ap=nid(xs.index(100.0),0); nm=nid(xs.index(350-hc),0)
for k in (0,1): c('fix',nid2(ap,k),0,1,0)
for j in range(ny):
    if ys[j]>=40:
        for k in (0,1): c('fix',nid2(nid(nx-1,j),k),1,0,0)
c('fix',nid2(ap,0),0,0,1)                                   # solo un nodo fija uz (cuerpo rigido); el resto queda libre -> tension plana
c('timeSeries Linear 1'); c('pattern Plain 1 1 {'+' '.join('sp %d 2 %g;'%(nid2(top,k),-umax) for k in (0,1))+'}')
c('constraints Transformation'); c('numberer RCM'); c('system ProfileSPD'); c('test NormDispIncr 1e-8 60 0')
c('algorithm Newton'); c('integrator LoadControl',1./nst); c('analysis Static')
rows=[]
for s_ in range(1,nst+1):
    ok=int(c('analyze 1'))
    if ok!=0: c('algorithm KrylovNewton'); ok=int(c('analyze 1')); c('algorithm Newton')
    if ok!=0: c('algorithm NewtonLineSearch 0.8'); ok=int(c('analyze 1')); c('algorithm Newton')
    if ok!=0: print('FALLO paso',s_,'u=',umax*s_/nst); break
    c('reactions'); R=sum(float(c('nodeReaction',nid2(top,k),2)) for k in (0,1))
    rows.append((2*abs(float(c('nodeDisp',nid2(nm,0),1))), -2*R*(t/hc)/1000.))
a=np.array(rows); np.savetxt(out,a,delimiter=',',fmt='%.6f')
i=a[:,1].argmax(); print('ASD(DLL hekatan, bricks) pico %.2f kN a CMOD %.3f mm (%d pasos)'%(a[i,1],a[i,0],len(a)))

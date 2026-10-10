# Un ladrillo en traccion uniaxial con la ley exponencial de Gregoire (ASD): DLL de hekatan-opensees (Tcl) vs openseespy (pip). Mismo material, mismos pasos.
import os, sys, numpy as np, tkinter
os.environ['PATH']='C:/Program Files/GNU Octave/Octave-10.1.0/mingw64/bin;'+os.environ['PATH']
E=37000.; nu=0.21; ft=3.9; GF=0.085; lch=5.; x0=ft/E
ws=[0,0.02,0.05,0.1,0.2,0.3,0.45,0.6,0.8,1.0,1.4,1.9]
Te=[x0+w/lch for w in ws]; Te[0]=x0; Ts=[ft*np.exp(-w*ft/GF) for w in ws]
Td=[0.]+[min(1-1e-9,1-s/(e*E)) for e,s in zip(Te[1:],Ts[1:])]
args=[1,E,nu,'-Te']+Te+['-Ts']+Ts+['-Td']+Td+['-Ce',0.001,0.01,0.05,'-Cs',40.,40.,40.,'-Cd',0.,1-40./(0.01*E),1-40./(0.05*E)]
pts=[(0,0,0),(1,0,0),(1,1,0),(0,1,0),(0,0,1),(1,0,1),(1,1,1),(0,1,1)]   # cubo de lado lch (mm): L=5
L=lch; U=0.05; N=150                                                    # extension total 0.05 mm = 1 % deformacion
def tcl():
    T=tkinter.Tcl(); T.eval('load {C:/Users/j-b-j/Documents/Hekatan Calc 1.0.0/hekatan-opensees/test/OpenSees.dll}')
    T.eval('wipe; model basic -ndm 3 -ndf 3')
    for i,p in enumerate(pts,1): T.eval('node %d %g %g %g'%((i,)+tuple(q*L for q in p)))
    T.eval('nDMaterial ASDConcrete3D '+' '.join(str(a) for a in args))
    T.eval('element stdBrick 1 1 2 3 4 5 6 7 8 1')
    for n in (1,4,5,8): T.eval('fix %d 1 0 0'%n)
    T.eval('fix 1 1 1 1; fix 2 0 1 1; fix 4 1 0 1; fix 5 1 1 0; fix 3 0 0 1; fix 6 0 1 0; fix 7 0 0 0; fix 8 1 0 0')
    return T
T=tcl()
T.eval('timeSeries Linear 1; pattern Plain 1 1 {sp 2 1 %g; sp 3 1 %g; sp 6 1 %g; sp 7 1 %g}'%((U,)*4))
T.eval('constraints Transformation; numberer RCM; system ProfileSPD; test NormDispIncr 1e-10 40 0; algorithm Newton; integrator LoadControl %g; analysis Static'%(1./N))
dll=[]
for s in range(N):
    if int(T.eval('analyze 1'))!=0: print('DLL fallo paso',s+1); break
    T.eval('reactions'); F=sum(float(T.eval('nodeReaction %d 1'%n)) for n in (2,3,6,7))
    dll.append((U*(s+1)/N, F))
import openseespy.opensees as ops
ops.wipe(); ops.model('basic','-ndm',3,'-ndf',3)
for i,p in enumerate(pts,1): ops.node(i,*[q*L for q in p])
ops.nDMaterial('ASDConcrete3D',*args); ops.element('stdBrick',1,1,2,3,4,5,6,7,8,1)
for n,f in {1:(1,1,1),2:(0,1,1),4:(1,0,1),5:(1,1,0),3:(0,0,1),6:(0,1,0),7:(0,0,0),8:(1,0,0)}.items(): ops.fix(n,*f)
ops.timeSeries('Linear',1); ops.pattern('Plain',1,1)
for n in (2,3,6,7): ops.sp(n,1,U)
ops.constraints('Transformation'); ops.numberer('RCM'); ops.system('ProfileSPD'); ops.test('NormDispIncr',1e-10,40,0)
ops.algorithm('Newton'); ops.integrator('LoadControl',1./N); ops.analysis('Static')
pip=[]
for s in range(N):
    if ops.analyze(1)!=0: print('pip fallo paso',s+1); break
    ops.reactions(); pip.append((U*(s+1)/N, sum(ops.nodeReaction(n,1) for n in (2,3,6,7))))
d=np.array(dll); p=np.array(pip); n=min(len(d),len(p))
print('pasos DLL %d  pip %d'%(len(d),len(p)))
print('pico F: DLL %.4f N  pip %.4f N'%(d[:,1].max(),p[:,1].max()))
print('max |dif| relativa a lo largo de la curva: %.3e'%(np.abs(d[:n,1]-p[:n,1]).max()/p[:,1].max()))

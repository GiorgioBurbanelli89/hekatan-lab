import numpy as np, openseespy.opensees as ops, sys
E=30000.; nu=0.2; ft=3.33; GF=0.124; t=50.
def run(h):
    nx=int(round(200/h)); ny=int(round(50/h)); lch=5.0; w1=0.8*GF/ft; wu=3.6*GF/ft; x0=ft/E
    pts=[(x0,ft),(x0+w1/lch,ft/3),(x0+wu/lch,1e-4*ft)]
    Te=[p[0] for p in pts]; Ts=[p[1] for p in pts]; Td=[0.]+[min(0.99999,1-p[1]/(p[0]*E)) for p in pts[1:]]
    Ce=[0.001,0.01,0.05]; Cs=[30.,30.,30.]; Cd=[0.]+[1-s/(x*E) for x,s in zip(Ce[1:],Cs[1:])]
    ops.wipe(); ops.model('basic','-ndm',2,'-ndf',2)
    nid=lambda i,j:j*(nx+1)+i+1
    for j in range(ny+1):
        for i in range(nx+1): ops.node(nid(i,j),200.*i/nx,50.*j/ny)
    # material debil (0.95 ft) en la columna centrada en 100-h/2: tabla escalada
    def mat(tag,s):
        ops.nDMaterial('ASDConcrete3D',tag,E,nu,'-Te',*Te,'-Ts',*[v*s for v in Ts],'-Td',*Td,'-Ce',*Ce,'-Cs',*Cs,'-Cd',*Cd,'-autoRegularization',lch)
    # escalar la ley completa por 0.95: Te se mantiene en x0*0.95 para conservar d=1-s/(xE)
    def matw(tag):
        Te2=[v*0.95 for v in Te[:1]]+Te[1:]; Ts2=[v*0.95 for v in Ts]; 
        Td2=[0.]+[min(0.99999,1-p/(x*E)) for x,p in zip(Te2[1:],Ts2[1:])]
        ops.nDMaterial('ASDConcrete3D',tag,E,nu,'-Te',*Te2,'-Ts',*Ts2,'-Td',*Td2,'-Ce',*Ce,'-Cs',*Cs,'-Cd',*Cd,'-autoRegularization',lch)
    mat(1,1.0); matw(3); ops.nDMaterial('PlaneStress',2,1); ops.nDMaterial('PlaneStress',4,3)
    k=0
    for j in range(ny):
        for i in range(nx):
            k+=1; xc=(200.*i/nx+200.*(i+1)/nx)/2
            ops.element('quad',k,nid(i,j),nid(i+1,j),nid(i+1,j+1),nid(i,j+1),t,'PlaneStress',4 if abs(xc-(100-h/2))<1e-9 else 2)
    ops.fix(nid(0,0),1,1)
    for j in range(1,ny+1): ops.fix(nid(0,j),1,0)
    right=[nid(nx,j) for j in range(ny+1)]
    umax=0.7; nst=700
    ops.timeSeries('Linear',1); ops.pattern('Plain',1,1)
    for n in right: ops.sp(n,1,umax)
    ops.constraints('Transformation'); ops.numberer('RCM'); ops.system('UmfPack'); ops.test('NormDispIncr',1e-8,60,0)
    ops.algorithm('Newton'); ops.integrator('LoadControl',1./nst); ops.analysis('Static')
    U=[0.];Pp=[0.]
    for s in range(1,nst+1):
        ok=ops.analyze(1)
        if ok!=0: ops.algorithm('KrylovNewton'); ok=ops.analyze(1); ops.algorithm('Newton')
        if ok!=0: ops.algorithm('NewtonLineSearch',0.8); ok=ops.analyze(1); ops.algorithm('Newton')
        if ok!=0: break
        ops.reactions(); U.append(umax*s/nst); Pp.append(-sum(ops.nodeReaction(n,1) for n in [nid(0,j) for j in range(ny+1)]))
    U=np.array(U);Pp=np.array(Pp); W=np.trapezoid(Pp,U); Uel=0.5*Pp[-1]**2/(E*50*50/200)
    print('h=%.1f ASDConcrete3D: pico %.0f N | G disipada %.4f N/mm | Pend %.1f | pasos %d'%(h,Pp.max(),(W-Uel)/(50*t),Pp[-1],len(U)-1))
for h in [10.,5.,2.5]: run(h)

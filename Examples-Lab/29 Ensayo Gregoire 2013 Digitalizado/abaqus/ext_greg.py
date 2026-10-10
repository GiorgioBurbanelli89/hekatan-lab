from odbAccess import openOdb
import sys
name=sys.argv[-1]
o=openOdb(name+'.odb'); st=o.steps.values()[0]; h=st.historyRegions
rt=[r for r in h.values() if 'TOP' in r.name or r.name.endswith('N: %s'%0)]
def find(key):
    for r in h.values():
        for k in r.historyOutputs.keys():
            if k.startswith(key) and 'Node' in r.name: yield r,k
rf=[(r,k) for r,k in find('RF2')][0]; um=[(r,k) for r,k in find('U1')][0]
a=rf[0].historyOutputs[rf[1]].data; b=um[0].historyOutputs[um[1]].data
f=open(name+'_curve.csv','w')
for (t1,p),(t2,c) in zip(a,b): f.write('%.6f,%.6f\n'%(2*abs(c),-2*p/1000.))
f.close()

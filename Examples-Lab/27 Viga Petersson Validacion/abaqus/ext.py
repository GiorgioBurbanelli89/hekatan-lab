import sys
from odbAccess import openOdb
nm=sys.argv[1]; o=openOdb(nm+'.odb')
st=o.steps.values()[0]; fr=st.frames[-1]
S=fr.fieldOutputs['S']; out=open(nm+'_S.csv','w')
for v in S.values:
    out.write('%d,%d,%.10g,%.10g,%.10g\n'%(v.elementLabel,v.integrationPoint,v.data[0],v.data[1],v.data[3]))
out.close()
rf=fr.fieldOutputs['RF']; tot=0
for v in rf.values:
    pass
h=st.historyRegions
for k in h.keys():
    if 'Node' in k:
        r=h[k].historyOutputs
        if 'RF2' in r: print(k,'RF2',r['RF2'].data[-1])

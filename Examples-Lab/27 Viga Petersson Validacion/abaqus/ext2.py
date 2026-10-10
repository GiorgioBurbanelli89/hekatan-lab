TOP=[2456, 2457, 2458, 2459, 2460]
from odbAccess import openOdb
o=openOdb('pet_elastic.odb'); fr=o.steps.values()[0].frames[-1]
tot=0.0
for v in fr.fieldOutputs['RF'].values:
    if v.nodeLabel in TOP: tot+=v.data[1]
print('P_abaqus_total',-2*tot)

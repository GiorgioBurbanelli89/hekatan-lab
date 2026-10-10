% Viga de Petersson con el DANO ESCALAR (lazo_dano2): comparacion con el ensayo y con Abaqus
E=30000; nu=0.2; ft=3.33; GF=0.124; t=50; hc=5;
xs=[0:20:900-20, 900:2*hc:960-2*hc, 960:hc:1000]; ys=0:hc:200; nxn=length(xs); nyn=length(ys);
nid=@(i,j) (j-1)*nxn+i; XY=zeros(nxn*nyn,2);
for j=1:nyn, for i=1:nxn, XY(nid(i,j),:)=[xs(i) ys(j)]; end; end
els=zeros(0,4);
for j=1:nyn-1, for i=1:nxn-1
  if xs(i)>=980 && ys(j)<100, continue; end
  els(end+1,:)=[nid(i,j) nid(i+1,j) nid(i+1,j+1) nid(i,j+1)];
end; end
top=[]; for i=1:nxn, if xs(i)>=980, top=[top nid(i,nyn)]; end; end
fixd=[2*nid(1,1)]; for j=1:nyn, if ys(j)>=100, fixd=[fixd; 2*nid(nxn,j)-1]; end; end
us=linspace(0.01,1.5,150);
tic; [PD,dv]=lazo_dano2(XY,els,t,E,nu,ft*ones(size(els,1),1),GF,2,fixd,(2*top)',-1,us,[]); toc
P=-2*PD(:,2); u=PD(:,1);
uab=[0.004 0.049 0.124 0.200 0.274 0.350 0.424 0.500 0.575 0.649 0.724 0.800 0.874 0.950 1.025 1.099 1.175 1.249 1.325 1.400 1.474];
Pab=[17 126 316 491 640 756 838 882 887 848 784 727 679 638 600 564 530 497 464 432 401];
uex=[0 0.138 0.252 0.399 0.447 0.578 0.659 0.748 0.805]; Pex=[0 425 702 800 772 609 490 425 395];
[pm,ip]=max(P); [pa,ia]=max(Pab);
printf('PICO  Lab(dano escalar)=%.0f N a %.2f mm | Abaqus=%.0f N a %.2f mm | experimento ~800 N a 0.40 mm\n',pm,u(ip),pa,uab(ia));
for uu=[0.1 0.2 0.3 0.4 0.5 0.6 0.8 1.0 1.2 1.4]
  if uu<=uex(end), pe=sprintf('%.0f',interp1(uex,Pex,uu)); else pe='-'; end
  printf('u=%.1f  Lab=%.0f  Abaqus=%.0f  exp=%s\n',uu,interp1(u,P,uu),interp1(uab,Pab,uu),pe);
end
cx=zeros(size(els,1),2); for ee=1:size(els,1), cx(ee,:)=mean(XY(els(ee,:),:),1); end; ic=find(dv>0.3);
printf('Grieta: %d elementos d>0.3; x %.0f-%.0f, y %.0f-%.0f; lejos de la entalla (x<900): %d\n',length(ic),min(cx(ic,1)),max(cx(ic,1)),min(cx(ic,2)),max(cx(ic,2)),sum(cx(ic,1)<900));

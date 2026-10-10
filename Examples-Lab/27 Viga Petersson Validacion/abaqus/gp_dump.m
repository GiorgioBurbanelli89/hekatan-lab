% Esfuerzos elasticos por punto de Gauss de la viga de Petersson (u=0.2 mm), mismo codigo que viga_petersson.m
hc=5; E=30000; nu=0.2; t=50; uimp=0.2;
D0=E/(1-nu^2)*[1 nu 0; nu 1 0; 0 0 (1-nu)/2];
xs=[0:20:900-20, 900:2*hc:960-2*hc, 960:hc:1000]; ys=0:hc:200; nxn=length(xs); nyn=length(ys);
nid=@(i,j) (j-1)*nxn+i; XY=zeros(nxn*nyn,2);
for j=1:nyn, for i=1:nxn, XY(nid(i,j),:)=[xs(i) ys(j)]; end; end
els=zeros(0,4); e=0;
for j=1:nyn-1, for i=1:nxn-1
  if xs(i)>=980 && ys(j)<100, continue; end
  e=e+1; els(e,:)=[nid(i,j) nid(i+1,j) nid(i+1,j+1) nid(i,j+1)];
end; end
NE=e; NN=size(XY,1); ng=2*NN; gp=[-1 -1;1 -1;1 1;-1 1]/sqrt(3);
I=zeros(NE*64,1); Jj=I; V0=I; Dof=zeros(NE,8);
for ee=1:NE
  co=XY(els(ee,:),:); Ke=zeros(8);
  for q=1:4
    dN=0.25*[-(1-gp(q,2)) (1-gp(q,2)) (1+gp(q,2)) -(1+gp(q,2)); -(1-gp(q,1)) -(1+gp(q,1)) (1+gp(q,1)) (1-gp(q,1))];
    J=dN*co; dJ=abs(det(J)); dNx=J\dN; B=zeros(3,8);
    for a=1:4, B(1,2*a-1)=dNx(1,a); B(2,2*a)=dNx(2,a); B(3,2*a-1)=dNx(2,a); B(3,2*a)=dNx(1,a); end
    Ke=Ke+B'*D0*B*dJ*t;
  end
  dd=zeros(1,8); for a=1:4, dd(2*a-1:2*a)=[2*els(ee,a)-1 2*els(ee,a)]; end; Dof(ee,:)=dd;
  I((ee-1)*64+1:ee*64)=repmat(dd',8,1); Jj((ee-1)*64+1:ee*64)=reshape(repmat(dd,8,1),[],1); V0((ee-1)*64+1:ee*64)=Ke(:);
end
used=unique(reshape(els,[],1)); usedof=sort([2*used-1; 2*used]);
top=[]; for i=1:nxn, if xs(i)>=980, top=[top nid(i,nyn)]; end; end
fix=[2*nid(1,1)]; for j=1:nyn, if ys(j)>=100, fix=[fix 2*nid(nxn,j)-1]; end; end
fix=[fix 2*top]; free=setdiff(usedof,fix);
K=sparse(I,Jj,V0,ng,ng); U=zeros(ng,1); U(2*top)=-uimp; R=-K*U; U(free)=K(free,free)\R(free);
Rf=K*U; P=-2*sum(Rf(2*top));
fid=fopen('lab_S.csv','w');
for ee=1:NE
  co=XY(els(ee,:),:);
  for q=1:4
    dN=0.25*[-(1-gp(q,2)) (1-gp(q,2)) (1+gp(q,2)) -(1+gp(q,2)); -(1-gp(q,1)) -(1+gp(q,1)) (1+gp(q,1)) (1-gp(q,1))];
    J=dN*co; dNx=J\dN; B=zeros(3,8);
    for a=1:4, B(1,2*a-1)=dNx(1,a); B(2,2*a)=dNx(2,a); B(3,2*a-1)=dNx(2,a); B(3,2*a)=dNx(1,a); end
    s=D0*(B*U(Dof(ee,:)'));
    fprintf(fid,'%d,%d,%.10g,%.10g,%.10g\n',ee,q,s(1),s(2),s(3));
  end
end
fclose(fid);
fprintf('Lab P(u=0.2) = %.6f N (medio modelo x2)\n',P);

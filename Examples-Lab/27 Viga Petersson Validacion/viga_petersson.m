function [PD,XY,els,dv]=viga_petersson(hc)
% =====================================================================================
%  VALIDACION: viga entallada de Petersson (1981), flexion en 3 puntos, hormigon simple.
%  Mismo lazo de dano que el muro de Manabi: Q4 + plasticidad de Rankine en la direccion
%  principal + dano a traccion con BANDA DE FISURA (tamano de elemento) + viscosidad,
%  controlado por desplazamiento. Se modela media viga (simetria).  N, mm, MPa.
%  Datos (Abaqus Benchmarks 3.2.11, que cita a Petersson 1981 y a Rots et al. 1984/85):
%    luz l=2000, canto d=200, espesor b=50, entalla a=100 (a/d=0.5) y ancho e=40 mm,
%    E=30 GPa, nu=0.2, ft=3.33 MPa, GF=124 N/m.
%  Ablandamiento BILINEAL de Petersson: (ft,0) -> (ft/3, 0.8 GF/ft) -> (0, 3.6 GF/ft).
%  Referencia: curva carga-desplazamiento experimental (pico ~0.79 kN a ~0.38 mm).
% =====================================================================================
if nargin<1, hc=5; end
E=30000; nu=0.2; ft=3.33; GF=0.124; t=50; w1=0.8*GF/ft; wu=3.6*GF/ft; umax=1.5; nstep=150; visc=0.0003;
D0=E/(1-nu^2)*[1 nu 0; nu 1 0; 0 0 (1-nu)/2];
xs=[0:20:900-20, 900:2*hc:960-2*hc, 960:hc:1000]; ys=0:hc:200; nxn=length(xs); nyn=length(ys);
nid=@(i,j) (j-1)*nxn+i;
XY=zeros(nxn*nyn,2);
for j=1:nyn, for i=1:nxn, XY(nid(i,j),:)=[xs(i) ys(j)]; end; end
els=zeros(0,4); e=0;
for j=1:nyn-1, for i=1:nxn-1
  if xs(i)>=980 && ys(j)<100, continue; end                % entalla: 40 mm de ancho x 100 mm
  e=e+1; els(e,:)=[nid(i,j) nid(i+1,j) nid(i+1,j+1) nid(i,j+1)];
end; end
NE=e; NN=size(XY,1); ng=2*NN;
gp=[-1 -1;1 -1;1 1;-1 1]/sqrt(3);
Bc=cell(NE,1); Ke0=cell(NE,1); Dof=zeros(NE,8); Ae=zeros(NE,1); Vole=zeros(NE,1);
for ee=1:NE
  co=XY(els(ee,:),:); Ke=zeros(8); vv=0;
  for q=1:4
    dN=shp(gp(q,1),gp(q,2)); J=dN*co; dJ=abs(det(J)); dNx=J\dN;
    Bq=Bm(dNx); Ke=Ke+Bq'*D0*Bq*dJ*t; vv=vv+dJ;
  end
  dN0=shp(0,0); Bc{ee}=Bm((dN0*co)\dN0); Ke0{ee}=Ke; Ae(ee)=vv; Vole(ee)=vv*t;
  dd=zeros(1,8); for a=1:4, dd(2*a-1:2*a)=[2*els(ee,a)-1 2*els(ee,a)]; end; Dof(ee,:)=dd;
end
he=sqrt(Ae);                                                  % tamano del elemento (banda de fisura)
I=zeros(NE*64,1); Jj=I; V0=I;
for ee=1:NE, dd=Dof(ee,:); Ke=Ke0{ee};
  I((ee-1)*64+1:ee*64)=repmat(dd',8,1); Jj((ee-1)*64+1:ee*64)=reshape(repmat(dd,8,1),[],1); V0((ee-1)*64+1:ee*64)=Ke(:);
end
used=unique(reshape(els,[],1)); usedof=sort([2*used-1; 2*used]);
sup=nid(1,1); top=[]; for i=1:nxn, if xs(i)>=980, top=[top nid(i,nyn)]; end; end   % placa de carga (e/2=20 mm)
fix=[2*sup]; for j=1:nyn, if ys(j)>=100, fix=[fix 2*nid(nxn,j)-1]; end; end        % simetria en x=1000
fix=[fix 2*top]; free=setdiff(usedof,fix);
% ---- referencias: experimento (leido del grafico del benchmark, +-3 por ciento) y Abaqus CDP (misma malla y ley) ----
uex=[0 0.138 0.252 0.399 0.447 0.578 0.659 0.748 0.805]; Pex=[0 425 702 800 772 609 490 425 395];
uab=[0.004 0.049 0.124 0.200 0.274 0.350 0.424 0.500 0.575 0.649 0.724 0.800 0.874 0.950 1.025 1.099 1.175 1.249 1.325 1.400 1.474];
Pab=[17 126 316 491 640 756 838 882 887 848 784 727 679 638 600 564 530 497 464 432 401];
figure('Color','w','Position',[60 60 900 560]); colormap(jet(256));
dv=zeros(NE,1); epl=zeros(NE,3); epq=zeros(NE,1); U=zeros(ng,1); dts=1/nstep;
PD=zeros(nstep+1,2);
for st=1:nstep
  uy=-umax*st/nstep;
  for it=1:30
    Vv=V0.*repelem(1-dv,64); K=sparse(I,Jj,Vv,ng,ng);
    Fpl=zeros(ng,1);
    for ee=1:NE, Fpl(Dof(ee,:))=Fpl(Dof(ee,:))+(1-dv(ee))*Vole(ee)*(Bc{ee}'*(D0*epl(ee,:)')); end
    U=zeros(ng,1); U(2*top)=uy; R=Fpl-K*U; U(free)=K(free,free)\R(free);
    dold=dv;
    for ee=1:NE
      sb=D0*(Bc{ee}*U(Dof(ee,:)')-epl(ee,:)');
      savg=(sb(1)+sb(2))/2; rad=sqrt(((sb(1)-sb(2))/2)^2+sb(3)^2); s1=savg+rad;
      th=0.5*atan2(2*sb(3), sb(1)-sb(2));
      if s1>ft
        c=cos(th); s2=sin(th); m=[c*c; s2*s2; 2*c*s2]; dl2=(s1-ft)/(m'*D0*m);
        if dl2>0, epl(ee,:)=epl(ee,:)+(dl2*m)'; epq(ee)=epq(ee)+dl2; end
      end
      w=epq(ee)*he(ee);                                         % abertura de fisura (banda)
      if w<w1, fac=1-(2/3)*w/w1; else fac=max(0,(1/3)*(1-(w-w1)/(wu-w1))); end
      db=min(0.99,1-fac);                                     % bilineal de Petersson, area = GF
      dv(ee)=(dv(ee)+(dts/visc)*db)/(1+dts/visc);
    end
    if max(abs(dv-dold))<1e-3, break; end
  end
  Rf=(K*U-Fpl); PD(st+1,:)=[-uy, -2*sum(Rf(2*top))];
  if mod(st,5)==0
    XYd=XY+15*[U(1:2:end) U(2:2:end)]; cla; hold on;
    patch('Vertices',XYd,'Faces',els,'FaceVertexCData',dv,'FaceColor','flat','EdgeColor','none');
    axis equal; axis([-20 1020 -40 240]); caxis([0 0.99]); colorbar;
    title(sprintf('Viga de Petersson - u=%.2f mm  P=%.0f N  d_{max}=%.2f  (media viga, deformada x15)',-uy,PD(st+1,2),max(dv)));
    drawnow;
  end
end
cla; hold on; colorbar('off'); axis auto;
plot(PD(:,1),PD(:,2),'r-','LineWidth',2); plot(uab,Pab,'b--','LineWidth',1.5); plot(uex,Pex,'ko-','LineWidth',1.5);
legend('Hekatan Lab (lazo propio)','Abaqus CDP (misma malla y ley)','Experimento Petersson 1981','Location','NorthEast');
xlabel('desplazamiento del punto de carga (mm)'); ylabel('carga P (N)'); title('Viga entallada en flexion de 3 puntos'); grid on; drawnow;
[pm,ip]=max(PD(:,2)); [pa,ia]=max(Pab);
fprintf('   u(mm)   Lab(N)   Abaqus(N)   Experimento(N)\n');
for uu=[0.1 0.2 0.3 0.4 0.5 0.6 0.8 1.0 1.2 1.4]
  if uu<=uex(end), pe=sprintf('%.0f',interp1(uex,Pex,uu)); else pe='-'; end
  fprintf('   %.1f     %.0f      %.0f        %s\n',uu,interp1(PD(:,1),PD(:,2),uu),interp1(uab,Pab,uu),pe);
end
cx=zeros(NE,2); for ee=1:NE, cx(ee,:)=mean(XY(els(ee,:),:),1); end; ic=find(dv>0.3);
fprintf('Grieta: %d elementos con d>0.3; x de %.0f a %.0f mm, y de %.0f a %.0f mm (entalla en x=980..1000, y<100)\n',length(ic),min(cx(ic,1)),max(cx(ic,1)),min(cx(ic,2)),max(cx(ic,2)));
fprintf('Elementos con d>0.3 lejos de la entalla (x<900): %d\n',sum(cx(ic,1)<900));
fprintf('Pico Lab = %.0f N a %.2f mm | Abaqus = %.0f N a %.2f mm | experimento ~800 N a 0.40 mm\n',pm,PD(ip,1),pa,uab(ia));
end
function dN=shp(xi,et)
dN=0.25*[-(1-et) (1-et) (1+et) -(1+et); -(1-xi) -(1+xi) (1+xi) (1-xi)];
end
function B=Bm(dNx)
B=zeros(3,8);
for a=1:4, B(1,2*a-1)=dNx(1,a); B(2,2*a)=dNx(2,a); B(3,2*a-1)=dNx(2,a); B(3,2*a)=dNx(1,a); end
end

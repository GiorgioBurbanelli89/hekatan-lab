function [PD,XY,els,dv]=viga_petersson(hc)
% =====================================================================================
%  VALIDACION: viga entallada de Petersson (1981), flexion en 3 puntos, hormigon simple.
%  Modelo de DANO ESCALAR a traccion (tipo Rankine, Oliver 1990) con BANDA DE FISURA
%  (Bazant y Oh 1983): el ablandamiento depende del tamano del elemento para disipar GF.
%  Sin plasticidad: no hay deriva por iteracion. Control por desplazamiento, media viga.
%  Datos (Abaqus Benchmarks 3.2.11, que cita a Petersson 1981 y a Rots et al. 1984/85):
%    luz l=2000, canto d=200, espesor b=50, entalla a=100 y ancho e=40 mm (N, mm, MPa)
%    E=30 GPa, nu=0.2, ft=3.33 MPa, GF=124 N/m; ablandamiento bilineal de Petersson
%    (ft,0) -> (ft/3, 0.8 GF/ft) -> (0, 3.6 GF/ft).
%  Referencia NO verificada (pico ~800 N a ~0.40 mm; sin fuente trazable, ver LEEME_validacion) y Abaqus CDP con la misma malla y ley.
% =====================================================================================
if nargin<1, hc=5; end
E=30000; nu=0.2; ft=3.33; GF=0.124; t=50; w1=0.8*GF/ft; wu=3.6*GF/ft; umax=1.5; nstep=150;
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
Bc=cell(NE,1); Ke0=cell(NE,1); Dof=zeros(NE,8); Ae=zeros(NE,1);
for ee=1:NE
  co=XY(els(ee,:),:); Ke=zeros(8); vv=0;
  for q=1:4
    dN=shp(gp(q,1),gp(q,2)); J=dN*co; dJ=abs(det(J)); dNx=J\dN;
    Bq=Bm(dNx); Ke=Ke+Bq'*D0*Bq*dJ*t; vv=vv+dJ;
  end
  dN0=shp(0,0); Bc{ee}=Bm((dN0*co)\dN0); Ke0{ee}=Ke; Ae(ee)=vv;
  dd=zeros(1,8); for a=1:4, dd(2*a-1:2*a)=[2*els(ee,a)-1 2*els(ee,a)]; end; Dof(ee,:)=dd;
end
he=sqrt(Ae);                                                  % tamano del elemento (banda de fisura)
I=zeros(NE*64,1); Jj=I; V0=I;
for ee=1:NE, dd=Dof(ee,:); Ke=Ke0{ee};
  I((ee-1)*64+1:ee*64)=repmat(dd',8,1); Jj((ee-1)*64+1:ee*64)=reshape(repmat(dd,8,1),[],1); V0((ee-1)*64+1:ee*64)=Ke(:);
end
used=unique(reshape(els,[],1)); usedof=sort([2*used-1; 2*used]);
sup=nid(1,1); top=[]; for i=1:nxn, if xs(i)>=980, top=[top nid(i,nyn)]; end; end   % placa de carga
fix=[2*sup]; for j=1:nyn, if ys(j)>=100, fix=[fix 2*nid(nxn,j)-1]; end; end        % simetria en x=1000
fix=[fix 2*top]; free=setdiff(usedof,fix);
% ---- referencias: curva 'Ref.' SIN FUENTE VERIFICADA (no son datos publicados tabulados; las figuras del benchmark Abaqus 3.2.11 son resultados de Abaqus, no ensayo) y Abaqus CDP (corrida propia: abaqus/pet_cdp.inp, mismo mallado) ----
uex=[0 0.138 0.252 0.399 0.447 0.578 0.659 0.748 0.805]; Pex=[0 425 702 800 772 609 490 425 395];
uab=[0.050 0.120 0.190 0.260 0.330 0.400 0.470 0.540 0.610 0.680 0.750 0.820 0.890 0.960 1.030 1.100 1.170 1.240 1.310 1.380 1.450];
uos=[0.1 0.2 0.3 0.4 0.5 0.6 0.8 1.0 1.2 1.4]; Pos=[255 492 678 799 847 813 657 552 462 374];   % OpenSees ASDConcrete3D (opensees/run_ops.py)
Pab=[128 305 470 612 726 808 856 869 842 784 727 680 637 598 562 528 495 462 430 398 365];
figure('Color','w','Position',[60 60 900 560]); colormap(jet(256));
Upk=zeros(ng,1); dpk=zeros(NE,1); upk=0;
eps0=ft/E; kap_c=eps0*ones(NE,1); dv=zeros(NE,1); PD=zeros(nstep+1,2); nok=0;
for st=1:nstep
  u=umax*st/nstep;
  for it=1:150
    K=sparse(I,Jj,V0.*repelem(1-dv,64),ng,ng)+1e-3*speye(ng);   % + rigidez minima: K nunca es singular al romperse la seccion
    U=zeros(ng,1); U(2*top)=-u; R=zeros(ng,1)-K*U;
    U(free)=K(free,free)\R(free);
    dold=dv; kap=kap_c;
    for ee=1:NE
      sb=D0*(Bc{ee}*U(Dof(ee,:)'));
      s1=(sb(1)+sb(2))/2+sqrt(((sb(1)-sb(2))/2)^2+sb(3)^2);
      kap(ee)=max(kap_c(ee),s1/E);
      if kap(ee)>eps0
        w=(kap(ee)-eps0)*he(ee);                              % abertura de fisura (banda)
        if w<w1, fac=1-(2/3)*w/w1; else fac=max(0,(1/3)*(1-(w-w1)/(wu-w1))); end
        dv(ee)=min(1-1e-9,1-fac*eps0/kap(ee));               % bilineal de Petersson, area = GF
      end
    end
    if max(abs(dv-dold))<1e-4, break; end
  end
  kap_c=kap; Rf=K*U; PD(st+1,:)=[u, -2*sum(Rf(2*top))]; nok=st;
  if PD(st+1,2)>=max(PD(1:st+1,2)), Upk=U; dpk=dv; upk=u; end   % estado en el pico de carga
  if mod(st,5)==0
    XYd=XY+15*[U(1:2:end) U(2:2:end)]; cla; hold on;
    patch('Vertices',XYd,'Faces',els,'FaceVertexCData',dv,'FaceColor','flat','EdgeColor','none');
    axis equal; axis([-20 1020 -40 240]); caxis([0 0.99]); colorbar;
    title(sprintf('Viga de Petersson - u=%.2f mm  P=%.0f N  d_{max}=%.2f  (media viga, deformada x15)',u,PD(st+1,2),max(dv)));
    drawnow;
  end
end
PD=PD(1:nok+1,:);
cx=zeros(NE,2); for ee=1:NE, cx(ee,:)=mean(XY(els(ee,:),:),1); end; ic=find(dv>0.3);
% ---- figura final: viga deformada en el PICO, con HOVER (al pasar el cursor: desplazamientos y dano) ----
ux=Upk(1:2:end); uy=Upk(2:2:end); Hd=zeros(NE,4);
for ee=1:NE, nn=els(ee,:); Hd(ee,:)=[mean(ux(nn)) mean(uy(nn)) mean(sqrt(ux(nn).^2+uy(nn).^2)) dpk(ee)]; end
figure('Color','w','Position',[80 80 1000 520]); colormap(jet(256)); hold on;
% viga COMPLETA: se refleja la media viga respecto a x=1000 (simetria): entalla de 40 mm entera
nn0=size(XY,1); XYc=[XY; 2000-XY(:,1) XY(:,2)]; elc=[els; nn0+els(:,[2 1 4 3])];
uxc=[ux; -ux]; uyc=[uy; uy]; dpc=[dpk; dpk]; Hd=[Hd; -Hd(:,1) Hd(:,2:4)];
patch('Vertices',XYc+15*[uxc uyc],'Faces',elc,'FaceVertexCData',dpc,'FaceColor','flat','EdgeColor','none');
hoverdata(Hd,'u_x (mm)|u_y (mm)|u total (mm)|dano d');
axis equal; axis([-20 2020 -40 240]); caxis([0 0.99]); colorbar;
title(sprintf('Pico: u=%.2f mm, P=%.0f N  (deformada x15)  -  pase el cursor para ver los desplazamientos',upk,max(PD(:,2)))); xlabel('x (mm)'); ylabel('y (mm)');
[pm,ip]=max(PD(:,2)); [pa,ia]=max(Pab);
fprintf('Pico Lab = %.0f N a %.2f mm | Abaqus = %.0f N a %.2f mm | Ref. no verificada ~800 N a 0.40 mm\n',pm,PD(ip,1),pa,uab(ia));
fprintf('   u(mm)   Lab(N)   Abaqus(N)   OpenSees-ASD(N)   Ref.noverif.(N)\n');
for uu=[0.1 0.2 0.3 0.4 0.5 0.6 0.8 1.0 1.2 1.4]
  if uu<=uex(end), pe=sprintf('%.0f',interp1(uex,Pex,uu)); else pe='-'; end
  if uu<=PD(end,1), pl=sprintf('%.0f',interp1(PD(:,1),PD(:,2),uu)); else pl='-'; end
  fprintf('   %.1f     %s      %.0f        %.0f             %s\n',uu,pl,interp1(uab,Pab,uu),interp1(uos,Pos,uu,'linear','extrap'),pe);
end
fprintf('Grieta: %d elementos con d>0.3, x de %.0f a %.0f mm, y de %.0f a %.0f mm (entalla en x=980..1000, y<100)\n',length(ic),min(cx(ic,1)),max(cx(ic,1)),min(cx(ic,2)),max(cx(ic,2)));
fprintf('Elementos con d>0.3 lejos de la entalla (x<900): %d\n',sum(cx(ic,1)<900));
end
function dN=shp(xi,et)
dN=0.25*[-(1-et) (1-et) (1+et) -(1+et); -(1-xi) -(1+xi) (1+xi) (1-xi)];
end
function B=Bm(dNx)
B=zeros(3,8);
for a=1:4, B(1,2*a-1)=dNx(1,a); B(2,2*a)=dNx(2,a); B(3,2*a-1)=dNx(2,a); B(3,2*a)=dNx(1,a); end
end
% ------- HOVER: funciones LOCALES en MATLAB (Hekatan Lab usa su builtin canvas; en MATLAB, estas).
% UN SOLO archivo autocontenido, identico en ambos. Lab NO registra 'hoverdata' (builtin reservado).
function hoverdata(Hd, labels)
labs=strsplit(labels,'|'); ax=gca; fig=gcf; p=findobj(ax,'Type','patch');
if isempty(p), return; end
V=get(p(1),'Vertices'); F=get(p(1),'Faces'); n=size(F,1); cent=zeros(n,2);
for e=1:n, cent(e,:)=mean(V(F(e,:),:),1); end
S.ax=ax; S.cent=cent; S.Hd=Hd; S.labs={labs}; S.h=[]; guidata(fig,S);
set(fig,'WindowButtonMotionFcn',@hd_move);
end
function hd_move(fig, evt)
S=guidata(fig); cp=get(S.ax,'CurrentPoint'); px=cp(1,1); py=cp(1,2);
xl=get(S.ax,'XLim'); yl=get(S.ax,'YLim');
if px<xl(1)||px>xl(2)||py<yl(1)||py>yl(2)
  if ~isempty(S.h)&&ishghandle(S.h), set(S.h,'Visible','off'); end
  return;
end
dd=(S.cent(:,1)-px).^2+(S.cent(:,2)-py).^2; [mn,e]=min(dd);
labs=S.labs{1}; str=cell(1,numel(labs)+1); str{1}=sprintf('x=%.0f  y=%.0f',px,py);
for k=1:numel(labs), str{k+1}=sprintf('%s = %.4g',labs{k},S.Hd(e,k)); end
if isempty(S.h)||~ishghandle(S.h)
  S.h=text(px,py,str,'Parent',S.ax,'BackgroundColor',[.08 .08 .12],'Color','w','FontName','FixedWidth','FontSize',9,'Margin',4,'VerticalAlignment','top','EdgeColor',[.3 .3 .3]);
  guidata(fig,S);
else
  set(S.h,'Position',[px py 0],'String',str,'Visible','on');
end
end

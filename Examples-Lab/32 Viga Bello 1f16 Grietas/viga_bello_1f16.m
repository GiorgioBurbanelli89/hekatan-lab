% Hekatan Lab. Viga de hormigón armado 1φ16 del ensayo de Bello (2014): las grietas salen del cálculo, no se dibujan.
%'{#8ab4f8, centrado, negrita, grande} Viga 1φ16 de Bello (2014): flexión en 4 puntos con banda de fisura
%' La viga 180 × 250 mm con una barra de 16 mm (ρ = 0.53 %, subreforzada) se carga en dos puntos hasta romper. Cada elemento se agrieta cuando su tracción principal pasa f_t, y la grieta sigue la dirección que le marca el propio cálculo. El juez es el ENSAYO: la curva P–Δ medida en la tesis.
%'-----
t0 = tic;
% ======================= 1. DATOS DEL ENSAYO (Bello 2014, Tablas 3-1 y 4-1, Figs. 3-1 y 3-4) =======================
b = 180; h = 250; d = 210;            % sección y peralte efectivo (mm)
xa = 100; xc = 1500; xm = 1750;       % apoyo, carga y centro desde el extremo de la viga (mm); luz 3300, vano de cortante 1400
fc = 37.8;                            % f'c medido de la viga 1φ16 (MPa)
As = 201.1;                           % una barra de 16 mm (mm²)
Es = 200000; fy = 525; fu = 640;      % acero MEDIDO (Fig. 3-4): fluye a 525, meseta hasta 0.025, rotura 640 a 0.15
esh = 0.025; esu = 0.15;
% ======================= 2. HORMIGÓN: fib Model Code 2010 con el f'c medido (NO calibrado) =======================
Ec = 21500*(fc/10)^(1/3);             % módulo tangente inicial (MPa)
nu = 0.2;
ft = 0.30*(fc - 8)^(2/3);             % resistencia media a tracción (MPa)
GF = 73*fc^0.18/1000;                 % energía de fractura (N/mm)
ec1 = 0.0023; eclim = 0.0035;         % deformación en el pico y última a compresión (C30)
kS = Ec*ec1/fc;                       % parámetro de la curva de Sargin
e0 = ft/Ec;                           % deformación a la que se agrieta
% ======================= 3. MALLA: media viga, Q4 de 12.5 × 10 mm, tensión plana, espesor b =======================
xs = 0:12.5:xm; ys = 0:10:h; nx = numel(xs); ny = numel(ys);
nid = @(i,j) (j-1)*nx + i;
NN = nx*ny; ng = 2*NN; XY = zeros(NN,2);
for j = 1:ny, for i = 1:nx, XY(nid(i,j),:) = [xs(i) ys(j)]; end, end
NE = (nx-1)*(ny-1); els = zeros(NE,4); e = 0;
for j = 1:ny-1, for i = 1:nx-1
  e = e + 1; els(e,:) = [nid(i,j) nid(i+1,j) nid(i+1,j+1) nid(i,j+1)];
end, end
D0 = Ec/(1-nu^2)*[1 nu 0; nu 1 0; 0 0 (1-nu)/2];
gp = [-1 -1; 1 -1; 1 1; -1 1]/sqrt(3);
I = zeros(NE*64,1); J = I; V0 = I; Ib = zeros(NE*24,1); Jb = Ib; Vb = Ib; he = zeros(NE,1);
for e = 1:NE
  co = XY(els(e,:),:); Ke = zeros(8); ar = 0;
  for q = 1:4
    dN = shp(gp(q,1),gp(q,2)); Jm = dN*co; dJ = abs(det(Jm)); Bq = Bm(Jm\dN);
    Ke = Ke + Bq'*D0*Bq*dJ*b; ar = ar + dJ;
  end
  dd = reshape([2*els(e,:)-1; 2*els(e,:)],1,8);
  I((e-1)*64+1:e*64) = repmat(dd',8,1); J((e-1)*64+1:e*64) = reshape(repmat(dd,8,1),[],1); V0((e-1)*64+1:e*64) = Ke(:);
  dN0 = shp(0,0); Bc = Bm((dN0*co)\dN0);                 % B en el centro: ahí se mide la grieta
  Ib((e-1)*24+1:e*24) = reshape(repmat((3*e-2:3*e)',1,8),[],1); Jb((e-1)*24+1:e*24) = reshape(repmat(dd,3,1),[],1); Vb((e-1)*24+1:e*24) = Bc(:);
  he(e) = sqrt(ar);                                      % ancho de la banda de fisura (Bažant y Oh 1983)
end
Bg = sparse(Ib, Jb, Vb, 3*NE, ng);                       % deformaciones en el centro de TODOS los elementos: eps = Bg*U
% malla UNIFORME: todos los elementos tienen la misma B en sus 4 puntos de Gauss, así que Ke es LINEAL en las 6
% componentes de D:  Ke = sum D_ij·M_ij. Con eso se arma la rigidez de los 3500 elementos de un golpe, cada uno con su D.
co = XY(els(1,:),:); Mq = zeros(64,6); par = [1 1; 2 2; 3 3; 1 2; 1 3; 2 3];
for q = 1:4
  dN = shp(gp(q,1),gp(q,2)); Jm = dN*co; dJ = abs(det(Jm)); Bq = Bm(Jm\dN);
  for k = 1:6
    a_ = par(k,1); c_ = par(k,2); Mk = Bq(a_,:)'*Bq(c_,:);
    if a_ ~= c_, Mk = Mk + Mk'; end
    Mq(:,k) = Mq(:,k) + Mk(:)*dJ*b;
  end
end
% comprobación de la rigidez vectorizada: sin grieta tiene que dar la Ke elástica de antes, y una grieta SIN abrir
% (dt = 0) girada cualquier ángulo también (un material isótropo no cambia al girarlo)
chk1 = max(abs(reshape(Mq*dmat(zeros(NE,1), zeros(NE,1), zeros(NE,1), 2e-4*ones(NE,1), -1e-4*ones(NE,1), Ec, nu),[],1) - V0))/max(abs(V0));
chk2 = max(abs(reshape(Mq*dmat(zeros(NE,1), zeros(NE,1), 0.3*ones(NE,1), 2e-4*ones(NE,1), -1e-4*ones(NE,1), Ec, nu),[],1) - V0))/max(abs(V0));
% ---- hormigón NO uniforme: f_t de cada elemento con dispersión del fib (f_ctk,0.05 = 0.7·f_ctm → CV = 0.3/1.645 = 18 %) ----
% generador propio (congruencial + Box-Muller) con semilla fija: MATLAB y Lab dan EXACTAMENTE los mismos números
cv = 0.30/1.645; sem = 12345; z = zeros(NE,1);
for e = 1:NE
  sem = mod(1103515245*sem + 12345, 2^31); u1 = (sem + 1)/(2^31 + 1);
  sem = mod(1103515245*sem + 12345, 2^31); u2 = (sem + 1)/(2^31 + 1);
  z(e) = sqrt(-2*log(u1))*cos(2*pi*u2);
end
fte = ft*min(max(1 + cv*z, 0.5), 1.5); e0e = fte/Ec;
% elementos que tocan la placa de carga o la de apoyo: elásticos (allí manda la concentración del rodillo, no el material)
cx = zeros(NE,2); for e = 1:NE, cx(e,:) = mean(XY(els(e,:),:),1); end
elas = (abs(cx(:,1)-xc) <= 25 & cx(:,2) >= h-20) | (abs(cx(:,1)-xa) <= 25 & cx(:,2) <= 20);
% ---- barra de acero con DESLIZAMIENTO: nudos propios (solo ux) unidos al hormigón por resortes de adherencia ----
js = find(abs(ys - (h-d)) < 1e-9); le = xs(2) - xs(1); nbn = nx; nb = nbn - 1;
db = 16; per = pi*db;                                    % perímetro de la barra
dofb = 2*NN + (1:nbn)';                                  % gdl ux de los nudos de la barra
dofc = 2*arrayfun(@(i) nid(i,js), 1:nbn)' - 1;           % ux del nudo de hormigón con el que adhiere
ba = dofb(1:nb); bb = dofb(2:nbn);
ltr = le*ones(nbn,1); ltr([1 nbn]) = le/2;               % longitud tributaria de cada resorte
% ley de adherencia fib Model Code 2010 (Tabla 6.1-1, arrancamiento, buena adherencia): τ(s)
fck = fc - 8; alf = 0.4;
tPO = 2.5*sqrt(fck);                                     % arrancamiento (confinado por estribos): s1 = 1, s2 = 2, s3 = 8 mm, τf = 0.4·τmax
% hendimiento SIN estribos (tramo central): ec. 6.1-19 del fib, recubrimiento 32 mm abajo y 82 mm de lado
cmin = 40 - 8; cmax = b/2 - 8;
tSP = 6.54*(fck/25)^0.25*(25/db)^0.2*(cmin/db)^0.33*(cmax/cmin)^0.1;
s1SP = 1.0*(tSP/tPO)^(1/alf);                            % donde la rama de subida del arrancamiento llega a τ_split
xb_ = xs(:); conf = xb_ < xc;                            % nudos de barra con estribos alrededor
tmax = tPO*conf + tSP*~conf; s1 = 1.0*conf + s1SP*~conf; s2 = 2.0*conf + s1SP*~conf;
s3 = 8.0*conf + 1.2*~conf; tf = 0.4*tPO*conf;
ng = 2*NN + nbn;
% ---- estribos Ø8 (2 ramas) en los vanos de cortante (Fig. 3-1): barras VERTICALES con adherencia perfecta ----
% la tesis no da la separación: se contaron en la Fig. 3-1 unos 14 en 1400 mm -> s = 100 mm (supuesto)
Aw = 2*pi*8^2/4; sw = 100; xw = 150:sw:xc-50; lw = ys(2) - ys(1);
wa = []; wbb = [];
for x = xw
  i = find(abs(xs - x) < 1e-9);
  for j = 1:ny-1
    if ys(j) >= 30 - 1e-9 && ys(j+1) <= h - 30 + 1e-9, wa = [wa; 2*nid(i,j)]; wbb = [wbb; 2*nid(i,j+1)]; end
  end
end
nw = numel(wa); Ewsec = Es*ones(nw,1); Ew1 = Ewsec; Iw = [wa;wbb;wa;wbb]; Jw = [wa;wbb;wbb;wa];
% ---- apoyos y carga ----
fixd = [];
for i = 1:nx, if abs(xs(i)-xa) <= 12.5+1e-9, fixd = [fixd; 2*nid(i,1)]; end, end      % apoyo: placa de 25 mm, uy = 0
for j = 1:ny, fixd = [fixd; 2*nid(nx,j)-1]; end                                       % simetría en el centro: ux = 0
fixd = [fixd; dofb(nbn)];                                                             % la barra también, en el centro
drv = [];
for i = 1:nx, if abs(xs(i)-xc) <= 12.5+1e-9, drv = [drv; 2*nid(i,ny)]; end, end       % placa de carga de 25 mm: uy impuesto
free = setdiff((1:ng)', [fixd; drv]);
nmid = 2*nid(nx,1);                                      % flecha en el centro, cara inferior (donde estaba el LVDT)
% ======================= 4. ENSAYO: curva P–Δ de la viga 1φ16 (Fig. 4-12, leída del vector del PDF) =======================
De = [0 0.5 1 1.5 2 2.5 3 3.5 4 4.5 5 5.5 6 6.5 7 7.5 8 8.5 9 9.5 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101 102 103 104];
Pe = [0.00 4.48 6.62 7.49 8.58 9.54 9.71 11.00 11.97 12.76 13.55 14.40 15.26 16.23 17.14 18.14 19.15 19.48 20.77 21.86 22.65 24.57 26.06 26.44 26.08 26.20 26.66 26.41 26.46 26.67 26.64 27.22 26.56 26.67 26.94 27.19 27.31 27.36 27.57 27.55 26.89 27.38 27.48 27.56 27.62 27.78 27.82 27.95 28.01 28.10 27.88 28.26 28.37 28.43 28.45 28.01 28.24 28.48 28.58 28.60 28.24 28.72 28.85 28.94 29.01 29.03 29.04 29.17 29.24 29.31 28.82 29.39 29.51 29.58 29.65 29.66 29.81 29.76 29.81 29.77 29.45 29.98 30.09 30.20 30.20 30.31 30.27 30.34 30.43 30.00 30.54 30.67 30.58 30.63 30.72 30.78 30.87 30.82 30.88 30.53 31.00 30.99 31.01 30.99 31.14 31.19 31.16 31.14 31.21 30.89 31.27 31.48 31.32 31.39 30.47];
% ======================= 5. CARGA PASO A PASO (desplazamiento impuesto en la placa de carga) =======================
us = [0.02:0.02:2, 2.1:0.1:20, 20.25:0.25:100];         % IMPL-EX: pasos pequeños, UN sistema por paso
if exist('ucorte','var'), us = us(us <= ucorte); end   % solo para pruebas rápidas
dv = zeros(NE,1); ktc = zeros(NE,1); kcc = zeros(NE,1); Esec = Es*ones(nb,1); sbc = zeros(nbn,1);
PD = zeros(numel(us)+1,3); nok = 0; U = zeros(ng,1); iters = 0; nnc = 0;
% apoyos e imposición de desplazamiento por PENALIZACIÓN: se resuelve el sistema entero sin recortar K(free,free) en cada iteración
pd = [fixd; drv]; pen = 1e6*max(V0); Kpen = sparse(pd, pd, pen*ones(numel(pd),1), ng, ng);
Ibar = [ba;bb;ba;bb]; Jbar = [ba;bb;bb;ba]; Ibo = [dofb;dofc;dofb;dofc]; Jbo = [dofb;dofc;dofc;dofb];
kbo = per*ltr.*tmax.*(0.01./s1).^alf/0.01;               % resorte de adherencia inicial (secante a s = 0.01 mm)
fondo = [0.10 0.09 0.07];
figure('Color',fondo,'Position',[40 40 1150 720]); colormap(jet(256));
crk = false(NE,1); th = zeros(NE,1); ktn = zeros(NE,1); dtv = zeros(NE,1); dcv = zeros(NE,1);
dt1 = dtv; dc1 = dcv; Es1 = Esec; kb1 = kbo; u1 = 0; du1 = 1;  % estado del paso anterior (para extrapolar)
kpt = zeros(NE,1); e1v = zeros(NE,1); e2v = zeros(NE,1);    % grieta ROTATORIA: dirección y deformaciones principales actuales
for st = 1:numel(us)
  u = us(st); du = u - u1;
  % ---- IMPL-EX (Oliver, Huespe y Cante 2008): rigideces EXTRAPOLADAS del paso anterior, un solo sistema ----
  r = du/du1;
  dtx = min(max(dtv + r*(dtv - dt1), 0), 0.9999); dcx = min(max(dcv + r*(dcv - dc1), 0), 0.9999);
  Ex = max(Esec + r*(Esec - Es1), 1); kx = max(kbo + r*(kbo - kb1), 1e-6);
  Dg = dmat(dtx, dcx, th, e1v, e2v, Ec, nu);             % D de cada elemento (6 x NE): grieta rotatoria coaxial
  Wx = max(Ewsec + r*(Ewsec - Ew1), 1)*Aw/lw;
  K = sparse([I; Ibar; Ibo; Iw], [J; Jbar; Jbo; Jw], [reshape(Mq*Dg,[],1); As*Ex/le; As*Ex/le; -As*Ex/le; -As*Ex/le; kx; kx; -kx; -kx; Wx; Wx; -Wx; -Wx], ng, ng);
  F = zeros(ng,1); F(drv) = -u*pen; U = (K + Kpen)\F; Rf = K*U; iters = iters + 1;
  % ---- actualización IMPLÍCITA con las deformaciones obtenidas (se usa en el paso siguiente) ----
  E3 = reshape(Bg*U(1:2*NN), 3, NE); S3 = D0*E3;                           % deformaciones y esfuerzos efectivos
  sm = (S3(1,:)+S3(2,:))/2; rd = sqrt(((S3(1,:)-S3(2,:))/2).^2 + S3(3,:).^2);
  s1p = (sm + rd)'; s2p = (sm - rd)';                                       % esfuerzos principales
  % grieta ROTATORIA (Vecchio y Collins 1986; Rots 1988): la grieta es normal a la deformación principal de tracción
  % ACTUAL; su dirección cambia con la carga, así no hay «bloqueo de esfuerzos» de la grieta fija
  em = (E3(1,:)+E3(2,:))'/2; er = sqrt(((E3(1,:)-E3(2,:))/2).^2 + (E3(3,:)/2).^2)';
  e1v = em + er; e2v = em - er; th = 0.5*atan2(E3(3,:), E3(1,:)-E3(2,:))';   % th = dirección de e1 (normal a la grieta)
  kpt = max(kpt, s1p/Ec); kpt(elas) = 0; crk = kpt > e0e;
  dt1 = dtv; dtv = zeros(NE,1); m = crk;
  dtv(m) = 1 - (e0e(m)./kpt(m)).*exp(-(kpt(m)-e0e(m)).*he(m).*fte(m)/GF);  % ablandamiento exponencial, área = GF
  kcc = max(kcc, -s2p/Ec); kcc(elas) = 0;
  eta = kcc/ec1; sc = fc*(kS*eta - eta.^2)./(1 + (kS-2)*eta); sc = max(sc, 0.1*fc);
  dc1 = dcv; dcv = zeros(NE,1); m = kcc > 1e-7; dcv(m) = max(0, 1 - sc(m)./(Ec*kcc(m)));   % compresión: Sargin (fib 2010)
  dtv = min(dtv, 0.9999); dcv = min(dcv, 0.9999); dv = 1 - (1-dtv).*(1-dcv);
  eb = (U(bb) - U(ba))/le; sb = acero(eb, Es, fy, fu, esh, esu);            % acero
  Es1 = Esec; Esec = Es*ones(nb,1); m = abs(eb) > 1e-9; Esec(m) = sb(m)./eb(m);
  ew = (U(wbb) - U(wa))/lw; sw_ = acero(ew, Es, fy, fu, esh, esu);           % estribos
  Ew1 = Ewsec; Ewsec = Es*ones(nw,1); m = abs(ew) > 1e-9; Ewsec(m) = sw_(m)./ew(m);
  sbc = max(sbc, abs(U(dofb) - U(dofc)));                                   % deslizamiento (historia)
  tb = adher(sbc, tmax, s1, s2, s3, alf, tf); kb1 = kbo; kbo = per*ltr.*tb./max(sbc, 0.01);
  m = sbc < 0.01; kbo(m) = per*ltr(m).*tmax(m).*(0.01./s1(m)).^alf/0.01;
  u1 = u; du1 = du;
  P = -2*sum(Rf(drv))/1000; Dm = -U(nmid);
  PD(st+1,:) = [u P Dm]; nok = st;
  if mod(st,10) == 0 || Dm > 104
    % ---- cuadro: viga ENTERA (se refleja la media viga) coloreada por el daño, y la curva contra el ensayo ----
    XYc = [XY; 2*xm - XY(:,1) XY(:,2)]; Uq = U(1:2*NN); Uc = [Uq(1:2:end) Uq(2:2:end); -Uq(1:2:end) Uq(2:2:end)];
    elc = [els; NN + els(:,[2 1 4 3])];
    subplot(2,1,1); cla; hold on;
    patch('Vertices', XYc + 2*Uc, 'Faces', elc, 'FaceVertexCData', [dv; dv], 'FaceColor', 'flat', 'EdgeColor', 'none');
    xb = [xs, 2*xm - fliplr(xs)]; yb = (h-d) + 2*[U(2*arrayfun(@(i) nid(i,js), 1:nx)); flipud(U(2*arrayfun(@(i) nid(i,js), 1:nx)))]';
    if max(abs(eb)) > fy/Es, cb = [1 0.55 0.1]; else cb = [0.85 0.85 0.85]; end
    plot(xb, yb, '-', 'Color', cb, 'LineWidth', 1.5);
    plot([xa 2*xm-xa], [-12 -12], '^', 'MarkerSize', 9, 'MarkerFaceColor', [0.6 0.6 0.6], 'Color', [0.6 0.6 0.6]);
    axis equal; axis([0 2*xm -60 h+60]); caxis([0 1]); colorbar;
    title(sprintf('Viga 1\\phi16 - P = %.1f kN   \\Delta = %.1f mm   (deformada x2, color = dano d)', P, Dm), 'Color', 'w');
    subplot(2,1,2); cla; hold on; grid on;
    plot(De, Pe, '-', 'Color', [0.95 0.75 0.2], 'LineWidth', 2);
    plot(PD(1:nok+1,3), PD(1:nok+1,2), '-', 'Color', [0.35 0.7 1], 'LineWidth', 2);
    axis([0 110 0 40]); xlabel('\Delta en el centro (mm)'); ylabel('P total (kN)');
    legend('Ensayo (Bello 2014)', 'Hekatan Lab', 'Location', 'southeast');
    drawnow;
  end
  if Dm > 104, break; end
end
PD = PD(1:nok+1,:); T_calc = toc(t0);
% ======================= 6. RESULTADOS CONTRA EL ENSAYO =======================
[Pmax, ipk] = max(PD(:,2)); [Pemax, iek] = max(Pe);
Pl = @(x) interp1(PD(:,3), PD(:,2), x); Pt = @(x) interp1(De, Pe, x);
r5 = Pl(5); r10 = Pl(10); r20 = Pl(20); r50 = Pl(50); r100 = Pl(min(100, PD(end,3)));
e5 = Pt(5); e10 = Pt(10); e20 = Pt(20); e50 = Pt(50); e100 = Pt(100);
ngr = sum(dv > 0.9);
%'-----
%'* Resultados: Hekatan Lab contra el ensayo
%' Comprobación de la rigidez: sin grieta @{chk1}, grieta cerrada girada 0.3 rad @{chk2} (diferencia relativa con la Ke elástica).
%' Datos del hormigón (fib Model Code 2010 con f'c = @{fc} MPa): E_c = @{Ec} MPa, f_t = @{ft} MPa, G_F = @{GF} N/mm. Malla de @{NE} elementos en media viga.
%' Δ = 5 mm:   Lab @{r5} kN   ensayo @{e5} kN
%' Δ = 10 mm:  Lab @{r10} kN   ensayo @{e10} kN
%' Δ = 20 mm:  Lab @{r20} kN   ensayo @{e20} kN
%' Δ = 50 mm:  Lab @{r50} kN   ensayo @{e50} kN
%' Δ = 100 mm: Lab @{r100} kN   ensayo @{e100} kN
%' Carga máxima: Lab @{Pmax} kN a Δ = @{PD(ipk,3)} mm; ensayo @{Pemax} kN a Δ = @{De(iek)} mm.
%' Elementos agrietados (d > 0.9) en media viga: @{ngr}. Pasos @{nok} (un sistema por paso, IMPL-EX), tiempo @{T_calc} s.
function Dg = dmat(dt, dc, th, e1, e2, E, nu)
% D secante de cada elemento en ejes globales (filas: 11 22 33 12 13 23), grieta ROTATORIA coaxial:
% en los ejes principales (1 = normal a la grieta) solo se ablanda la dirección 1; el cortante G12 se toma para que
% esfuerzos y deformaciones sigan siendo coaxiales, G12 = (s1 - s2)/(2 (e1 - e2)); luego D = T'·Dl·T.
NE = numel(th); dn = 1 - dt;
q = 1 - nu^2*dn; a11 = dn*E./q; a12 = nu*dn*E./q; a22 = E./q;
s1 = a11.*e1 + a12.*e2; s2 = a12.*e1 + a22.*e2; de = e1 - e2;
a33 = (a11 - a12)/2; m = abs(de) > 1e-12; a33(m) = (s1(m) - s2(m))./(2*de(m));
c = cos(th); s = sin(th);
T = {c.^2, s.^2, c.*s; s.^2, c.^2, -c.*s; -2*c.*s, 2*c.*s, c.^2 - s.^2};
Dl = {a11, a12, 0*a11; a12, a22, 0*a11; 0*a11, 0*a11, a33};
Dg = zeros(6, NE); par = [1 1; 2 2; 3 3; 1 2; 1 3; 2 3];
for k = 1:6
  i = par(k,1); j = par(k,2); acc = zeros(NE,1);
  for p = 1:3, for r = 1:3, acc = acc + T{p,i}.*Dl{p,r}.*T{r,j}; end, end
  Dg(k,:) = ((1 - dc).*acc)';
end
end
function dN = shp(xi, et)
dN = 0.25*[-(1-et) (1-et) (1+et) -(1+et); -(1-xi) -(1+xi) (1+xi) (1-xi)];
end
function B = Bm(dNx)
B = zeros(3,8);
for a = 1:4, B(1,2*a-1) = dNx(1,a); B(2,2*a) = dNx(2,a); B(3,2*a-1) = dNx(2,a); B(3,2*a) = dNx(1,a); end
end
function t = adher(s, tmax, s1, s2, s3, alf, tf)
% ley de adherencia del fib Model Code 2010 (un juego de parámetros por nudo): sube (s/s1)^alf, meseta, baja recta hasta tf
t = tmax.*(min(s,s1)./s1).^alf; m = s > s2 & s <= s3; t(m) = tmax(m) - (tmax(m)-tf(m)).*(s(m)-s2(m))./(s3(m)-s2(m));
m = s > s3; t(m) = tf(m);
end
function s = acero(e, Es, fy, fu, esh, esu)
% ley del acero medido: elástico, meseta fy hasta esh, endurecimiento parabólico hasta fu en esu
a = abs(e); s = Es*a; s(a > fy/Es) = fy;
m = a > esh; s(m) = fu - (fu-fy)*((esu - min(a(m),esu))/(esu-esh)).^2;
s = sign(e).*s;
end

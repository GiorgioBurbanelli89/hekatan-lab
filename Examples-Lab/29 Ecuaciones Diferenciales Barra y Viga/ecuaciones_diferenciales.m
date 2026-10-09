%% ECUACIONES DIFERENCIALES: de la derivada a la barra y la viga (sin printf ni disp)
%% 1) Barra con carga repartida p:  EA*u'' + p = 0   (u = desplazamiento, x = posicion)
syms x EA p L C1 C2
u2 = -p/EA
u1 = int(u2, x) + C1
u  = int(u1, x) + C2
%% condiciones: empotrada en x=0 (u=0) y libre en x=L (esfuerzo normal N = EA*u' = 0)
C2v = 0
C1v = p*L/EA
ub = subs(subs(u, C2, C2v), C1, C1v)
%% comprobacion: la ecuacion se cumple (debe dar 0) y la punta se mueve p*L^2/(2*EA)
res = simplify(EA*diff(ub, x, 2) + p)
punta = simplify(subs(ub, x, L))
%% 2) Viga con carga repartida q:  EI*y'''' = q
syms EI q
y4 = q/EI
y3 = int(y4, x) + C1
y2 = int(y3, x) + C2
syms C3 C4
y1 = int(y2, x) + C3
y  = int(y1, x) + C4
%% voladizo: y(0)=0, y'(0)=0, M(L)=0 (EI*y''=0), V(L)=0 (EI*y'''=0)
C1v = -q*L/EI
C2v = q*L^2/(2*EI)
C3v = 0
C4v = 0
yb = subs(subs(subs(subs(y, C1, C1v), C2, C2v), C3, C3v), C4, C4v)
res4 = simplify(EI*diff(yb, x, 4) - q)
flecha = simplify(subs(yb, x, L))

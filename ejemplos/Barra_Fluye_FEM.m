% Barra_Fluye_FEM.m — Video 2 de la serie «Abaqus vs Hekatan CAE»
% La misma barra, ahora de acero que fluye: fy = 250 MPa, perfectamente plastico.
% Se estira el extremo 3 mm en 20 incrementos (control por desplazamiento).
% En cada incremento: prueba elastica y, si pasa de fy, retorno a la fluencia.
clear; clc;
L = 1000; A = 100; E = 200000; fy = 250;
n = 20; dmax = 3;
ep = 0;                                   % deformacion plastica acumulada
d = zeros(n+1,1); F = zeros(n+1,1); EP = zeros(n+1,1);
for i = 1:n
    d(i+1) = dmax*i/n;
    eps = d(i+1)/L;                       % deformacion total
    sig = E*(eps - ep);                   % 1) prueba elastica
    fl = abs(sig) - fy;                   % 2) ¿paso la fluencia?
    if fl > 0
        dep = fl/E;                       % 3) retorno: lo que sobra es plastico
        ep = ep + dep*sign(sig);
        sig = fy*sign(sig);
    end
    F(i+1) = sig*A/1000;                  % fuerza en kN
    EP(i+1) = ep;
end
fprintf('  inc   delta(mm)   F(kN)    eps_p\n');
for i = 0:n
    fprintf('%5d %10.3f %8.3f %10.6f\n', i, d(i+1), F(i+1), EP(i+1));
end
fprintf('Cuenta manual: fluye en delta = fy*L/E = %.3f mm con F = fy*A = %.1f kN\n', fy*L/E, fy*A/1000);
fprintf('Al final: eps_p = (3 - 1.25)/1000 = 0.00175 (Abaqus video 2: PE11 = 0.00175)\n');


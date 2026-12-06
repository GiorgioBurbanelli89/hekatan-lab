% Barra_Traccion_FEM.m — Video 1 de la serie «Abaqus vs Hekatan CAE»
% Barra de acero de 1000 mm, area 100 mm2, E = 200000 MPa, jalada con F = 10 kN.
% Elementos finitos: 4 elementos de barra (T2D2 en Abaqus) y 5 nudos.
clear; clc;
L = 1000; A = 100; E = 200000; F = 10000;
ne = 4; nn = ne + 1; le = L/ne;

% 1) rigidez de UN elemento: k = E*A/le
ke = E*A/le * [1 -1; -1 1]

% 2) ensamblaje: cada elemento suma su ke en los nudos que une
K = zeros(nn);
for e = 1:ne
    id = [e e+1];
    K(id,id) = K(id,id) + ke;
end
K

% 3) cargas y apoyos: nudo 1 fijo, F en el ultimo nudo
f = zeros(nn,1); f(nn) = F;
libres = 2:nn;
u = zeros(nn,1);
u(libres) = K(libres,libres) \ f(libres)

% 4) resultados
R = K*u - f;
fprintf('Reaccion en el apoyo: %.1f N\n', R(1));
s = zeros(ne,1);
for e = 1:ne
    s(e) = E*(u(e+1) - u(e))/le;
end
s
fprintf('Cuenta manual: delta = F*L/(E*A) = %.4f mm, sigma = F/A = %.1f MPa\n', F*L/(E*A), F/A);
fprintf('Abaqus (video 1): U1 = 0.5 mm, S11 = 100 MPa\n');


function [Kg, T] = ke_viga3d(p1, p2, E, G, A, J, Iy, Iz, Asy, Asz)
% Viga 3D de Timoshenko (12x12) en ejes globales. Ejes locales de CSI: 1 = de i a j; 3 = Z x 1 (horizontal; X global si la barra es vertical); 2 = 3 x 1.
% Iy = I22 (flexion en el plano 1-3, cortante Asz = As3); Iz = I33 (plano 1-2, cortante Asy = As2).
dx = (p2 - p1)'; L = norm(dx); e1 = dx/L;
ref = [0;0;1]; if abs(e1(3)) > 0.999, ref = [1;0;0]; end
e3 = cross(ref, e1); e3 = e3(:)/norm(e3); e2 = cross(e3, e1); e2 = e2(:);
R = [e1'; e2'; e3'];
fy = 12*E*Iz/(G*Asy*L^2); fz = 12*E*Iy/(G*Asz*L^2);
Kl = zeros(12,12);
Kl([1 7],[1 7]) = E*A/L*[1 -1; -1 1];
Kl([4 10],[4 10]) = G*J/L*[1 -1; -1 1];
a = E*Iz/((1+fy)*L^3);
Kl([2 6 8 12],[2 6 8 12]) = a*[12 6*L -12 6*L; 6*L (4+fy)*L^2 -6*L (2-fy)*L^2; -12 -6*L 12 -6*L; 6*L (2-fy)*L^2 -6*L (4+fy)*L^2];
b = E*Iy/((1+fz)*L^3);
Kl([3 5 9 11],[3 5 9 11]) = b*[12 -6*L -12 -6*L; -6*L (4+fz)*L^2 6*L (2-fz)*L^2; -12 6*L 12 6*L; -6*L (2-fz)*L^2 6*L (4+fz)*L^2];
T = zeros(12,12);
for k = 0:3
  T(3*k+1:3*k+3, 3*k+1:3*k+3) = R;
end
Kg = T'*Kl*T;
end

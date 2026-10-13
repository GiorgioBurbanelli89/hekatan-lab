% Regresion (13-oct-2026, viga de Bello en Lab): tres fallos que solo salian DENTRO de una funcion o con vacios.
% 1) min(vacio, escalar) devolvia nada (i % 0)            -> MATLAB: zeros(0,1)
% 2) s(m) = x con m mascara logica en una FUNCION (JIT)    -> tomaba los 0/1 como posiciones ("index 0", "3 vs 0")
% 3) s = sign(x).*s en una FUNCION (JIT)                    -> hacia producto MATRICIAL ("3x1 * 3x1")
% Valores esperados = MATLAB R2017a.
e = [0.001; -0.002; 0.03]; m = e > 0.025; ok = 0; tot = 0;
v = min(e(m & false), 0.15); tot = tot + 1; ok = ok + (numel(v) == 0 && size(v,1) == 0);
v = max(zeros(0,1), 5);      tot = tot + 1; ok = ok + (numel(v) == 0);
v = min([1;5], [2 0]);       tot = tot + 1; ok = ok + (isequal(size(v), [2 2]) && sum(v(:)) == 3);
s = ley(e);                  tot = tot + 1; ok = ok + (abs(s(1)-200) < 1e-12 && abs(s(2)+400) < 1e-12 && abs(s(3)-534.016) < 1e-9);
s = mascara_vacia(e);        tot = tot + 1; ok = ok + (isequal(s, 2e5*abs(e)));
s = signo(e);                tot = tot + 1; ok = ok + (isequal(s, 2*abs(e)));
fprintf('RESULTADO %d / %d PASS\n', ok, tot);
function s = ley(e)
a = abs(e); s = 2e5*a; s(a > 525/2e5) = 525;
m = a > 0.025; s(m) = 640 - 115*((0.15 - min(a(m),0.15))/0.125).^2;
s = sign(e).*s;
end
function s = mascara_vacia(e)
a = abs(e); s = 2e5*a; m = a > 1; s(m) = 7;
end
function s = signo(x)
s = 2*x; s = sign(x).*s;
end

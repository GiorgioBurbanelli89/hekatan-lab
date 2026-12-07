# Hekatan Lab · El lenguaje

Guía movida del README anterior, sin cambios. Volver a la [portada](../README.md).

Hekatan Lab lee **MATLAB puro**. Todo lo que va fuera de `%` se **ejecuta y se renderiza**; todo lo
que va en `%` es comentario (MATLAB lo ignora) y en Hekatan Lab da **formato al reporte**.

### 1) Código real (fuera de `%`) — se ejecuta y se renderiza

| Escribís | Se ve |
|---|---|
| `x = 2 + 3` | x = 5 |
| `syms x; F = k*u` | F = k·u |
| `sqrt(b^2-4*a*c)` | √(b²−4·a·c) |
| `exp(-3*t)` | e⁻³ᵗ |
| `symsum(1/i^2,i,1,4)` | ∑ … = 205/144 |
| `int(f,x)` · `diff(f,x)` · `limit(...)` | ∫ f dx · d/dx · lim |
| `laplace(f)` · `ilaplace(F)` | ℒ{f} · ℒ⁻¹{F} |
| `solve(a*x^2+b*x+c, x)` | a·x²+b·x+c = 0 ⟹ x |
| `K\F` · `inv(K)*F` | K⁻¹·F |

**Tokens en nombres de variable** (válidos en MATLAB): `sigma_max`→σ_max · `xsup2`→x² ·
`a__b`→fracción a/b · `fprime_c`→f′c · `sqrt`/`bar`/`hat`/`vec`/`dot`/`tilde` → √/x̄/x̂/F⃗/ẋ/x̃ ·
griegas por nombre (`nu`→ν).

### 2) `%` inline — anota la línea de código

| Escribís | Efecto |
|---|---|
| `F = k*u    %@@(2.1)` | número **(2.1)** a la derecha de la ecuación real |
| `x = 2+3    %' resultado` | anotación de texto visible |
| `x = 2+3    %texto` | comentario oculto (código) |

### 3) `%` en línea propia — texto con formato

`%"Título` · `%'texto` · `%'-----` línea · `%'<` / `%'|` / `%'>` alinear ·
`%'*` / `%'/` / `%'_` negrita/itálica/subrayado · `%'{rojo,centro,negrita} texto` bloque de
atributos · `%'\ …` escape · `%'<table>…</table>` HTML crudo.

### 4) `%` directivas de una línea — elementos de libro

| Directiva | Efecto |
|---|---|
| `%#deq sigma = P/A_g @@(2.2)` | ecuación numerada (math + número a la derecha) |
| `%#col a ; b ; c`  (o `%#inl`) | columnas iguales (`'`=texto, sin `'`=ecuación) |
| `%#cen texto/ecuación` | centrado |
| `%#pgb` | salto de página |
| `%#cita McCormac (2011)…` | bibliografía **[N]** auto-numerada |
| `%#fig Descripción` · `%#tab Descripción` | **Figura N.** / **Tabla N.** auto-numerado |
| `%#nota Aclaración` | nota al pie |
| `%#ref Ec. (2.1), pág. 34` | referencia cruzada "(ver …)" |
| `%#img <ruta o data-uri>` | imagen incrustada |

### 5) `%` bloques — abrir … cerrar

| Abre | Cierra | Efecto |
|---|---|---|
| `%#deq` | `%#endeq` | bloque de ecuaciones: la **variable real** adentro se numera/renderiza |
| `%#margen 25` | `%#endmargen` | bloque justificado con márgenes de N mm |
| `%#md` | `%#endmd` | bloque Markdown |
| `%#hide` | `%#show` | ejecuta pero no muestra el render |
| `%#plain` | `%#render` | texto de `disp`/`fprintf` plano ↔ renderizado |
| `%#nogreek` | `%#greek` | nombres literales ↔ símbolo griego |
| `%% Sección` | — | sección MATLAB oculta |

Ejemplos completos en la carpeta [`_ejemplos_render/`](../_ejemplos_render) y el
[manual de formato](../_ejemplos_render/MANUAL_FORMATO_HEKATAN_LAB.md).

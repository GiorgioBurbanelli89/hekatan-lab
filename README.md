# Hekatan Lab

[![Demo en vivo](https://img.shields.io/badge/%E2%96%B6%20demo-en%20vivo-2ea44f)](https://giorgioburbanelli89.github.io/hekatan-lab/)
[![Descargar](https://img.shields.io/github/v/release/GiorgioBurbanelli89/hekatan-lab?label=Windows)](https://github.com/GiorgioBurbanelli89/hekatan-lab/releases/latest)
[![Stars](https://img.shields.io/github/stars/GiorgioBurbanelli89/hekatan-lab?style=social)](https://github.com/GiorgioBurbanelli89/hekatan-lab)
[![Licencia MIT](https://img.shields.io/badge/licencia-MIT-green)](LICENSE)

**Escribe MATLAB puro y obtén una memoria de cálculo tipo libro (HTML, PDF, Word) — sin tener MATLAB instalado.**

### ▶ Pruébalo ya · Try it now
- **Web:** https://giorgioburbanelli89.github.io/hekatan-lab/ — el motor corre en tu navegador (WebAssembly).
- **Windows:** instalador en [Releases](https://github.com/GiorgioBurbanelli89/hekatan-lab/releases/latest) (trae .NET embebido; Windows 10/11 64 bits).

![Hekatan Lab web: barra a tracción por elementos finitos](docs/img/web_barra_traccion.png)

---

## Español

### Qué hace
- **Sintaxis MATLAB**: matrices, funciones, `if`/`for`/`while`, funciones anónimas, `classdef`.
- **Álgebra lineal** sobre oneMKL: `inv`, `det`, LU, QR, Cholesky, SVD, `eig`, `A\b`, dispersas.
- **Simbólico exacto**: `diff`, `int`, `limit`, `taylor`, `symsum`, `solve`, `dsolve`, Laplace/Fourier.
- **Reporte tipo libro**: todo el formato vive en comentarios `%` (ecuaciones numeradas, columnas, bibliografía, figuras) → el mismo `.m` corre igual en MATLAB R2017a.
- **Gráficas** (`plot`, `surf`, `contourf`, `patch`) con hover; exporta a **PDF** y **Word**; CLI para reportes sin ventana.

### Ejemplos en la web (`?ej=`)
| Ejemplo | Enlace |
|---|---|
| Barra a tracción por FEM (comparada con Abaqus) | [?ej=Barra_Traccion_FEM](https://giorgioburbanelli89.github.io/hekatan-lab/?ej=Barra_Traccion_FEM) |
| Barra que fluye (plasticidad) | [?ej=Barra_Fluye_FEM](https://giorgioburbanelli89.github.io/hekatan-lab/?ej=Barra_Fluye_FEM) |
| Sistema lineal 3×3 | [?ej=Sistema_Lineal_3x3](https://giorgioburbanelli89.github.io/hekatan-lab/?ej=Sistema_Lineal_3x3) |
| Valores y vectores propios | [?ej=Eigenvalores_Eigenvectores](https://giorgioburbanelli89.github.io/hekatan-lab/?ej=Eigenvalores_Eigenvectores) |
| Sistema simbólico | [?ej=Sistema_Simbolico](https://giorgioburbanelli89.github.io/hekatan-lab/?ej=Sistema_Simbolico) |

### Cómo se verifica
- **MATLAB R2017a**: los resultados numéricos y simbólicos se comparan con MATLAB 2017a (mismo `.m`).
- **Abaqus**: la barra a tracción da δ = 0.5 mm y σ = 100 MPa, igual que Abaqus (video 1 de la serie *Abaqus vs Hekatan CAE*) y que la cuenta a mano F·L/(E·A).
- **Rendimiento contra GNU Octave 10.1**: medido en el mismo equipo, ver [`PERFORMANCE_VS_OCTAVE.md`](PERFORMANCE_VS_OCTAVE.md).

---

## English

**Write plain MATLAB and get a book-style calculation report (HTML, PDF, Word) — no MATLAB installation needed.**

**▶ Try it now:** web https://giorgioburbanelli89.github.io/hekatan-lab/ · Windows installer in [Releases](https://github.com/GiorgioBurbanelli89/hekatan-lab/releases/latest).

- MATLAB syntax, oneMKL linear algebra, exact symbolic math (`diff`, `int`, `limit`, `symsum`, `dsolve`, Laplace/Fourier).
- Report formatting lives in `%` comments, so the same `.m` runs unchanged in MATLAB R2017a.
- Plots with hover; PDF and Word export; headless CLI.
- Web examples open with `?ej=<name>` (table above).
- **Verification:** results checked against MATLAB R2017a; the FEM bar matches Abaqus (δ = 0.5 mm, σ = 100 MPa); performance vs GNU Octave 10.1 in [`PERFORMANCE_VS_OCTAVE.md`](PERFORMANCE_VS_OCTAVE.md).

---

## Familia Hekatan · Hekatan family
| Programa | Para qué · What for | Abrir |
|---|---|---|
| **Hekatan Struct** | Estructuras FEM · structural FEM | [web](https://giorgioburbanelli89.github.io/hekatan-struct-lineal/workspace/) |
| **Hekatan Geotechnic** | Taludes y muros (GeoFEM) · slopes & walls | [web](https://giorgioburbanelli89.github.io/hekatan-geotechnic/) |
| **Hekatan CAE (demos)** | Conexiones y piezas, resultados ya calculados · connections, precomputed results | [web](https://giorgioburbanelli89.github.io/hekatan-cae-demos/) |
| **Hekatan LISP** | Hojas de cálculo simbólicas · symbolic worksheets | [web](https://giorgioburbanelli89.github.io/hekatan-lisp/) |
| **Hekatan Math Studio** | Ecuaciones por nodos, simbólico, CAD · node-based equations | [web](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/) |
| **Hekatan Lab** | MATLAB `.m` → reporte · MATLAB `.m` → report | [web](https://giorgioburbanelli89.github.io/hekatan-lab/) · [Windows](https://github.com/GiorgioBurbanelli89/hekatan-lab/releases/latest) |
| **Hekatan Code** | Una hoja en 20+ lenguajes · one sheet, 20+ languages | [web](https://giorgioburbanelli89.github.io/hekatan-code/) |
| **Hekatan Modelos** | Formatos de archivo para escribir modelos (también con IA) · file formats | [repo](https://github.com/GiorgioBurbanelli89/hekatan-modelos) |

## Canales · Channels
[YouTube @hekatanengineers](https://www.youtube.com/@hekatanengineers) ·
[Telegram Hekatan Struct](https://t.me/+O8LNWA-kfuszZmI5) ·
[Telegram Hekatan Engineers](https://t.me/+q4ncaHE85t43Yjgx) ·
[LinkedIn — Jorge Burbano](https://www.linkedin.com/in/jorge-burbano-037444113/) ·
[TikTok @hekatan.engineers](https://www.tiktok.com/@hekatan.engineers)

## OpenSees

**ES.** Algunos archivos son traducciones/portes de OpenSees u otros programas con fines académicos y de verificación; conservan el aviso de copyright original © The Regents of the University of California y se rigen por la licencia de OpenSees (uso no comercial), no por la licencia de este repositorio (los de FEAPpv: © The Regents of the University of California, licencia de FEAPpv). El resto es código propio. OpenSees no está incluido (sin binarios); para correr los scripts, consigue OpenSees de la fuente oficial: [github.com/OpenSees/OpenSees](https://github.com/OpenSees/OpenSees) o [opensees.berkeley.edu](https://opensees.berkeley.edu), o `pip install openseespy`.

**EN.** Some files are translations/ports of OpenSees or other programs for academic and verification purposes; they keep the original copyright notice © The Regents of the University of California and are governed by the OpenSees license (non-commercial use), not by this repository's license (FEAPpv ones: © The Regents of the University of California, FEAPpv license). The rest is original code. OpenSees is not included (no binaries); to run the scripts, get OpenSees from the official source: [github.com/OpenSees/OpenSees](https://github.com/OpenSees/OpenSees) or [opensees.berkeley.edu](https://opensees.berkeley.edu), or `pip install openseespy`.

- `Examples-Lab/07 Mecanica Estructural/concrete_asdconcrete1d.m`, `steel_asdsteel1d.m` (y sus copias en `desde_tmp_2026-08-03/rlab/07/`) — portes de ASDConcrete1D / ASDSteel1D (ASDEA, en OpenSees) · ports (licencia OpenSees).
- `cilindro_asdconcrete.m` — formulación ASDConcrete3D portada de OpenSees/STKO · ported (licencia OpenSees).
- `Examples-Lab/25 OpenSees ShellMITC4/shell_mitc4_opensees.m` — traducción línea a línea de ShellMITC4 · line-by-line translation (licencia OpenSees); `ref_opensees/*.csv` = resultados de OpenSees para verificar.

Abaqus®, SAP2000®, ETABS®, GEO5® son marcas de sus dueños; se nombran solo para comparar resultados, sin afiliación. · Abaqus®, SAP2000®, ETABS®, GEO5® are trademarks of their owners; named only to compare results, no affiliation.

## Créditos y licencia · Credits & license
MIT — ver [LICENSE](LICENSE). La base de render/UI viene de [Calcpad](https://codeberg.org/proektsoft/Calcpad) (Nedelcho Ganchovski / PROEKTSOFT, MIT). Parte del simbólico se envía primero a Giac (GPL-3.0, `giac.dll`). Lista completa en [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

La guía del lenguaje (las 5 formas de `%`) está en [docs/LENGUAJE.md](docs/LENGUAJE.md).

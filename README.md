# +RP — Dynamics Regensburg e.V. | MATLAB Plot Theme

> **Submodul** für alle MATLAB-Plots des Dynamics e.V. Formula Student Teams.  
> Einheitliches Darkmode-Design, Branding-konform, sofort einsatzbereit.

---

## Inhalt

- [Überblick](#überblick)
- [Voraussetzungen](#voraussetzungen)
- [Installation & Einbindung als Git Submodul](#installation--einbindung-als-git-submodul)
- [Quickstart](#quickstart)
- [Funktionsübersicht](#funktionsübersicht)
  - [RP.style](#rpstyle)
  - [RP.colors](#rpcolors)
  - [RP.newFig](#rpnewfig)
  - [RP.styleAxes](#rpstyleaxes)
  - [RP.addLogo](#rpaddlogo)
  - [RP.export](#rpexport)
  - [RP.resolveFont](#rpresolvefont)
- [Demo-Script](#demo-script)
- [Ordnerstruktur](#ordnerstruktur)
- [Farbpalette](#farbpalette)
- [Hinzufügen des Logos](#hinzufügen-des-logos)
- [Contributing](#contributing)

---

## Überblick

`+RP` ist ein MATLAB-Package-Namespace, das alle Plots des Dynamics e.V. Teams auf ein einheitliches Corporate-Design bringt — dark background, Fire Engine Red als Accent, LaTeX-Labels, automatisches Logo-Watermark und einfacher PNG/PDF-Export.

Das Paket ist als **Git Submodul** konzipiert: es lebt in einem eigenen Repository und wird in jedes Projekt-Repo eingebunden, ohne Code zu duplizieren.

<img width="1920" height="1040" alt="image" src="https://github.com/user-attachments/assets/449a4ad6-5b9d-47d4-8d05-7f1ceca294b4" />
> 📸 *Screenshot: Demo 1 — Lateral Force vs. Slip Angle*

---

## Voraussetzungen

| Anforderung | Version |
|---|---|
| MATLAB | R2020b oder neuer |
| Toolboxes | keine externen Toolboxes notwendig |
| Betriebssystem | Windows (Segoe UI), macOS (Helvetica Neue), Linux (Arial) |

> **Schrift:** Auf Windows-Systemen wird automatisch **Segoe UI** verwendet (offizielle Dynamics-Schrift laut Style Guide). Auf anderen Systemen greift ein Fallback.

---

## Installation & Einbindung als Git Submodul

### 1. Submodul zu einem bestehenden Repo hinzufügen

```bash
git submodule add https://github.com/dynamics-ev/rp-matlab-theme.git +RP
git submodule update --init
```

> Das Submodul wird direkt als Ordner `+RP` im Repo-Root abgelegt.  
> Der `+`-Prefix ist zwingend, damit MATLAB den Package-Namespace erkennt.

### 2. Nach dem Klonen eines Repos mit diesem Submodul

```bash
git clone --recurse-submodules https://github.com/dynamics-ev/dein-repo.git
# oder nachträglich:
git submodule update --init --recursive
```

### 3. MATLAB-Pfad setzen

```matlab
% Füge den ÜBERGEORDNETEN Ordner zum Pfad hinzu — NICHT den +RP Ordner selbst!
addpath('C:\...\dein_projekt')   % Ordner, der +RP enthält
% NICHT: addpath('C:\...\+RP')   % ← das erzeugt eine MATLAB-Warnung
```

Alternativ einmalig in `startup.m` eintragen, dann ist es dauerhaft verfügbar.

---

## Quickstart

```matlab
%% 1 — Theme global aktivieren (einmal pro Session)
RP.style('dark');           % oder 'light' für Druck

%% 2 — Figure erstellen
[fig, ax] = RP.newFig('Title', 'Fy vs. Slip Angle');

%% 3 — Plot wie gewohnt
plot(ax, SA_deg, Fy_N, 'DisplayName', '$F_z = 1000\,\mathrm{N}$');
xlabel(ax, '$\alpha$ [deg]');
ylabel(ax, '$F_y$ [N]');
legend(ax, 'Interpreter', 'latex');

%% 4 - Logo Hinzufügen
RP.addLogo(ax1, 'Alpha', 0.07);

%% 5 — Exportieren
RP.export(fig, 'Fy_vs_SA', 'OutDir', 'plots');
```

Das war's. Logo-Watermark, Dark Background, rote Header-Bar und korrekte Schrift sind automatisch dabei.

---

## Funktionsübersicht

### `RP.style`

Setzt alle MATLAB `DefaultAxes*`- und `DefaultFigure*`-Properties global.  
**Einmal pro Session aufrufen**, idealerweise ganz oben im Skript.

```matlab
RP.style()           % Dark Mode (Standard)
RP.style('dark')     % explizit Dark
RP.style('light')    % Light Mode (Druck / Publikation)
RP.style('reset')    % MATLAB Factory Defaults wiederherstellen
```

> ⚠️ `DefaultTextInterpreter` wird **nicht** global gesetzt — das verursacht MATLAB-interne Warnungen. LaTeX wird nur an Axes-spezifischen Properties aktiviert.

---

### `RP.colors`

Gibt die offizielle Dynamics-Farbpalette als Struct zurück.

```matlab
c = RP.colors()        % Dark Mode
c = RP.colors('dark')
c = RP.colors('light')
```

**Wichtige Felder:**

| Feld | Hex | Bedeutung |
|---|---|---|
| `c.red` | `#C72229` | Fire Engine Red — Brand Highlight |
| `c.bg` | `#1B1B1B` | Figure Background |
| `c.axesBg` | `#2A2A2A` | Axes Surface |
| `c.teal` | `#00BFcc` | Primäre Datenlinie |
| `c.text` | `#FFFFFF` | Primärtext |
| `c.lineColors` | — | 8-Kanal ColorOrder für Axes |
| `c.map.teal` | — | Colormap: axesBg → teal → white |
| `c.map.div` | — | Diverging: red → axesBg → teal |
| `c.map.seq` | — | Sequential: axesBg → teal |
| `c.map.red` | — | Overheating: axesBg → red → white |

```matlab
c = RP.colors();
plot(ax, x, y, 'Color', c.red);
colormap(ax, c.map.teal);
```

---

### `RP.newFig`

Erstellt eine neue, vollständig gebrandete Figure — mit optionalem Header-Bar, Subplots und automatischem Logo-Watermark.

```matlab
[fig, ax] = RP.newFig(Name, Value, ...)
```

| Parameter | Typ | Standard | Beschreibung |
|---|---|---|---|
| `'Title'` | string | `''` | Titel im roten Header-Bar |
| `'Size'` | `[w h]` | `[960 620]` | Figure-Größe in Pixeln |
| `'Mode'` | string | `'dark'` | `'dark'` \| `'light'` |
| `'Subplots'` | `[r c]` | `[1 1]` | Subplot-Grid; ax als `r×c`-Array |
| `'Logo'` | logical | `true` | Watermark automatisch setzen |
| `'LogoAlpha'` | scalar | `0.10` | Watermark-Transparenz |
| `'LogoScale'` | scalar | `0.45` | Watermark-Größe |
| `'LogoPos'` | string | `'center'` | `'center'`\|`'br'`\|`'bl'`\|`'tr'`\|`'tl'` |
| `'HeaderBar'` | logical | `true` | Roter Titel-Balken oben |
| `'Tag'` | string | `''` | Figure-Tag |

```matlab
% Subplots
[fig, ax] = RP.newFig('Title', '01 Tire Forces', 'Subplots', [1 2]);
axFy = ax(1,1);
axFx = ax(1,2);
```

> **Logo-Mechanismus:** Das Watermark wird **nicht** sofort gezeichnet, sondern über einen `XLim`-Listener deferred — so sind `xlim`/`ylim` beim Zeichnen bereits final und die Aspect-Ratio-Korrektur stimmt immer.  
> Für manuellen Zeitpunkt: `'Logo', false` setzen und `RP.addLogo(ax, ...)` selbst aufrufen.

---

### `RP.styleAxes`

Styles bestehende Axes nachträglich — nützlich wenn Axes vor `RP.style()` erstellt wurden oder einzelne Panels angepasst werden sollen.

```matlab
RP.styleAxes(ax)
RP.styleAxes(ax, 'Mode', 'light')
RP.styleAxes([ax1, ax2, ax3])   % Array möglich
```

---

### `RP.addLogo`

Fügt das Dynamics-Logo als transparentes Watermark direkt auf die Axes hinzu.

```matlab
RP.addLogo(ax)
RP.addLogo(ax, 'Alpha', 0.07, 'Position', 'br', 'Scale', 0.35)
```

| Parameter | Standard | Beschreibung |
|---|---|---|
| `'Alpha'` | `0.10` | Opacity (0–1) |
| `'Position'` | `'center'` | `'center'`\|`'br'`\|`'bl'`\|`'tr'`\|`'tl'` |
| `'Scale'` | `0.45` | Logo-Breite als Anteil des X-Achsen-Bereichs |

> **Logo-Datei:** PNG ablegen unter `+RP/assets/dynamics_logo.png`  
> Anforderung: RGBA PNG mit entferntem schwarzem Hintergrund.  
> Falls die Datei fehlt, wird automatisch ein Text-Fallback (`DYNAMICS e.V.`) gezeichnet.

> **Technischer Hinweis:** Das Logo wird direkt auf den Haupt-Axes in Datenkoordinaten gezeichnet (nicht als separater Axes-Layer). Das löst das `tiledlayout`-Kompatibilitätsproblem früherer Ansätze.

---

### `RP.export`

Exportiert eine Figure im Dynamics-Standardformat.

```matlab
RP.export(fig, 'Fy_vs_SA')
RP.export(fig, 'Fy_vs_SA', 'Format', {'png','pdf'}, 'DPI', 300, 'OutDir', 'plots')
```

| Parameter | Standard | Beschreibung |
|---|---|---|
| `'Format'` | `'png'` | `'png'`\|`'pdf'`\|`'svg'`\|`{'png','pdf'}` |
| `'DPI'` | `200` | Auflösung (nur für Rasterformate) |
| `'OutDir'` | `pwd` | Ausgabeordner (wird erstellt falls nicht vorhanden) |
| `'Suffix'` | `''` | Anhang am Dateinamen, z.B. `'_v2'` |

---

### `RP.resolveFont`

Gibt den besten verfügbaren Font zurück (Segoe UI → Helvetica Neue → Arial).  
Wird intern von allen anderen Funktionen verwendet; kein direkter Aufruf nötig.

```matlab
font = RP.resolveFont();   % z.B. 'Segoe UI' auf Windows
```

---

## Demo-Script

`RP_demo.m` testet alle Funktionen mit synthetischen Magic-Formula-Reifendaten:

| Demo | Inhalt |
|---|---|
| **Demo 1** | Fy vs. Slip Angle — 4 Fz-Stufen, Legend, xline/yline |
| **Demo 2** | Subplots 1×2 — Fy und Fx nebeneinander |
| **Demo 3** | GGV Friction Ellipse — scatter mit Teal-Colormap, Colorbar |
| **Demo 4** | MF6.2 Fit vs. TTC Raw Data — scatter + line, `c.teal` / `c.red` |
| **Demo 5** | Balance Map — 3D surf mit Diverging Colormap |

```matlab
% Demo ausführen (addpath muss gesetzt sein):
run('RP_demo.m')
```

<!-- SCREENSHOT: Demo 2 — Subplots Fy/Fx -->
<!-- SCREENSHOT: Demo 3 — GGV Friction Ellipse -->
<!-- SCREENSHOT: Demo 4 — MF6.2 Fit vs. Raw -->

---

## Ordnerstruktur

```
dein_projekt/
├── +RP/                        ← Git Submodul (dieser Ordner)
│   ├── addLogo.m
│   ├── colors.m
│   ├── export.m
│   ├── newFig.m
│   ├── resolveFont.m
│   ├── style.m
│   ├── styleAxes.m
│   └── assets/
│       └── dynamics_logo.png   ← Logo PNG hier ablegen (RGBA)
├── RP_demo.m                   ← Demo-Script (außerhalb von +RP)
└── dein_skript.m
```

> `RP_demo.m` liegt **außerhalb** des `+RP`-Ordners — MATLAB erlaubt keine direkte Script-Ausführung aus Package-Namespaces.

---

## Farbpalette

| Token | Hex | RGB | Verwendung |
|---|---|---|---|
| `c.red` | `#C72229` | `[0.780, 0.133, 0.161]` | Header, Fit-Kurven, Brand |
| `c.black` | `#1B1B1B` | `[0.106, 0.106, 0.106]` | Figure Background |
| `c.jet` | `#2A2A2A` | `[0.165, 0.165, 0.165]` | Axes Surface |
| `c.teal` | `#00BFcc` | `[0.000, 0.749, 0.800]` | Primäre Datenlinie |
| `c.orange` | `#F59417` | `[0.960, 0.580, 0.090]` | Kanal 3 |
| `c.blue` | `#3899F5` | `[0.220, 0.600, 0.960]` | Kanal 4 |
| `c.green` | `#61D138` | `[0.380, 0.820, 0.220]` | Kanal 5 |
| `c.purple` | `#A633DE` | `[0.650, 0.200, 0.870]` | Kanal 6 |
| `c.yellow` | `#FAD60F` | `[0.980, 0.840, 0.060]` | Kanal 7 |

Alle Farben wurden auf Kontrast gegen `#1B1B1B` getestet.

---

## Hinzufügen des Logos

1. Logo als **RGBA PNG** vorbereiten (schwarzen Hintergrund entfernen, z.B. in Inkscape oder Affinity Designer)
2. Datei ablegen unter: `+RP/assets/dynamics_logo.png`
3. Falls die Datei fehlt: automatischer Text-Fallback (`DYNAMICS / e.V.`)

```
+RP/
└── assets/
    └── dynamics_logo.png   ← hier
```

---

## Contributing

Bugfixes und Erweiterungen willkommen. Bitte:

- MATLAB-Style: `%%`-Section-Header, camelCase-Variablen, Inline-Comments auf Englisch
- Dark-Mode immer mitdenken — kein `set(groot, 'DefaultTextFontColor', ...)` (verursacht SceneNode-Warnungen)
- Neue Funktionen folgen dem Schema `RP.functionName(ax, Name, Value)`
- Demo-Script bei Änderungen aktualisieren

---

*Dynamics Regensburg e.V. — OTH Regensburg Formula Student Team*

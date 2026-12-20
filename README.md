# Modular 3D-Printed Building Block Systems (OpenSCAD)

Parametric, **100% support-free** modular construction blocks designed in OpenSCAD. This repository re-engineers the original heavy `44.5 mm` (`1.75"`) wide blocks into a **slim `28 mm` (`~1.1"`) fluted I-beam profile** that keeps the full **`152.4 mm` (`6"`) beam length** while cutting filament usage by **61%–76%**.

![Size Comparison vs Previous Draft](renders/size_comparison.png)

---

## Two Interoperable Connection Systems

Both systems share the same **`28 mm` fluted beam cross-section**, **`45 mm` 6-way hub geometry**, and **`17 mm` unthreaded shear-relief collar** (so bending loads are absorbed by the collar rather than the threads or lugs), and can even be mixed together using the included **Hybrid Bayonet-to-Thread Adapter**.

### 1. Slim Shoulder-Locked Threaded System — [`scad/threaded_blocks.scad`](scad/threaded_blocks.scad)

![Threaded System Overview](renders/threaded_system.png)

* **Female-to-Female Fluted Beam (`part = 1`)** — `152.4 mm` (`6"`) long × `28 mm` wide, with 45° self-supporting recessed side flutes and a `9.8 mm` hollow axial through-core. Prints upright on end with zero supports.
* **Double-Male Shoulder Insert (`part = 2`)** — Central `17 mm` shear collar with opposing `14 mm` (`2.8 mm` pitch) trapezoidal screws and unthreaded alignment pilot noses. Prints horizontally flat on the build plate so tensile loads run along continuous filament strands.
* **Compact 6-Way Hub Cube (`part = 3`)** — `45 mm` counterbored cube sized so **all 6 ports can accept inserts simultaneously** with zero internal collision and zero detached center island.
* **Male-Female Direct-Stacking Beam (`part = 4`)** — Single-piece stackable beam option.
* **90° Gusseted Corner Bracket (`part = 5`)** — Reinforced structural L-corner that prints flat on the bed.
* **Quick Fit-Test Plate (`part = 6`)** — Short test socket + insert (~15–20 min print) to verify thread clearance before printing full beams.

---

### 2. Alternative Design: Quarter-Turn Bayonet Cam-Lock System — [`scad/bayonet_blocks.scad`](scad/bayonet_blocks.scad)

![Bayonet Cam-Lock System Overview](renders/bayonet_system.png)

* **Push & 90° Twist Assembly** — Push the insert in and twist **90° clockwise** (standard right-hand tighten) to lock. Because keyways and stops are clocked to the block faces, a quarter-turn automatically brings square beam faces into **flush alignment**.
* **Helical Cam-Draw + Tactile Snap Detent** — Internal cam ramps draw mating faces tightly onto the `17 mm` shear collar (`0.65 mm` draw), while a compliance flex slot in the insert tip clicks smoothly past an internal detent ridge into a hard `90.0°` rotational stop.
* **100% Support-Free 45° Geometry** — Every internal retaining shelf, keyway ceiling, and horizontal flat-printed lug underside uses ≤45° self-supporting slopes.
* **Parts in `bayonet_blocks.scad`**:
  * `part = 1`: Female-to-Female Bayonet Fluted Beam (`152.4 mm × 28 mm`)
  * `part = 2`: Double-Male Quarter-Turn Bayonet Insert (prints flat on bed)
  * `part = 3`: 6-Way Bayonet Hub Cube (`45 mm`)
  * `part = 4`: **Hybrid Bayonet-to-Thread Adapter Insert** (joins Bayonet blocks directly to Threaded blocks)
  * `part = 5`: 90° Gusseted Bayonet Corner Bracket
  * `part = 6`: Quick Bayonet Fit-Test Plate

![Flat-Printed Inserts Close-Up](renders/inserts_closeup.png)

---

## Filament & Volume Savings vs. Previous Design

Exact 3D mesh volumes measured from compiled OpenSCAD STLs (at identical `152.4 mm` / `6"` beam length):

| Component | Previous Draft (`44.5 mm` beam / `62 mm` hub) | New Threaded System (`28 mm` / `45 mm`) | New Bayonet System (`28 mm` / `45 mm`) | Volume Reduction |
| :--- | :---: | :---: | :---: | :---: |
| **6-Inch Female-Female Beam** | `282.7 cm³` | **`90.7 cm³`** | **`92.1 cm³`** | **-67% to -68%** |
| **Male-to-Male Insert / Stud** | `12.7 cm³` | **`4.1 cm³`** | **`3.1 cm³`** | **-68% to -76%** |
| **6-Way Hub Cube** | `181.3 cm³` | **`69.7 cm³`** | **`70.6 cm³`** | **-61% to -62%** |

> *In practical slicer terms (3 wall loops, 15% gyroid/cubic infill in PETG/PLA), a single 6-inch beam drops from ~135–160 g down to ~45–55 g of filament.*

---

## Recommended 3D Print Settings

* **Supports**: **OFF** on all parts (every overhang is ≤45°).
* **Layer Height**: `0.20 mm` recommended (`0.16 mm`–`0.24 mm` works cleanly).
* **Wall Loops / Perimeters**: `3` walls (`4` walls on male-to-male inserts for maximum shear/tensile strength).
* **Infill**: `15%` Gyroid or Cubic on beams & hubs; `40%–60%` on male-to-male inserts.
* **Material & Clearance Tuning** (via OpenSCAD Customizer):
  * **PETG** (default): `thread_clearance = 0.45`, `bayonet_clear = 0.35`, `boss_clear = 0.28`
  * **PLA** (tighter fit): `thread_clearance = 0.35`, `bayonet_clear = 0.30`, `boss_clear = 0.24`
  * **Tip**: Print **`part = 6` (Quick Fit-Test Plate)** first (~15–20 minutes, <10 g filament) to confirm fit and bayonet detent snap feel on your printer before batching full 6-inch beams.

---

## Exporting STLs via OpenSCAD CLI

You can use the OpenSCAD GUI Customizer (`part = 1..6`) or export parts directly from the command line:

```powershell
# Threaded System
openscad -o threaded_beam_6in.stl -D "part=1" scad/threaded_blocks.scad
openscad -o threaded_beam_3in.stl -D "part=1" -D "body_length=76.2" scad/threaded_blocks.scad
openscad -o threaded_insert.stl   -D "part=2" scad/threaded_blocks.scad
openscad -o threaded_hub_6way.stl -D "part=3" scad/threaded_blocks.scad
openscad -o threaded_fittest.stl  -D "part=6" scad/threaded_blocks.scad

# Quarter-Turn Bayonet System
openscad -o bayonet_beam_6in.stl  -D "part=1" scad/bayonet_blocks.scad
openscad -o bayonet_insert.stl    -D "part=2" scad/bayonet_blocks.scad
openscad -o bayonet_hub_6way.stl  -D "part=3" scad/bayonet_blocks.scad
openscad -o hybrid_adapter.stl    -D "part=4" scad/bayonet_blocks.scad
openscad -o bayonet_fittest.stl   -D "part=6" scad/bayonet_blocks.scad
```

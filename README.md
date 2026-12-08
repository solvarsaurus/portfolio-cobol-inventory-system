<h1 align="center">Cat-Co Logistics</h1>

<p align="center">
  <b>A COBOL batch report with control breaks: inventory lines, a subtotal per category and a grand total.</b>
</p>

<p align="center">
  <img alt="COBOL" src="https://img.shields.io/badge/language-COBOL-005CA5">
  <img alt="GnuCOBOL 3.x" src="https://img.shields.io/badge/compiler-GnuCOBOL%203.x-555555">
  <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-green">
</p>

## What this is

A classic mainframe-style batch job. The program reads ten inventory records, prints one line per item, and prints a subtotal each time the category changes. This pattern is called a **control break**. At the end it prints a grand total.

The data is built into the program, so it runs with no input files.

## Run it

You need [GnuCOBOL](https://gnucobol.sourceforge.io/) 3.x. The source is free-format, so pass `-free`.

```bash
cobc -x -free CAT_LOGISTICS.cob -o cat_logistics
./cat_logistics
```

## How it works

```
for each record:
    if the category differs from the previous record:
        print the subtotal of the previous category
        add it to the grand total and reset the subtotal
    value = quantity x price
    add the value to the subtotal
    print the detail line
at the end: print the last subtotal, then the grand total
```

| Field | Picture | Meaning |
|-------|---------|---------|
| Category | `X(10)` | FOOD, TOYS or TECH |
| Item | `X(15)` | Item name |
| Quantity | `9(4)` | Units in stock |
| Price | `9(4)V99` | Unit price |

Output (real run, after the title art; the same text is checked by `test.sh`):

```
DATE: 10/25/1985                CAT-CO LOGISTICS      PAGE:  1
--------------------------------------------------------------
CATEGORY    ITEM               QTY      PRICE      TOTAL VALUE
--------------------------------------------------------------
FOOD        TUNA TREATS        100      $5.50          $550.00
FOOD        CATNIP DRY          50     $12.00          $600.00
FOOD        SALMON PATE        200      $2.25          $450.00
                                * CATEGORY SUB:      $1,600.00
 
TOYS        LASER POINTER       10     $25.00          $250.00
TOYS        YARN BALL          500      $1.50          $750.00
TOYS        SCRATCH POST        20     $45.00          $900.00
TOYS        MOUSE RATTLE       100      $3.00          $300.00
                                * CATEGORY SUB:      $2,200.00
 
TECH        FLUX CAPACITOR       1  $1,500.00        $1,500.00
TECH        GPS COLLAR          10     $99.00          $990.00
TECH        AUTO-FEEDER          5    $150.00          $750.00
                                * CATEGORY SUB:      $3,240.00
 
--------------------------------------------------------------
                              *** GRAND TOTAL :      $7,040.00
--------------------------------------------------------------
 
BATCH COMPLETED SUCCESSFULLY.
```

The program flow is drawn in [SCHEMATIC.md](SCHEMATIC.md).

## Test

`test.sh` compiles the program, runs it and diffs the report against `expected_output.txt`. It prints `PASS` or a diff.

```bash
./test.sh
```

## Layout

```
CAT_LOGISTICS.cob   the program
SCHEMATIC.md        flow diagrams
test.sh             golden-output check
expected_output.txt the report a correct run prints
LICENSE             MIT
```

## License

MIT. See [LICENSE](LICENSE).

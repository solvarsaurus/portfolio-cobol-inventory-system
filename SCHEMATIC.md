# CAT-CO LOGISTICS - Program Schematic

## Control Break Processing Flow

```
MAIN-LOGIC
  LOAD-MOCK-DATA
  PRINT-TITLE-ART
  PREV-CATEGORY = category of record 1
  PERFORM PROCESS-RECORD, F-IDX 1 to MAX-RECORDS (10), or until a blank record
  |
  |   PROCESS-RECORD
  |     blank record?  yes: set NO-MORE-DATA, the loop ends
  |     category differs from PREV-CATEGORY?
  |         yes: CATEGORY-BREAK, then PREV-CATEGORY = this category
  |         no : go on
  |     CHECK-PAGE  (new page when LINE-COUNT + 2 > LINES-PER-PAGE)
  |     row value = quantity x price   (ON SIZE ERROR: message, stop)
  |     add row value to SUB-TOTAL-VAL
  |     print the detail line, LINE-COUNT + 1
  |
  CATEGORY-BREAK  (final break, for the last category)
  PRINT-GRAND-TOTAL
  print "BATCH COMPLETED SUCCESSFULLY.", STOP RUN
```

LINE-COUNT starts at 99, so the first CHECK-PAGE prints the page heading.
PRINT-HEADINGS prints 5 lines (blank, date line, rule, column titles, rule)
and sets LINE-COUNT to 5.

## Data Flow Diagram

```
┌──────────────────────────────────────────────────────────────┐
│                    INPUT DATA                                │
│  (10 Records in INTERNAL-FILE)                               │
│  ┌────────────────────────────────────────────────────────┐  │
│  │ FOOD      TUNA TREATS    100  5.50                     │  │
│  │ FOOD      CATNIP DRY      50 12.00                     │  │
│  │ FOOD      SALMON PATE    200  2.25                     │  │
│  │ TOYS      LASER POINTER   10 25.00                     │  │
│  │ TOYS      YARN BALL      500  1.50                     │  │
│  │ TOYS      SCRATCH POST    20 45.00                     │  │
│  │ TOYS      MOUSE RATTLE   100  3.00                     │  │
│  │ TECH      FLUX CAPACITOR   1 1500.00                   │  │
│  │ TECH      GPS COLLAR      10 99.00                     │  │
│  │ TECH      AUTO-FEEDER      5 150.00                    │  │
│  └────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │    PROCESS-RECORDS LOOP               │
        │  (Control Break Detection)            │
        └───────────────────────────────────────┘
                            │
        ┌───────────────────┼───────────────────┐
        │                   │                   │
        ▼                   ▼                   ▼
    ┌────────┐          ┌────────┐         ┌────────┐
    │ FOOD   │          │ TOYS   │         │ TECH   │
    │ ITEMS  │          │ ITEMS  │         │ ITEMS  │
    │ (3)    │          │ (4)    │         │ (3)    │
    └────┬───┘          └────┬───┘         └────┬───┘
         │                   │                   │
         ▼                   ▼                   ▼
    ┌────────────┐    ┌────────────┐    ┌────────────┐
    │ SUB-TOTAL: │    │ SUB-TOTAL: │    │ SUB-TOTAL: │
    │ $1,600.00  │    │ $2,200.00  │    │ $3,240.00  │
    └────┬───────┘    └────┬───────┘    └────┬───────┘
         │                   │                   │
         └───────────────────┼───────────────────┘
                             │
                             ▼
                    ┌────────────────────┐
                    │  GRAND TOTAL:      │
                    │  $7,040.00         │
                    └────────────────────┘
```

## Module Hierarchy

```
MAIN-LOGIC
|-- LOAD-MOCK-DATA
|-- PRINT-TITLE-ART
|-- PROCESS-RECORD (loop)
|   |-- CATEGORY-BREAK (on category change)
|   |   `-- CHECK-PAGE
|   `-- CHECK-PAGE
|       `-- PRINT-HEADINGS (when the page is full)
|-- CATEGORY-BREAK (final break)
`-- PRINT-GRAND-TOTAL
```

## Accumulators

```
PROCESS-RECORD:
    CALC-ROW-VAL = IN-QUANTITY x IN-PRICE
    SUB-TOTAL-VAL += CALC-ROW-VAL

CATEGORY-BREAK:
    print SUB-TOTAL-VAL
    GRAND-TOTAL-VAL += SUB-TOTAL-VAL
    SUB-TOTAL-VAL = 0

END OF BATCH:
    print GRAND-TOTAL-VAL
```

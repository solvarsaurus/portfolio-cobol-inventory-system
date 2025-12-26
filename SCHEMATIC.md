# CAT-CO LOGISTICS - Program Schematic

## Control Break Processing Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    PROGRAM START                            │
│                   (MAIN-LOGIC)                              │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
        ┌────────────────────────┐
        │  LOAD-MOCK-DATA        │
        │  (Initialize 10 items) │
        └────────────┬───────────┘
                     │
                     ▼
        ┌────────────────────────┐
        │  PRINT-TITLE-ART       │
        │  (Display header)      │
        └────────────┬───────────┘
                     │
                     ▼
        ┌────────────────────────┐
        │  PRINT-HEADINGS        │
        │  (Column headers)      │
        └────────────┬───────────┘
                     │
                     ▼
        ┌────────────────────────────────────────┐
        │  PROCESS-RECORDS LOOP (F-IDX 1 to 10)  │
        └────────────┬───────────────────────────┘
                     │
        ┌────────────┴────────────┐
        │                         │
        ▼                         ▼
    ┌─────────────────┐    ┌──────────────┐
    │ FIRST RECORD?   │    │ END OF LOOP? │
    └────────┬────────┘    └──────────────┘
             │
         ┌───┴────┐
         │        │
        YES      NO
         │        │
         ▼        ▼
    ┌────────┐ ┌──────────────────┐
    │ Init   │ │ CATEGORY CHANGED?│
    │PREV-   │ │ (Compare with    │
    │CAT     │ │  PREV-CATEGORY)  │
    └────┬───┘ └────────┬─────────┘
         │              │
         │          ┌───┴────┐
         │          │        │
         │         YES      NO
         │          │        │
         │          ▼        ▼ 
         │      ┌──────────────────┐
         │      │ CATEGORY-BREAK   │
         │      │ (Print subtotal) │
         │      └────────┬─────────┘
         │               │
         └───────┬───────┘
                 │
                 ▼
        ┌────────────────────────┐
        │ PAGE BREAK CHECK       │
        │ (LINE-COUNT >          │
        │  LINES-PER-PAGE?)      │
        └────────┬───────────────┘
                 │
             ┌───┴────┐
             │        │
            YES      NO
             │        │
             ▼        │
        ┌─────────┐   │
        │PRINT-   │   │
        │HEADINGS │   │
        └────┬────┘   │
             │        │
             └───┬────┘
                 │
                 ▼
        ┌────────────────────────┐
        │ CALCULATE ROW VALUE    │
        │ (QTY × PRICE)          │
        └────────┬───────────────┘
                 │
                 ▼
        ┌────────────────────────┐
        │ ACCUMULATE SUBTOTALS   │
        │ ADD QTY to SUB-QTY     │
        │ ADD VALUE to SUB-TOTAL │
        └────────┬───────────────┘
                 │
                 ▼
        ┌────────────────────────┐
        │ PRINT DETAIL LINE      │
        │ (Category, Item, Qty,  │
        │  Price, Total)         │
        └────────┬───────────────┘
                 │
                 ▼
        ┌────────────────────────┐
        │ INCREMENT LINE-COUNT   │
        │ MOVE TO NEXT RECORD    │
        └────────┬───────────────┘
                 │
                 └─────────────────┐
                                   │
                    ┌──────────────┘
                    │
                    ▼
        ┌────────────────────────┐
        │ FORCE FINAL BREAK      │
        │ (CATEGORY-BREAK)       │
        └────────┬───────────────┘
                 │
                 ▼
        ┌────────────────────────┐
        │ PRINT-GRAND-TOTAL      │
        │ (Display final totals) │
        └────────┬───────────────┘
                 │
                 ▼
        ┌────────────────────────┐
        │ DISPLAY SUCCESS MSG    │
        │ STOP RUN               │
        └────────────────────────┘
```

## Control Break Detection Logic

```
┌─────────────────────────────────────────────────────────────┐
│              CONTROL BREAK DETECTION                        │
└─────────────────────────────────────────────────────────────┘

FIRST-RECORD = 'Y'?
    │
    ├─ YES: MOVE IN-CATEGORY(F-IDX) TO PREV-CATEGORY
    │       MOVE 'N' TO FIRST-RECORD
    │       (Initialize on first record)
    │
    └─ NO:  IN-CATEGORY(F-IDX) = PREV-CATEGORY?
            │
            ├─ YES: Continue processing (no break)
            │
            └─ NO:  PERFORM CATEGORY-BREAK
                    (Category changed - trigger break)
```

## Accumulator Management

```
┌─────────────────────────────────────────────────────────────┐
│           ACCUMULATOR FLOW DURING PROCESSING                │
└─────────────────────────────────────────────────────────────┘

PROCESS RECORD:
    ├─ CALC-ROW-VAL = IN-QUANTITY × IN-PRICE
    ├─ ADD IN-QUANTITY TO SUB-QTY
    └─ ADD CALC-ROW-VAL TO SUB-TOTAL-VAL

CATEGORY BREAK:
    ├─ DISPLAY SUB-TOTAL-VAL (Category subtotal)
    ├─ ADD SUB-QTY TO GRAND-QTY
    ├─ ADD SUB-TOTAL-VAL TO GRAND-TOTAL-VAL
    ├─ MOVE 0 TO SUB-QTY (Reset)
    └─ MOVE 0 TO SUB-TOTAL-VAL (Reset)

END OF BATCH:
    └─ DISPLAY GRAND-TOTAL-VAL (Final total)
```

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

## State Machine

```
┌──────────────────────────────────────────────────────────────┐
│                    STATE MACHINE                             │
└──────────────────────────────────────────────────────────────┘

START
  │
  ├─ FIRST-RECORD = 'Y'
  │  PREV-CATEGORY = SPACES
  │  SUB-QTY = 0
  │  SUB-TOTAL-VAL = 0
  │  GRAND-QTY = 0
  │  GRAND-TOTAL-VAL = 0
  │
  ▼
┌─────────────────────────────────┐
│ READING STATE                   │
│ (Processing records)            │
│                                 │
│ FIRST-RECORD = 'Y'?             │
│ ├─ YES: Initialize PREV-CATEGORY│
│ └─ NO: Check for category change│
│                                 │
│ Category same?                  │
│ ├─ YES: Accumulate & print line │
│ └─ NO: Trigger BREAK            │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│ BREAK STATE                     │
│ (Category changed)              │
│                                 │
│ Print category subtotal         │
│ Roll up to grand totals         │
│ Reset accumulators              │
│ Update PREV-CATEGORY            │
│ Return to READING STATE         │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│ END STATE                       │
│ (All records processed)         │
│                                 │
│ Force final CATEGORY-BREAK      │
│ Print GRAND-TOTAL               │
│ Display success message         │
│ STOP RUN                        │
└─────────────────────────────────┘
```

## Module Hierarchy

```
MAIN-LOGIC
├── LOAD-MOCK-DATA
├── PRINT-TITLE-ART
├── PROCESS-RECORDS (Loop)
│   ├── CATEGORY-BREAK (on category change)
│   │   └── (Accumulate & display subtotals)
│   └── PRINT-HEADINGS (on page break)
├── CATEGORY-BREAK (Final break)
└── PRINT-GRAND-TOTAL
```

## Key Algorithms

**Control Break Detection**:
```
IF FIRST-RECORD = 'Y'
    Initialize PREV-CATEGORY
ELSE
    IF Current-Category ≠ PREV-CATEGORY
        Trigger CATEGORY-BREAK
    END-IF
END-IF
```

**Accumulation**:
```
Row-Value = Quantity × Price
SUB-QTY += Quantity
SUB-TOTAL-VAL += Row-Value
```

**Break Processing**:
```
Print SUB-TOTAL-VAL
GRAND-QTY += SUB-QTY
GRAND-TOTAL-VAL += SUB-TOTAL-VAL
Reset SUB-QTY = 0
Reset SUB-TOTAL-VAL = 0
Update PREV-CATEGORY = Current-Category
```

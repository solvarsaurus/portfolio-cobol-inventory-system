IDENTIFICATION DIVISION.
       PROGRAM-ID. CAT-CO-LOGISTICS.
       AUTHOR. ANDY - SOLVARSAURUS GITHUB.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TO-TOP-OF-PAGE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       *> ---------------------------------------------------
       *> SIMULATED INPUT FILE (HARDCODED FOR PORTABILITY)
       *> NOTE: ***USUALLY THIS WOULD BE AN 'FD' IN FILE SECTION
       *> ---------------------------------------------------
       01  INTERNAL-FILE.
           05  FILE-RECORD OCCURS 10 TIMES INDEXED BY F-IDX.
               10  IN-CATEGORY     PIC X(10).
               10  IN-ITEM-NAME    PIC X(15).
               10  IN-QUANTITY     PIC 9(4).
               10  IN-PRICE        PIC 9(3)V99.

       *> ---------------------------------------------------
       *> REPORT VARIABLES
       *> ---------------------------------------------------
       01  REPORT-FLAGS.
           05  END-OF-FILE        PIC X(1) VALUE 'N'.
               88  NO-MORE-DATA    VALUE 'Y'.

       01  CONTROL-BREAK-VARS.
           05  PREV-CATEGORY      PIC X(10) VALUE SPACES.
           05  FIRST-RECORD       PIC X(1) VALUE 'Y'.

       01  ACCUMULATORS.
           05  SUB-QTY            PIC 9(6) VALUE 0.
           05  SUB-TOTAL-VAL      PIC 9(8)V99 VALUE 0.
           05  GRAND-QTY          PIC 9(8) VALUE 0.
           05  GRAND-TOTAL-VAL    PIC 9(10)V99 VALUE 0.
           05  CALC-ROW-VAL       PIC 9(6)V99.

       01  PAGE-CONTROL.
           05  LINE-COUNT         PIC 9(2) VALUE 0.
           05  PAGE-NUM           PIC 9(2) VALUE 0.
           05  LINES-PER-PAGE     PIC 9(2) VALUE 15.

       *> ---------------------------------------------------
       *> OUTPUT FORMATTING (PRINT LINES)
       *> ---------------------------------------------------
       01  HEADER-1.
           05  FILLER             PIC X(20) VALUE "DATE: 10/25/1985".
           05  FILLER             PIC X(25) VALUE SPACES.
           05  FILLER             PIC X(20) VALUE "CAT-CO LOGISTICS".
           05  FILLER             PIC X(10) VALUE "PAGE:".
           05  PRN-PAGE-NUM       PIC Z9.

       01  HEADER-2.
           05  FILLER             PIC X(12) VALUE "CATEGORY".
           05  FILLER             PIC X(17) VALUE "ITEM".
           05  FILLER             PIC X(10) VALUE "QTY".
           05  FILLER             PIC X(12) VALUE "PRICE".
           05  FILLER             PIC X(15) VALUE "TOTAL VALUE".

       01  HEADER-LINE.
           05  FILLER             PIC X(66) VALUE ALL "-".

       01  DETAIL-LINE.
           05  PRN-CAT            PIC X(12).
           05  PRN-ITEM           PIC X(17).
           05  PRN-QTY            PIC Z,ZZ9.
           05  FILLER             PIC X(5) VALUE SPACES.
           05  PRN-PRICE          PIC $$$9.99.
           05  FILLER             PIC X(3) VALUE SPACES.
           05  PRN-ROW-TOT        PIC $$,$$$9.99.

       01  SUBTOTAL-LINE.
           05  FILLER             PIC X(29) VALUE SPACES.
           05  FILLER             PIC X(18) VALUE "   * CATEGORY SUB:".
           05  PRN-SUB-VAL        PIC $$$,$$$9.99.

       01  GRAND-TOTAL-LINE.
           05  FILLER             PIC X(29) VALUE SPACES.
           05  FILLER             PIC X(18) VALUE " *** GRAND TOTAL :".
           05  PRN-GRAND-VAL      PIC $$,$$$,$$$9.99.

       PROCEDURE DIVISION.
       MAIN-LOGIC.
           PERFORM LOAD-MOCK-DATA.
           PERFORM PRINT-TITLE-ART.
           
           *> BATCH PROCESS START
           MOVE 1 TO F-IDX.
           PERFORM PROCESS-RECORDS UNTIL F-IDX > 10.
           
           *> FORCE FINAL BREAK AND TOTALS
           PERFORM CATEGORY-BREAK.
           PERFORM PRINT-GRAND-TOTAL.
           
           DISPLAY " ".
           DISPLAY "BATCH COMPLETED SUCCESSFULLY."
           STOP RUN.

       *> ---------------------------------------------------
       *> CORE BATCH LOGIC
       *> ---------------------------------------------------
       PROCESS-RECORDS.
           *> READ LOGIC (SIMULATED)
           IF FILE-RECORD(F-IDX) = SPACES
               SET NO-MORE-DATA TO TRUE
           ELSE
               *> CHECK FOR CONTROL BREAK (Did Category Change?)
               IF FIRST-RECORD = 'Y'
                   MOVE IN-CATEGORY(F-IDX) TO PREV-CATEGORY
                   MOVE 'N' TO FIRST-RECORD
               ELSE
                   IF IN-CATEGORY(F-IDX) NOT = PREV-CATEGORY
                       PERFORM CATEGORY-BREAK
                   END-IF
               END-IF

               *> PAGE BREAK CHECK
               IF LINE-COUNT > LINES-PER-PAGE
                   PERFORM PRINT-HEADINGS
               END-IF

               *> CALCULATE ROW
               COMPUTE CALC-ROW-VAL = IN-QUANTITY(F-IDX) * IN-PRICE(F-IDX)

               *> ADD TO ACCUMULATORS
               ADD IN-QUANTITY(F-IDX) TO SUB-QTY
               ADD CALC-ROW-VAL       TO SUB-TOTAL-VAL

               *> PRINT DETAIL
               MOVE IN-CATEGORY(F-IDX)  TO PRN-CAT
               MOVE IN-ITEM-NAME(F-IDX) TO PRN-ITEM
               MOVE IN-QUANTITY(F-IDX)  TO PRN-QTY
               MOVE IN-PRICE(F-IDX)     TO PRN-PRICE
               MOVE CALC-ROW-VAL        TO PRN-ROW-TOT
               
               DISPLAY DETAIL-LINE
               ADD 1 TO LINE-COUNT
               
               *> CLEAR CATEGORY ON PRINT FOR VISUAL CLEANLINESS
               *> MOVE SPACES TO PRN-CAT.
           END-IF.
           
           ADD 1 TO F-IDX.

       *> ---------------------------------------------------
       *> CONTROL BREAK HANDLER
       *> ---------------------------------------------------
       CATEGORY-BREAK.
           MOVE SUB-TOTAL-VAL TO PRN-SUB-VAL.
           DISPLAY SUBTOTAL-LINE.
           DISPLAY " ".
           ADD 2 TO LINE-COUNT.

           *> ROLL UP TO GRAND TOTALS
           ADD SUB-QTY TO GRAND-QTY.
           ADD SUB-TOTAL-VAL TO GRAND-TOTAL-VAL.

           *> RESET SUB ACCUMULATORS
           MOVE 0 TO SUB-QTY.
           MOVE 0 TO SUB-TOTAL-VAL.

           *> UPDATE KEY
           IF F-IDX <= 10
               MOVE IN-CATEGORY(F-IDX) TO PREV-CATEGORY
           END-IF.

       *> ---------------------------------------------------
       *> PRINTING UTILITIES
       *> ---------------------------------------------------
       PRINT-HEADINGS.
           ADD 1 TO PAGE-NUM.
           MOVE PAGE-NUM TO PRN-PAGE-NUM.
           DISPLAY " ".
           DISPLAY HEADER-1.
           DISPLAY HEADER-LINE.
           DISPLAY HEADER-2.
           DISPLAY HEADER-LINE.
           MOVE 4 TO LINE-COUNT.

       PRINT-GRAND-TOTAL.
           DISPLAY HEADER-LINE.
           MOVE GRAND-TOTAL-VAL TO PRN-GRAND-VAL.
           DISPLAY GRAND-TOTAL-LINE.
           DISPLAY HEADER-LINE.

       *> ---------------------------------------------------
       *> MOCK DATA LOADER
       *> ---------------------------------------------------
       LOAD-MOCK-DATA.
           *> FOOD CATEGORY
           MOVE "FOOD      " TO IN-CATEGORY(1).
           MOVE "TUNA TREATS    " TO IN-ITEM-NAME(1).
           MOVE 100 TO IN-QUANTITY(1).
           MOVE 5.50 TO IN-PRICE(1).
           
           MOVE "FOOD      " TO IN-CATEGORY(2).
           MOVE "CATNIP DRY     " TO IN-ITEM-NAME(2).
           MOVE 50 TO IN-QUANTITY(2).
           MOVE 12.00 TO IN-PRICE(2).
           
           MOVE "FOOD      " TO IN-CATEGORY(3).
           MOVE "SALMON PATE    " TO IN-ITEM-NAME(3).
           MOVE 200 TO IN-QUANTITY(3).
           MOVE 2.25 TO IN-PRICE(3).
           
           *> TOYS CATEGORY
           MOVE "TOYS      " TO IN-CATEGORY(4).
           MOVE "LASER POINTER  " TO IN-ITEM-NAME(4).
           MOVE 10 TO IN-QUANTITY(4).
           MOVE 25.00 TO IN-PRICE(4).
           
           MOVE "TOYS      " TO IN-CATEGORY(5).
           MOVE "YARN BALL      " TO IN-ITEM-NAME(5).
           MOVE 500 TO IN-QUANTITY(5).
           MOVE 1.50 TO IN-PRICE(5).
           
           MOVE "TOYS      " TO IN-CATEGORY(6).
           MOVE "SCRATCH POST   " TO IN-ITEM-NAME(6).
           MOVE 20 TO IN-QUANTITY(6).
           MOVE 45.00 TO IN-PRICE(6).
           
           MOVE "TOYS      " TO IN-CATEGORY(7).
           MOVE "MOUSE RATTLE   " TO IN-ITEM-NAME(7).
           MOVE 100 TO IN-QUANTITY(7).
           MOVE 3.00 TO IN-PRICE(7).
           
           *> TECH CATEGORY
           MOVE "TECH      " TO IN-CATEGORY(8).
           MOVE "FLUX CAPACITOR " TO IN-ITEM-NAME(8).
           MOVE 1 TO IN-QUANTITY(8).
           MOVE 1500.00 TO IN-PRICE(8).
           
           MOVE "TECH      " TO IN-CATEGORY(9).
           MOVE "GPS COLLAR     " TO IN-ITEM-NAME(9).
           MOVE 10 TO IN-QUANTITY(9).
           MOVE 99.00 TO IN-PRICE(9).
           
           MOVE "TECH      " TO IN-CATEGORY(10).
           MOVE "AUTO-FEEDER    " TO IN-ITEM-NAME(10).
           MOVE 5 TO IN-QUANTITY(10).
           MOVE 150.00 TO IN-PRICE(10).

       PRINT-TITLE-ART.
           DISPLAY " ".
           DISPLAY "  ██████╗  █████╗ ████████╗         ██████╗  ██████╗ ".
           DISPLAY " ██╔════╝ ██╔══██╗╚══██╔══╝        ██╔════╝ ██╔═══██╗".
           DISPLAY " ██║      ███████║   ██║           ██║      ██║   ██║".
           DISPLAY " ██║      ██╔══██║   ██║           ██║      ██║   ██║".
           DISPLAY " ╚██████╗ ██║  ██║   ██║           ╚██████╗ ╚██████╔╝".
           DISPLAY "  ╚═════╝ ╚═╝  ╚═╝   ╚═╝            ╚═════╝  ╚═════╝ ".
           DISPLAY " ".
           DISPLAY "        GLOBAL INVENTORY BATCH PROCESSOR v1.0".
           DISPLAY " ".
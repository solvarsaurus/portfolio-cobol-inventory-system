IDENTIFICATION DIVISION.
       PROGRAM-ID. CAT-CO-LOGISTICS.
       AUTHOR. ANDY - SOLVARSAURUS GITHUB.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       *> ---------------------------------------------------
       *> SIMULATED INPUT FILE (HARDCODED FOR PORTABILITY)
       *> NOTE: ***USUALLY THIS WOULD BE AN 'FD' IN FILE SECTION
       *> ---------------------------------------------------
       78  MAX-RECORDS                VALUE 10.

       01  INTERNAL-FILE.
           05  FILE-RECORD OCCURS MAX-RECORDS TIMES INDEXED BY F-IDX.
               10  IN-CATEGORY     PIC X(10).
               10  IN-ITEM-NAME    PIC X(15).
               10  IN-QUANTITY     PIC 9(4).
               10  IN-PRICE        PIC 9(4)V99.

       *> ---------------------------------------------------
       *> REPORT VARIABLES
       *> ---------------------------------------------------
       01  REPORT-FLAGS.
           05  END-OF-FILE        PIC X(1) VALUE 'N'.
               88  NO-MORE-DATA    VALUE 'Y'.

       01  PREV-CATEGORY          PIC X(10).

       *> 9999 x 9999.99 needs 8 integer digits; ten rows need 9.
       01  ACCUMULATORS.
           05  SUB-TOTAL-VAL      PIC 9(9)V99 VALUE 0.
           05  GRAND-TOTAL-VAL    PIC 9(9)V99 VALUE 0.
           05  CALC-ROW-VAL       PIC 9(8)V99.

       *> LINE-COUNT starts high so the first record prints the heading.
       01  PAGE-CONTROL.
           05  LINE-COUNT         PIC 9(2) VALUE 99.
           05  PAGE-NUM           PIC 9(2) VALUE 0.
           05  LINES-PER-PAGE     PIC 9(2) VALUE 25.

       *> ---------------------------------------------------
       *> OUTPUT FORMATTING (PRINT LINES)
       *> Every money field ends in column 62.
       *> ---------------------------------------------------
       01  HEADER-1.
           05  FILLER             PIC X(20) VALUE "DATE: 10/25/1985".
           05  FILLER             PIC X(12) VALUE SPACES.
           05  FILLER             PIC X(16) VALUE "CAT-CO LOGISTICS".
           05  FILLER             PIC X(6)  VALUE SPACES.
           05  FILLER             PIC X(6)  VALUE "PAGE: ".
           05  PRN-PAGE-NUM       PIC Z9.

       01  HEADER-2.
           05  FILLER             PIC X(12) VALUE "CATEGORY".
           05  FILLER             PIC X(17) VALUE "ITEM".
           05  FILLER             PIC X(5)  VALUE "  QTY".
           05  FILLER             PIC X(2)  VALUE SPACES.
           05  FILLER             PIC X(9)  VALUE "    PRICE".
           05  FILLER             PIC X(2)  VALUE SPACES.
           05  FILLER             PIC X(15) VALUE "    TOTAL VALUE".

       01  HEADER-LINE.
           05  FILLER             PIC X(62) VALUE ALL "-".

       01  DETAIL-LINE.
           05  PRN-CAT            PIC X(12).
           05  PRN-ITEM           PIC X(17).
           05  PRN-QTY            PIC Z,ZZ9.
           05  FILLER             PIC X(2) VALUE SPACES.
           05  PRN-PRICE          PIC $$,$$9.99.
           05  FILLER             PIC X(2) VALUE SPACES.
           05  PRN-ROW-TOT        PIC $$$$,$$$,$$9.99.

       01  SUBTOTAL-LINE.
           05  FILLER             PIC X(29) VALUE SPACES.
           05  FILLER             PIC X(18) VALUE "   * CATEGORY SUB:".
           05  PRN-SUB-VAL        PIC $$$$,$$$,$$9.99.

       01  GRAND-TOTAL-LINE.
           05  FILLER             PIC X(29) VALUE SPACES.
           05  FILLER             PIC X(18) VALUE " *** GRAND TOTAL :".
           05  PRN-GRAND-VAL      PIC $$$$,$$$,$$9.99.

       PROCEDURE DIVISION.
       MAIN-LOGIC.
           PERFORM LOAD-MOCK-DATA.
           PERFORM PRINT-TITLE-ART.

           MOVE IN-CATEGORY(1) TO PREV-CATEGORY.
           PERFORM PROCESS-RECORD
               VARYING F-IDX FROM 1 BY 1
               UNTIL F-IDX > MAX-RECORDS OR NO-MORE-DATA.

           PERFORM CATEGORY-BREAK.
           PERFORM PRINT-GRAND-TOTAL.

           DISPLAY " ".
           DISPLAY "BATCH COMPLETED SUCCESSFULLY."
           STOP RUN.

       *> ---------------------------------------------------
       *> CORE BATCH LOGIC
       *> ---------------------------------------------------
       PROCESS-RECORD.
           IF FILE-RECORD(F-IDX) = SPACES
               SET NO-MORE-DATA TO TRUE
           ELSE
               IF IN-CATEGORY(F-IDX) NOT = PREV-CATEGORY
                   PERFORM CATEGORY-BREAK
                   MOVE IN-CATEGORY(F-IDX) TO PREV-CATEGORY
               END-IF

               PERFORM CHECK-PAGE

               COMPUTE CALC-ROW-VAL = IN-QUANTITY(F-IDX) * IN-PRICE(F-IDX)
                   ON SIZE ERROR
                       DISPLAY "ROW VALUE OVERFLOW, RECORD " F-IDX
                       STOP RUN
               END-COMPUTE
               ADD CALC-ROW-VAL TO SUB-TOTAL-VAL

               MOVE IN-CATEGORY(F-IDX)  TO PRN-CAT
               MOVE IN-ITEM-NAME(F-IDX) TO PRN-ITEM
               MOVE IN-QUANTITY(F-IDX)  TO PRN-QTY
               MOVE IN-PRICE(F-IDX)     TO PRN-PRICE
               MOVE CALC-ROW-VAL        TO PRN-ROW-TOT
               DISPLAY DETAIL-LINE
               ADD 1 TO LINE-COUNT
           END-IF.

       *> ---------------------------------------------------
       *> CONTROL BREAK HANDLER: print, roll up, reset
       *> ---------------------------------------------------
       CATEGORY-BREAK.
           PERFORM CHECK-PAGE.
           MOVE SUB-TOTAL-VAL TO PRN-SUB-VAL.
           DISPLAY SUBTOTAL-LINE.
           DISPLAY " ".
           ADD 2 TO LINE-COUNT.

           ADD SUB-TOTAL-VAL TO GRAND-TOTAL-VAL.
           MOVE 0 TO SUB-TOTAL-VAL.

       *> ---------------------------------------------------
       *> PRINTING UTILITIES
       *> ---------------------------------------------------
       *> Room for the biggest print (the 2-line subtotal) or new page.
       CHECK-PAGE.
           IF LINE-COUNT + 2 > LINES-PER-PAGE
               PERFORM PRINT-HEADINGS
           END-IF.

       PRINT-HEADINGS.
           ADD 1 TO PAGE-NUM.
           MOVE PAGE-NUM TO PRN-PAGE-NUM.
           DISPLAY " ".
           DISPLAY HEADER-1.
           DISPLAY HEADER-LINE.
           DISPLAY HEADER-2.
           DISPLAY HEADER-LINE.
           MOVE 5 TO LINE-COUNT.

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

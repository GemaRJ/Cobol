*> =====================================================================
*> Archivo: 07_Modularizacion.cbl
*> Objetivo: Modularizacion interna con PERFORM de parrafos y GOBACK/STOP
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. MODULARIZACION-COBOL.

DATA DIVISION.
*> Variables en memoria compartidas entre los parrafos del programa
WORKING-STORAGE SECTION.

01 WS-IMPORTE-BASE   PIC 9(6)V99   VALUE 500.00.
01 WS-TASA-COMISION  PIC 9V999     VALUE 0.025.  *> 2.5% de comisión
01 WS-COMISION-CALC  PIC 9(6)V99   VALUE 0.
01 WS-TOTAL-CALC     PIC 9(6)V99   VALUE 0.

01 WS-BASE-EDIT      PIC ZZZ,ZZ9.99.
01 WS-COMISION-EDIT  PIC ZZZ,ZZ9.99.
01 WS-TOTAL-EDIT     PIC ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> Invocamos cada etapa como un bloque independiente y legible
    PERFORM CALCULAR-OPERACION
    PERFORM FORMATEAR-SALIDA
    PERFORM MOSTRAR-RESUMEN

    *> Detiene el programa principal antes de que caiga en los párrafos siguientes
    STOP RUN.

CALCULAR-OPERACION.
    COMPUTE WS-COMISION-CALC ROUNDED =
        WS-IMPORTE-BASE * WS-TASA-COMISION
    COMPUTE WS-TOTAL-CALC =
        WS-IMPORTE-BASE + WS-COMISION-CALC.

FORMATEAR-SALIDA.
    MOVE WS-IMPORTE-BASE  TO WS-BASE-EDIT
    MOVE WS-COMISION-CALC TO WS-COMISION-EDIT
    MOVE WS-TOTAL-CALC    TO WS-TOTAL-EDIT.

MOSTRAR-RESUMEN.
    DISPLAY "========================================="
    DISPLAY "Base:     " FUNCTION TRIM(WS-BASE-EDIT) " EUR"
    DISPLAY "Comision: " FUNCTION TRIM(WS-COMISION-EDIT) " EUR"
    DISPLAY "Total:    " FUNCTION TRIM(WS-TOTAL-EDIT) " EUR"
    DISPLAY "=========================================".
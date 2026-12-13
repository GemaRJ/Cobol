*> =====================================================================
*> Archivo: 05_Tablas.cbl
*> Objetivo: Tablas en COBOL con OCCURS y recorrido con PERFORM VARYING
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. TABLAS-COBOL.

DATA DIVISION.
*> Zona de variables y tablas en memoria
WORKING-STORAGE SECTION.

*> Índice para recorrer las posiciones de la tabla (empieza en 1 en COBOL)
01 WS-INDICE         PIC 9(2)      VALUE 1.

*> Tabla de grupo con 5 movimientos bancarios (concepto e importe)
01 WS-TABLA-MOVIMIENTOS.
   05 WS-MOVIMIENTO OCCURS 5 TIMES.
      10 WS-CONCEPTO   PIC X(20)     VALUE SPACES.
      10 WS-IMPORTE    PIC S9(6)V99  VALUE 0.

*> Variables para calcular el total y formatear la salida por pantalla
01 WS-TOTAL          PIC S9(7)V99  VALUE 0.
01 WS-IMPORTE-EDIT   PIC -ZZZ,ZZ9.99.
01 WS-TOTAL-EDIT     PIC -Z,ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> 1. Cargamos datos de ejemplo en las 5 posiciones de la tabla
    MOVE "Nomina"          TO WS-CONCEPTO(1)
    MOVE 1800.00           TO WS-IMPORTE(1)

    MOVE "Alquiler"        TO WS-CONCEPTO(2)
    MOVE -650.00           TO WS-IMPORTE(2)

    MOVE "Supermercado"    TO WS-CONCEPTO(3)
    MOVE -120.50           TO WS-IMPORTE(3)

    MOVE "Reembolso"       TO WS-CONCEPTO(4)
    MOVE 45.25             TO WS-IMPORTE(4)

    MOVE "Luz y fibra"     TO WS-CONCEPTO(5)
    MOVE -78.10            TO WS-IMPORTE(5)

    DISPLAY "========================================="
    DISPLAY "       RESUMEN DE MOVIMIENTOS (OCCURS)   "
    DISPLAY "========================================="

    *> 2. Recorremos la tabla de 1 a 5 sumando cada importe al total
    PERFORM VARYING WS-INDICE FROM 1 BY 1 UNTIL WS-INDICE > 5
        MOVE WS-IMPORTE(WS-INDICE) TO WS-IMPORTE-EDIT
        ADD WS-IMPORTE(WS-INDICE) TO WS-TOTAL

        DISPLAY "Pos " WS-INDICE " | "
                FUNCTION TRIM(WS-CONCEPTO(WS-INDICE))
                " | "
                FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
    END-PERFORM

    *> 3. Mostramos el balance total formateado
    MOVE WS-TOTAL TO WS-TOTAL-EDIT
    DISPLAY "-----------------------------------------"
    DISPLAY "Balance total: " FUNCTION TRIM(WS-TOTAL-EDIT) " EUR"
    DISPLAY "========================================="

    *> Finaliza la ejecución (se mantiene una línea en blanco al final)
    STOP RUN.
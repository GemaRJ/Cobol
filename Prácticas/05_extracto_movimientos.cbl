*> =====================================================================
*> Archivo: 05_extracto_movimientos.cbl
*> Objetivo: Practicar tablas (OCCURS) registrando y listando movimientos
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. EXTRACTO-MOVIMIENTOS.

DATA DIVISION.
*> Zona de variables y tabla de movimientos en memoria
WORKING-STORAGE SECTION.

*> Saldo inicial y contador de movimientos guardados en la tabla
01 WS-SALDO            PIC S9(7)V99  VALUE 1500.00. *> Saldo inicial de prueba
01 WS-NUM-MOVS         PIC 9(2)      VALUE 0.        *> Cantidad real de movimientos registrados (máximo 5)
01 WS-MAX-MOVS         PIC 9(2)      VALUE 5.        *> Capacidad máxima de la tabla
01 WS-SIGUIENTE-MOV    PIC 9(2)      VALUE 0.        *> Número del siguiente movimiento a mostrar

*> Control del bucle de registro de movimientos
01 WS-TERMINAR         PIC X(1)      VALUE "N".      *> "S" cuando se elige FIN o se llena la tabla
01 WS-TIPO-TXT         PIC X(15)     VALUE SPACES.  *> Tipo introducido por el usuario
01 WS-TIPO-NORM        PIC X(15)     VALUE SPACES.  *> Tipo limpio y en mayúsculas
01 WS-CONCEPTO-TXT     PIC X(20)     VALUE SPACES.  *> Concepto introducido por consola
01 WS-IMPORTE-TXT      PIC X(15)     VALUE SPACES.  *> Importe leído como texto
01 WS-IMPORTE-NUM      PIC 9(6)V99   VALUE 0.         *> Importe positivo validado

*> Tabla de hasta 5 movimientos registrados
01 WS-TABLA-MOVS.
   05 WS-MOV OCCURS 5 TIMES.
      10 WS-MOV-TIPO     PIC X(10)     VALUE SPACES.
      10 WS-MOV-CONCEPTO PIC X(20)     VALUE SPACES.
      10 WS-MOV-IMPORTE  PIC S9(6)V99  VALUE 0.

*> Índice para recorrer la tabla al mostrar el extracto
01 WS-IDX              PIC 9(2)      VALUE 1.

*> Variables de edición para mostrar importes limpios por consola
01 WS-IMPORTE-EDIT     PIC -ZZZ,ZZ9.99.
01 WS-SALDO-EDIT       PIC -Z,ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "========================================="
    DISPLAY "   REGISTRO DE MOVIMIENTOS (MAX 5)       "
    DISPLAY "   Saldo inicial: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    DISPLAY "========================================="

    *> 1. Bucle para registrar movimientos hasta escribir FIN o llegar a 5
    PERFORM UNTIL WS-TERMINAR = "S" OR WS-NUM-MOVS >= WS-MAX-MOVS
        COMPUTE WS-SIGUIENTE-MOV = WS-NUM-MOVS + 1
        DISPLAY "-----------------------------------------"
        DISPLAY "Movimiento " WS-SIGUIENTE-MOV " de " WS-MAX-MOVS
        DISPLAY "Tipo (INGRESO, RETIRO, FIN): "
        ACCEPT WS-TIPO-TXT

        MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-TIPO-TXT))
             TO WS-TIPO-NORM

        EVALUATE FUNCTION TRIM(WS-TIPO-NORM)
            WHEN "FIN"
                MOVE "S" TO WS-TERMINAR
                DISPLAY "Registro finalizado por el usuario."

            WHEN "INGRESO"
                DISPLAY "Concepto: "
                ACCEPT WS-CONCEPTO-TXT
                DISPLAY "Importe a ingresar: "
                ACCEPT WS-IMPORTE-TXT
                COMPUTE WS-IMPORTE-NUM =
                    FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

                IF WS-IMPORTE-NUM > 0
                    ADD 1 TO WS-NUM-MOVS
                    MOVE "INGRESO" TO WS-MOV-TIPO(WS-NUM-MOVS)
                    MOVE FUNCTION TRIM(WS-CONCEPTO-TXT)
                         TO WS-MOV-CONCEPTO(WS-NUM-MOVS)
                    MOVE WS-IMPORTE-NUM TO WS-MOV-IMPORTE(WS-NUM-MOVS)
                    ADD WS-IMPORTE-NUM TO WS-SALDO

                    MOVE WS-IMPORTE-NUM TO WS-IMPORTE-EDIT
                    DISPLAY "Guardado INGRESO: +"
                            FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
                ELSE
                    DISPLAY "Error: el importe debe ser mayor que 0."
                END-IF

            WHEN "RETIRO"
                DISPLAY "Concepto: "
                ACCEPT WS-CONCEPTO-TXT
                DISPLAY "Importe a retirar: "
                ACCEPT WS-IMPORTE-TXT
                COMPUTE WS-IMPORTE-NUM =
                    FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

                IF WS-IMPORTE-NUM <= 0
                    DISPLAY "Error: el importe debe ser mayor que 0."
                ELSE
                    IF WS-IMPORTE-NUM <= WS-SALDO
                        SUBTRACT WS-IMPORTE-NUM FROM WS-SALDO
                        ADD 1 TO WS-NUM-MOVS
                        MOVE "RETIRO" TO WS-MOV-TIPO(WS-NUM-MOVS)
                        MOVE FUNCTION TRIM(WS-CONCEPTO-TXT)
                             TO WS-MOV-CONCEPTO(WS-NUM-MOVS)
                        COMPUTE WS-MOV-IMPORTE(WS-NUM-MOVS) =
                            0 - WS-IMPORTE-NUM

                        MOVE WS-MOV-IMPORTE(WS-NUM-MOVS) TO WS-IMPORTE-EDIT
                        DISPLAY "Guardado RETIRO: "
                                FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
                    ELSE
                        MOVE WS-SALDO TO WS-SALDO-EDIT
                        DISPLAY "Saldo insuficiente. Disponible: "
                                FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
                    END-IF
                END-IF

            WHEN OTHER
                DISPLAY "Tipo no valido. Usa INGRESO, RETIRO o FIN."
        END-EVALUATE
    END-PERFORM

    *> 2. Recorremos solo las filas realmente registradas en la tabla
    DISPLAY "========================================="
    DISPLAY "           EXTRACTO DE MOVIMIENTOS       "
    DISPLAY "========================================="

    IF WS-NUM-MOVS = 0
        DISPLAY "No se registraron movimientos."
    ELSE
        PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > WS-NUM-MOVS
            MOVE WS-MOV-IMPORTE(WS-IDX) TO WS-IMPORTE-EDIT
            DISPLAY WS-IDX ". [" FUNCTION TRIM(WS-MOV-TIPO(WS-IDX)) "] "
                    FUNCTION TRIM(WS-MOV-CONCEPTO(WS-IDX))
                    " -> " FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
        END-PERFORM
    END-IF

    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "-----------------------------------------"
    DISPLAY "Movimientos registrados: " WS-NUM-MOVS
    DISPLAY "Saldo final:             " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    DISPLAY "========================================="

    *> Finaliza la ejecución (se mantiene una línea en blanco al final)
    STOP RUN.
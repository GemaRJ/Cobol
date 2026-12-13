*> =====================================================================
*> Archivo: 04_cajero_condicionales.cbl
*> Objetivo: Practicar IF / ELSE / END-IF y EVALUATE en un cajero sencillo
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. CAJERO-CONDICIONALES.

DATA DIVISION.
*> Zona de variables en memoria para saldo, entradas y resultados
WORKING-STORAGE SECTION.

*> Saldo de la cuenta y datos introducidos por consola
01 WS-SALDO          PIC 9(6)V99   VALUE 1500.00. *> Saldo inicial de prueba
01 WS-OPERACION-TXT  PIC X(15)     VALUE SPACES.  *> Operación introducida por el usuario
01 WS-OPERACION-NORM PIC X(15)     VALUE SPACES.  *> Operación limpia y en mayúsculas
01 WS-IMPORTE-TXT    PIC X(15)     VALUE SPACES.  *> Importe leído como texto
01 WS-IMPORTE-NUM    PIC 9(6)V99   VALUE 0.         *> Importe convertido a número

*> Variables de edición para mostrar importes limpios por pantalla
01 WS-IMPORTE-EDIT   PIC ZZZ,ZZ9.99.
01 WS-SALDO-EDIT     PIC ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> 1. Mostrar saldo inicial y solicitar operación e importe
    MOVE WS-SALDO TO WS-SALDO-EDIT.
    DISPLAY "=========================================".
    DISPLAY "Saldo disponible: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR".
    DISPLAY "Operaciones: INGRESO, RETIRO, CONSULTA".
    DISPLAY "Introduce la operacion: ".
    ACCEPT WS-OPERACION-TXT.

    *> Normalizamos la operación eliminando espacios y pasando a mayúsculas
    MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-OPERACION-TXT))
         TO WS-OPERACION-NORM.

    *> 2. Seleccionar acción principal con EVALUATE
    EVALUATE FUNCTION TRIM(WS-OPERACION-NORM)
        WHEN "CONSULTA"
            MOVE WS-SALDO TO WS-SALDO-EDIT
            DISPLAY "Consulta realizada. Saldo actual: "
                    FUNCTION TRIM(WS-SALDO-EDIT) " EUR"

        WHEN "INGRESO"
            DISPLAY "Introduce el importe a ingresar: "
            ACCEPT WS-IMPORTE-TXT
            COMPUTE WS-IMPORTE-NUM =
                FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

            *> Validamos que el importe sea mayor que cero antes de sumar
            IF WS-IMPORTE-NUM > 0
                ADD WS-IMPORTE-NUM TO WS-SALDO
                MOVE WS-IMPORTE-NUM TO WS-IMPORTE-EDIT
                MOVE WS-SALDO TO WS-SALDO-EDIT
                DISPLAY "Ingreso realizado: +"
                        FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
                DISPLAY "Nuevo saldo:       "
                        FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
            ELSE
                DISPLAY "Error: el importe del ingreso debe ser mayor que 0."
            END-IF

        WHEN "RETIRO"
            DISPLAY "Introduce el importe a retirar: "
            ACCEPT WS-IMPORTE-TXT
            COMPUTE WS-IMPORTE-NUM =
                FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

            *> Primero comprobamos que el importe sea válido y luego que haya saldo
            IF WS-IMPORTE-NUM <= 0
                DISPLAY "Error: el importe del retiro debe ser mayor que 0."
            ELSE
                IF WS-IMPORTE-NUM <= WS-SALDO
                    SUBTRACT WS-IMPORTE-NUM FROM WS-SALDO
                    MOVE WS-IMPORTE-NUM TO WS-IMPORTE-EDIT
                    MOVE WS-SALDO TO WS-SALDO-EDIT
                    DISPLAY "Retiro autorizado: -"
                            FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
                    DISPLAY "Nuevo saldo:       "
                            FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
                ELSE
                    MOVE WS-SALDO TO WS-SALDO-EDIT
                    DISPLAY "Saldo insuficiente. Disponible: "
                            FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
                END-IF
            END-IF

        WHEN OTHER
            DISPLAY "Operacion no valida. Usa INGRESO, RETIRO o CONSULTA."
    END-EVALUATE.

    DISPLAY "=========================================".

    *> Siempre dejar una línea vacía al final
    STOP RUN.
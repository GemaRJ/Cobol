*> =====================================================================
*> Archivo: 03_Condicionales.cbl
*> Objetivo: Estructuras condicionales IF / ELSE / END-IF y EVALUATE
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. CONDICIONALES-COBOL.

DATA DIVISION.
*> Zona de variables en memoria para probar condiciones y decisiones
WORKING-STORAGE SECTION.

*> Saldo disponible y operación solicitada (normalizada en mayúsculas)
01 WS-SALDO          PIC 9(6)V99   VALUE 1000.00.
01 WS-IMPORTE        PIC 9(6)V99   VALUE 350.00.
01 WS-OPERACION      PIC X(15)     VALUE "retiro".
01 WS-OPERACION-NORM PIC X(15)     VALUE SPACES.
01 WS-SALDO-EDIT     PIC ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> Normalizamos el código de operación con TRIM y UPPER-CASE
    MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-OPERACION))
         TO WS-OPERACION-NORM.

    *> 1. IF / ELSE / END-IF: comprobar si el importe es válido (mayor que 0)
    IF WS-IMPORTE > 0
        DISPLAY "Importe valido detectado."
    ELSE
        DISPLAY "El importe debe ser mayor que cero."
    END-IF.

    *> 2. EVALUATE: seleccionar comportamiento según el tipo de operación
    EVALUATE FUNCTION TRIM(WS-OPERACION-NORM)
        WHEN "INGRESO"
            ADD WS-IMPORTE TO WS-SALDO
            DISPLAY "Operacion INGRESO realizada."
        WHEN "RETIRO"
            *> Condición anidada para verificar si hay saldo suficiente
            IF WS-IMPORTE <= WS-SALDO
                SUBTRACT WS-IMPORTE FROM WS-SALDO
                DISPLAY "Operacion RETIRO autorizada."
            ELSE
                DISPLAY "Saldo insuficiente para realizar el retiro."
            END-IF
        WHEN "CONSULTA"
            DISPLAY "Consulta de saldo solicitada."
        WHEN OTHER
            DISPLAY "Operacion no reconocida."
    END-EVALUATE.

    *> 3. Mostrar el saldo final formateado
    MOVE WS-SALDO TO WS-SALDO-EDIT.
    DISPLAY "Saldo resultante: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR".

    *> Siempre dejar una línea vacía al final
    STOP RUN.
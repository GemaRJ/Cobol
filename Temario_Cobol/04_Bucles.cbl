*> =====================================================================
*> Archivo: 04_Bucles.cbl
*> Objetivo: Bucles en COBOL con PERFORM (UNTIL, TEST AFTER y VARYING)
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. BUCLES-COBOL.

DATA DIVISION.
*> Zona de variables en memoria para controlar contadores y condiciones
WORKING-STORAGE SECTION.

*> Control para bucle tipo while (PERFORM UNTIL)
01 WS-CONTADOR-WHILE  PIC 9(2) VALUE 1.

*> Control para bucle tipo do-while (PERFORM WITH TEST AFTER UNTIL)
01 WS-INTENTOS        PIC 9(2) VALUE 0.
01 WS-PIN-VALIDO      PIC X(1) VALUE "N".

*> Control para bucle tipo for (PERFORM VARYING)
01 WS-MES             PIC 9(2) VALUE 1.
01 WS-CUOTA-MENSUAL   PIC 9(4)V99 VALUE 120.00.
01 WS-TOTAL-ANUAL     PIC 9(6)V99 VALUE 0.
01 WS-TOTAL-EDIT      PIC ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> 1. Bucle tipo WHILE: comprueba la condición ANTES de entrar
    DISPLAY "--- 1. Bucle tipo WHILE (PERFORM UNTIL) ---".
    PERFORM UNTIL WS-CONTADOR-WHILE > 3
        DISPLAY "Iteracion WHILE numero: " WS-CONTADOR-WHILE
        ADD 1 TO WS-CONTADOR-WHILE
    END-PERFORM.

    *> 2. Bucle tipo DO-WHILE: ejecuta al menos una vez y evalúa al final
    *>    Simulamos que en el primer intento ya se valida el PIN
    DISPLAY "--- 2. Bucle tipo DO-WHILE (WITH TEST AFTER) ---".
    PERFORM WITH TEST AFTER UNTIL WS-PIN-VALIDO = "S"
        ADD 1 TO WS-INTENTOS
        DISPLAY "Comprobando PIN en intento: " WS-INTENTOS
        IF WS-INTENTOS >= 1
            MOVE "S" TO WS-PIN-VALIDO
        END-IF
    END-PERFORM.

    *> 3. Bucle tipo FOR: contador automático con FROM, BY y UNTIL
    *>    Calculamos el acumulado de 6 meses de cuota
    DISPLAY "--- 3. Bucle tipo FOR (PERFORM VARYING) ---".
    PERFORM VARYING WS-MES FROM 1 BY 1 UNTIL WS-MES > 6
        ADD WS-CUOTA-MENSUAL TO WS-TOTAL-ANUAL
        DISPLAY "Mes " WS-MES " procesado."
    END-PERFORM.

    MOVE WS-TOTAL-ANUAL TO WS-TOTAL-EDIT.
    DISPLAY "Total acumulado 6 meses: " FUNCTION TRIM(WS-TOTAL-EDIT) " EUR".

    *> Finaliza la ejecución (se mantiene una línea en blanco al final)
    STOP RUN.

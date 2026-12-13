*> =====================================================================
*> Archivo: 07_cajero_modular.cbl
*> Objetivo: Practicar modularizacion interna con parrafos (PERFORM)
*> Notas sobre subprogramas externos (CALL):
*>   - En el subprograma: declarar variables en LINKAGE SECTION, recibirlas
*>     en PROCEDURE DIVISION USING var1 var2 y cerrar con EXIT PROGRAM.
*>   - Compilar el subprograma como modulo: cobc -m -free subprog.cbl
*>   - Invocarlo desde aqui con: CALL "SUBPROG" USING var1 var2.
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. CAJERO-MODULAR.

DATA DIVISION.
*> Zona de variables en memoria compartidas entre los parrafos
WORKING-STORAGE SECTION.

*> Variables de acceso por PIN
01 WS-PIN-INTRODUCIDO  PIC X(10)     VALUE SPACES.
01 WS-PIN-CORRECTO     PIC X(10)     VALUE "1234".
01 WS-ACCESO-CONCEDIDO PIC X(1)      VALUE "N".
01 WS-INTENTOS-PIN     PIC 9(2)      VALUE 0.

*> Variables del menu y control de salida
01 WS-OPCION-TXT       PIC X(15)     VALUE SPACES.
01 WS-OPCION-NORM      PIC X(15)     VALUE SPACES.
01 WS-SALIR            PIC X(1)      VALUE "N".

*> Variables de saldo, importes y contador de operaciones
01 WS-SALDO            PIC 9(6)V99   VALUE 1500.00.
01 WS-IMPORTE-TXT      PIC X(15)     VALUE SPACES.
01 WS-IMPORTE-NUM      PIC 9(6)V99   VALUE 0.
01 WS-OPERACIONES-OK   PIC 9(3)      VALUE 0.

*> Variables de edicion para mostrar importes limpios
01 WS-IMPORTE-EDIT     PIC ZZZ,ZZ9.99.
01 WS-SALDO-EDIT       PIC ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    DISPLAY "========================================="
    DISPLAY "      CAJERO MODULAR EN COBOL            "
    DISPLAY "========================================="

    PERFORM VALIDAR-ACCESO-PIN
    PERFORM BUCLE-MENU-CAJERO
    PERFORM MOSTRAR-RESUMEN-FINAL

    *> Detiene el programa principal antes de los parrafos auxiliares
    STOP RUN.

VALIDAR-ACCESO-PIN.
    PERFORM WITH TEST AFTER UNTIL WS-ACCESO-CONCEDIDO = "S"
        ADD 1 TO WS-INTENTOS-PIN
        DISPLAY "Introduce tu PIN (prueba 1234): "
        ACCEPT WS-PIN-INTRODUCIDO

        IF FUNCTION TRIM(WS-PIN-INTRODUCIDO) = WS-PIN-CORRECTO
            MOVE "S" TO WS-ACCESO-CONCEDIDO
            DISPLAY "PIN correcto. Acceso concedido."
        ELSE
            DISPLAY "PIN incorrecto. Intento numero: " WS-INTENTOS-PIN
        END-IF
    END-PERFORM.

BUCLE-MENU-CAJERO.
    PERFORM UNTIL WS-SALIR = "S"
        MOVE WS-SALDO TO WS-SALDO-EDIT
        DISPLAY "-----------------------------------------"
        DISPLAY "Saldo actual: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
        DISPLAY "Opciones: CONSULTA, INGRESO, RETIRO, SALIR"
        DISPLAY "Elige una opcion: "
        ACCEPT WS-OPCION-TXT

        MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-OPCION-TXT))
             TO WS-OPCION-NORM

        EVALUATE FUNCTION TRIM(WS-OPCION-NORM)
            WHEN "CONSULTA"
                PERFORM EJECUTAR-CONSULTA
            WHEN "INGRESO"
                PERFORM EJECUTAR-INGRESO
            WHEN "RETIRO"
                PERFORM EJECUTAR-RETIRO
            WHEN "SALIR"
                MOVE "S" TO WS-SALIR
                DISPLAY "Cerrando sesion..."
            WHEN OTHER
                DISPLAY "Opcion no valida. Usa CONSULTA, INGRESO, RETIRO o SALIR."
        END-EVALUATE
    END-PERFORM.

EJECUTAR-CONSULTA.
    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "Saldo disponible: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    ADD 1 TO WS-OPERACIONES-OK.

EJECUTAR-INGRESO.
    DISPLAY "Importe a ingresar: "
    ACCEPT WS-IMPORTE-TXT
    COMPUTE WS-IMPORTE-NUM =
        FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

    IF WS-IMPORTE-NUM > 0
        ADD WS-IMPORTE-NUM TO WS-SALDO
        ADD 1 TO WS-OPERACIONES-OK
        MOVE WS-IMPORTE-NUM TO WS-IMPORTE-EDIT
        MOVE WS-SALDO TO WS-SALDO-EDIT
        DISPLAY "Ingreso OK: +" FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
        DISPLAY "Nuevo saldo: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    ELSE
        DISPLAY "Error: el importe debe ser mayor que 0."
    END-IF.

EJECUTAR-RETIRO.
    DISPLAY "Importe a retirar: "
    ACCEPT WS-IMPORTE-TXT
    COMPUTE WS-IMPORTE-NUM =
        FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

    IF WS-IMPORTE-NUM <= 0
        DISPLAY "Error: el importe debe ser mayor que 0."
    ELSE
        IF WS-IMPORTE-NUM <= WS-SALDO
            SUBTRACT WS-IMPORTE-NUM FROM WS-SALDO
            ADD 1 TO WS-OPERACIONES-OK
            MOVE WS-IMPORTE-NUM TO WS-IMPORTE-EDIT
            MOVE WS-SALDO TO WS-SALDO-EDIT
            DISPLAY "Retiro OK: -" FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
            DISPLAY "Nuevo saldo: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
        ELSE
            MOVE WS-SALDO TO WS-SALDO-EDIT
            DISPLAY "Saldo insuficiente. Disponible: "
                    FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
        END-IF
    END-IF.

MOSTRAR-RESUMEN-FINAL.
    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "========================================="
    DISPLAY "Operaciones completadas: " WS-OPERACIONES-OK
    DISPLAY "Saldo final:             " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    DISPLAY "=========================================".
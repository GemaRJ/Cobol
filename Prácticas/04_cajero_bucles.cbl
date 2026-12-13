*> =====================================================================
*> Archivo: 04_cajero_bucles.cbl
*> Objetivo: Practicar PERFORM UNTIL, WITH TEST AFTER y VARYING en un cajero
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. CAJERO-BUCLES.

DATA DIVISION.
*> Zona de variables en memoria para control de bucles, saldo y formato
WORKING-STORAGE SECTION.

*> Control de acceso con bucle tipo DO-WHILE (al menos un intento)
01 WS-PIN-INTRODUCIDO  PIC X(10)     VALUE SPACES. *> PIN introducido por el usuario
01 WS-PIN-CORRECTO     PIC X(10)     VALUE "1234".   *> PIN de prueba válido
01 WS-ACCESO-CONCEDIDO PIC X(1)      VALUE "N".      *> "S" cuando el PIN es correcto
01 WS-INTENTOS-PIN     PIC 9(2)      VALUE 0.        *> Contador de intentos de PIN

*> Control del menú principal con bucle tipo WHILE
01 WS-OPCION-TXT       PIC X(15)     VALUE SPACES. *> Opción escrita por consola
01 WS-OPCION-NORM      PIC X(15)     VALUE SPACES. *> Opción limpia y en mayúsculas
01 WS-SALIR            PIC X(1)      VALUE "N".      *> "S" para terminar el menú

*> Datos de saldo e importes
01 WS-SALDO            PIC 9(6)V99   VALUE 1500.00. *> Saldo inicial de la cuenta
01 WS-IMPORTE-TXT      PIC X(15)     VALUE SPACES.  *> Importe leído como texto
01 WS-IMPORTE-NUM      PIC 9(6)V99   VALUE 0.         *> Importe convertido a número
01 WS-OPERACIONES-OK   PIC 9(3)      VALUE 0.         *> Cuenta operaciones válidas realizadas

*> Control de bucle tipo FOR para cierre de sesión
01 WS-PASO-CIERRE      PIC 9(2)      VALUE 0.

*> Variables de edición para imprimir importes limpios sin ceros a la izquierda
01 WS-IMPORTE-EDIT     PIC ZZZ,ZZ9.99.
01 WS-SALDO-EDIT       PIC ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    DISPLAY "========================================="
    DISPLAY "       BIENVENIDO AL CAJERO COBOL        "
    DISPLAY "========================================="

    *> 1. Bucle tipo DO-WHILE: solicita el PIN al menos una vez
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
    END-PERFORM

    *> 2. Bucle tipo WHILE: repite el menú hasta que el usuario elija SALIR
    PERFORM UNTIL WS-SALIR = "S"
        MOVE WS-SALDO TO WS-SALDO-EDIT
        DISPLAY "-----------------------------------------"
        DISPLAY "Saldo actual: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
        DISPLAY "Opciones: CONSULTA, INGRESO, RETIRO, SALIR"
        DISPLAY "Elige una opcion: "
        ACCEPT WS-OPCION-TXT

        *> Limpiamos espacios y pasamos a mayúsculas para normalizar la entrada
        MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-OPCION-TXT))
             TO WS-OPCION-NORM

        EVALUATE FUNCTION TRIM(WS-OPCION-NORM)
            WHEN "CONSULTA"
                MOVE WS-SALDO TO WS-SALDO-EDIT
                DISPLAY "Saldo disponible: "
                        FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
                ADD 1 TO WS-OPERACIONES-OK

            WHEN "INGRESO"
                DISPLAY "Importe a ingresar: "
                ACCEPT WS-IMPORTE-TXT
                COMPUTE WS-IMPORTE-NUM =
                    FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

                IF WS-IMPORTE-NUM > 0
                    ADD WS-IMPORTE-NUM TO WS-SALDO
                    ADD 1 TO WS-OPERACIONES-OK
                    MOVE WS-IMPORTE-NUM TO WS-IMPORTE-EDIT
                    MOVE WS-SALDO TO WS-SALDO-EDIT
                    DISPLAY "Ingreso OK: +"
                            FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
                    DISPLAY "Nuevo saldo: "
                            FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
                ELSE
                    DISPLAY "Error: el importe debe ser mayor que 0."
                END-IF

            WHEN "RETIRO"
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
                        DISPLAY "Retiro OK: -"
                                FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
                        DISPLAY "Nuevo saldo: "
                                FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
                    ELSE
                        MOVE WS-SALDO TO WS-SALDO-EDIT
                        DISPLAY "Saldo insuficiente. Disponible: "
                                FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
                    END-IF
                END-IF

            WHEN "SALIR"
                MOVE "S" TO WS-SALIR
                DISPLAY "Cerrando sesion..."

            WHEN OTHER
                DISPLAY "Opcion no valida. Usa CONSULTA, INGRESO, RETIRO o SALIR."
        END-EVALUATE
    END-PERFORM

    *> 3. Bucle tipo FOR: comprobación de cierre de sesión
    PERFORM VARYING WS-PASO-CIERRE FROM 1 BY 1 UNTIL WS-PASO-CIERRE > 3
        DISPLAY "Verificando seguridad de cierre... paso " WS-PASO-CIERRE
    END-PERFORM

    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "========================================="
    DISPLAY "Operaciones completadas: " WS-OPERACIONES-OK
    DISPLAY "Saldo final:             " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    DISPLAY "========================================="

    *> Finaliza la ejecución (se mantiene una línea en blanco al final)
    STOP RUN.
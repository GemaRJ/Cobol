*> =====================================================================
*> Archivo: 08_cajero_integral.cbl
*> Objetivo: Practica integradora final (PIN, menu, tablas, ficheros y
*>           modularizacion interna con parrafos PERFORM)
*> Nota sobre subprogramas externos (CALL):
*>   Si se quisiera aislar el calculo o validacion en otro .cbl:
*>   1. Declarar parametros en LINKAGE SECTION y recibirlos en
*>      PROCEDURE DIVISION USING ... cerrando con EXIT PROGRAM.
*>   2. Compilar como modulo con: cobc -m -free subprograma.cbl
*>   3. Llamar desde aqui con: CALL "SUBPROGRAMA" USING ...
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. CAJERO-INTEGRAL.

ENVIRONMENT DIVISION.
*> Asociacion del fichero logico con el archivo de texto en disco
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT ARCHIVO-EXTRACTO-FINAL
        ASSIGN TO "extracto_final.txt"
        ORGANIZATION IS LINE SEQUENTIAL.

DATA DIVISION.
*> Estructura de cada linea del fichero secuencial
FILE SECTION.
FD ARCHIVO-EXTRACTO-FINAL.
01 REG-LINEA-FINAL       PIC X(90).

*> Zona de variables en memoria compartidas entre todos los parrafos
WORKING-STORAGE SECTION.

*> Acceso por PIN
01 WS-PIN-INTRODUCIDO  PIC X(10)     VALUE SPACES.
01 WS-PIN-CORRECTO     PIC X(10)     VALUE "1234".
01 WS-ACCESO-OK        PIC X(1)      VALUE "N".
01 WS-INTENTOS-PIN     PIC 9(2)      VALUE 0.

*> Menu y control del bucle principal
01 WS-OPCION-TXT       PIC X(15)     VALUE SPACES.
01 WS-OPCION-NORM      PIC X(15)     VALUE SPACES.
01 WS-SALIR            PIC X(1)      VALUE "N".

*> Saldo, importes y contadores
01 WS-SALDO            PIC S9(7)V99  VALUE 1500.00.
01 WS-IMPORTE-TXT      PIC X(15)     VALUE SPACES.
01 WS-IMPORTE-NUM      PIC 9(6)V99   VALUE 0.
01 WS-IMPORTE-SIGNO    PIC S9(6)V99  VALUE 0.
01 WS-CONCEPTO-TXT     PIC X(20)     VALUE SPACES.
01 WS-NUM-MOVS         PIC 9(2)      VALUE 0.
01 WS-MAX-MOVS         PIC 9(2)      VALUE 10.
01 WS-IDX              PIC 9(2)      VALUE 1.

*> Tabla en memoria de movimientos de la sesion (hasta 10)
01 WS-TABLA-MOVIMIENTOS.
   05 WS-MOV OCCURS 10 TIMES.
      10 WS-MOV-TIPO     PIC X(10)     VALUE SPACES.
      10 WS-MOV-CONCEPTO PIC X(20)     VALUE SPACES.
      10 WS-MOV-IMPORTE  PIC S9(6)V99  VALUE 0.

*> Variables para relectura del fichero al final
01 WS-FIN-LECTURA      PIC X(1)      VALUE "N".
01 WS-LINEA-LEIDA      PIC X(90)     VALUE SPACES.

*> Variables de edicion para mostrar importes limpios
01 WS-IMPORTE-EDIT     PIC -ZZZ,ZZ9.99.
01 WS-SALDO-EDIT       PIC -Z,ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    DISPLAY "========================================="
    DISPLAY "      CAJERO INTEGRAL EN COBOL           "
    DISPLAY "========================================="

    PERFORM VALIDAR-ACCESO-PIN
    PERFORM BUCLE-MENU-PRINCIPAL
    PERFORM GUARDAR-EXTRACTO-EN-FICHERO
    PERFORM MOSTRAR-RESUMEN-Y-FICHERO

    *> Cierra la ejecucion del programa principal
    STOP RUN.

VALIDAR-ACCESO-PIN.
    PERFORM WITH TEST AFTER UNTIL WS-ACCESO-OK = "S"
        ADD 1 TO WS-INTENTOS-PIN
        DISPLAY "Introduce tu PIN (prueba 1234): "
        ACCEPT WS-PIN-INTRODUCIDO

        IF FUNCTION TRIM(WS-PIN-INTRODUCIDO) = WS-PIN-CORRECTO
            MOVE "S" TO WS-ACCESO-OK
            DISPLAY "Acceso concedido."
        ELSE
            DISPLAY "PIN incorrecto. Intento numero: " WS-INTENTOS-PIN
        END-IF
    END-PERFORM.

BUCLE-MENU-PRINCIPAL.
    PERFORM UNTIL WS-SALIR = "S"
        MOVE WS-SALDO TO WS-SALDO-EDIT
        DISPLAY "-----------------------------------------"
        DISPLAY "Saldo actual: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
        DISPLAY "Movimientos en sesion: " WS-NUM-MOVS " / " WS-MAX-MOVS
        DISPLAY "Opciones: CONSULTA, INGRESO, RETIRO, SALIR"
        DISPLAY "Elige una opcion: "
        ACCEPT WS-OPCION-TXT

        MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-OPCION-TXT))
             TO WS-OPCION-NORM

        EVALUATE FUNCTION TRIM(WS-OPCION-NORM)
            WHEN "CONSULTA"
                PERFORM EJECUTAR-CONSULTA
            WHEN "INGRESO"
                IF WS-NUM-MOVS < WS-MAX-MOVS
                    PERFORM EJECUTAR-INGRESO
                ELSE
                    DISPLAY "Tabla llena: maximo de 10 movimientos alcanzado."
                END-IF
            WHEN "RETIRO"
                IF WS-NUM-MOVS < WS-MAX-MOVS
                    PERFORM EJECUTAR-RETIRO
                ELSE
                    DISPLAY "Tabla llena: maximo de 10 movimientos alcanzado."
                END-IF
            WHEN "SALIR"
                MOVE "S" TO WS-SALIR
                DISPLAY "Preparando cierre y guardado..."
            WHEN OTHER
                DISPLAY "Opcion no valida. Usa CONSULTA, INGRESO, RETIRO o SALIR."
        END-EVALUATE
    END-PERFORM.

EJECUTAR-CONSULTA.
    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "Saldo disponible: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR".

EJECUTAR-INGRESO.
    DISPLAY "Concepto del ingreso: "
    ACCEPT WS-CONCEPTO-TXT
    DISPLAY "Importe a ingresar: "
    ACCEPT WS-IMPORTE-TXT
    COMPUTE WS-IMPORTE-NUM =
        FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

    IF WS-IMPORTE-NUM > 0
        ADD WS-IMPORTE-NUM TO WS-SALDO
        MOVE WS-IMPORTE-NUM TO WS-IMPORTE-SIGNO
        PERFORM ANOTAR-MOVIMIENTO-EN-TABLA

        MOVE WS-IMPORTE-SIGNO TO WS-IMPORTE-EDIT
        MOVE WS-SALDO TO WS-SALDO-EDIT
        DISPLAY "Ingreso guardado: +" FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
        DISPLAY "Nuevo saldo:      " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    ELSE
        DISPLAY "Error: el importe debe ser mayor que 0."
    END-IF.

EJECUTAR-RETIRO.
    DISPLAY "Concepto del retiro: "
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
            COMPUTE WS-IMPORTE-SIGNO = 0 - WS-IMPORTE-NUM
            PERFORM ANOTAR-MOVIMIENTO-EN-TABLA

            MOVE WS-IMPORTE-SIGNO TO WS-IMPORTE-EDIT
            MOVE WS-SALDO TO WS-SALDO-EDIT
            DISPLAY "Retiro guardado: " FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
            DISPLAY "Nuevo saldo:     " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
        ELSE
            MOVE WS-SALDO TO WS-SALDO-EDIT
            DISPLAY "Saldo insuficiente. Disponible: "
                    FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
        END-IF
    END-IF.

ANOTAR-MOVIMIENTO-EN-TABLA.
    ADD 1 TO WS-NUM-MOVS
    IF WS-IMPORTE-SIGNO >= 0
        MOVE "INGRESO" TO WS-MOV-TIPO(WS-NUM-MOVS)
    ELSE
        MOVE "RETIRO"  TO WS-MOV-TIPO(WS-NUM-MOVS)
    END-IF

    IF FUNCTION TRIM(WS-CONCEPTO-TXT) = SPACES
        MOVE "Sin concepto" TO WS-MOV-CONCEPTO(WS-NUM-MOVS)
    ELSE
        MOVE FUNCTION TRIM(WS-CONCEPTO-TXT)
             TO WS-MOV-CONCEPTO(WS-NUM-MOVS)
    END-IF

    MOVE WS-IMPORTE-SIGNO TO WS-MOV-IMPORTE(WS-NUM-MOVS).

GUARDAR-EXTRACTO-EN-FICHERO.
    OPEN OUTPUT ARCHIVO-EXTRACTO-FINAL

        MOVE SPACES TO REG-LINEA-FINAL
        MOVE WS-SALDO TO WS-SALDO-EDIT
        STRING "SALDO FINAL: "
               FUNCTION TRIM(WS-SALDO-EDIT)
               " EUR | MOVIMIENTOS: "
               WS-NUM-MOVS
               DELIMITED BY SIZE
               INTO REG-LINEA-FINAL
        END-STRING
        WRITE REG-LINEA-FINAL

        IF WS-NUM-MOVS > 0
            PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > WS-NUM-MOVS
                MOVE WS-MOV-IMPORTE(WS-IDX) TO WS-IMPORTE-EDIT
                MOVE SPACES TO REG-LINEA-FINAL
                STRING WS-IDX
                       ". ["
                       FUNCTION TRIM(WS-MOV-TIPO(WS-IDX))
                       "] "
                       FUNCTION TRIM(WS-MOV-CONCEPTO(WS-IDX))
                       " -> "
                       FUNCTION TRIM(WS-IMPORTE-EDIT)
                       " EUR"
                       DELIMITED BY SIZE
                       INTO REG-LINEA-FINAL
                END-STRING
                WRITE REG-LINEA-FINAL
            END-PERFORM
        END-IF

    CLOSE ARCHIVO-EXTRACTO-FINAL.

MOSTRAR-RESUMEN-Y-FICHERO.
    DISPLAY "========================================="
    DISPLAY "      EXTRACTO DE SESION (EN MEMORIA)    "
    DISPLAY "========================================="

    IF WS-NUM-MOVS = 0
        DISPLAY "No se realizaron movimientos en esta sesion."
    ELSE
        PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > WS-NUM-MOVS
            MOVE WS-MOV-IMPORTE(WS-IDX) TO WS-IMPORTE-EDIT
            DISPLAY WS-IDX ". [" FUNCTION TRIM(WS-MOV-TIPO(WS-IDX)) "] "
                    FUNCTION TRIM(WS-MOV-CONCEPTO(WS-IDX))
                    " -> " FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
        END-PERFORM
    END-IF

    DISPLAY "========================================="
    DISPLAY "      CONTENIDO GUARDADO EN FICHERO      "
    DISPLAY "========================================="

    MOVE "N" TO WS-FIN-LECTURA
    OPEN INPUT ARCHIVO-EXTRACTO-FINAL
        PERFORM UNTIL WS-FIN-LECTURA = "S"
            READ ARCHIVO-EXTRACTO-FINAL INTO WS-LINEA-LEIDA
                AT END
                    MOVE "S" TO WS-FIN-LECTURA
                NOT AT END
                    DISPLAY FUNCTION TRIM(WS-LINEA-LEIDA)
            END-READ
        END-PERFORM
    CLOSE ARCHIVO-EXTRACTO-FINAL

    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "-----------------------------------------"
    DISPLAY "Saldo final: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    DISPLAY "=========================================".
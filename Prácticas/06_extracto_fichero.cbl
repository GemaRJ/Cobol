*> =====================================================================
*> Archivo: 06_extracto_fichero.cbl
*> Objetivo: Practicar escritura y lectura de ficheros secuenciales
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. EXTRACTO-FICHERO.

ENVIRONMENT DIVISION.
*> Configuración del fichero lógico asociado al archivo de texto en disco
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT ARCHIVO-EXTRACTO
        ASSIGN TO "extracto_cuenta.txt"
        ORGANIZATION IS LINE SEQUENTIAL.

DATA DIVISION.
*> Estructura del registro del fichero
FILE SECTION.
FD ARCHIVO-EXTRACTO.
01 REG-LINEA-EXTRACTO    PIC X(80).

*> Variables en memoria para gestionar saldo, entradas y lectura
WORKING-STORAGE SECTION.

01 WS-SALDO            PIC S9(7)V99  VALUE 1500.00. *> Saldo inicial de prueba
01 WS-TERMINAR         PIC X(1)      VALUE "N".      *> "S" al elegir FIN
01 WS-TIPO-TXT         PIC X(15)     VALUE SPACES.  *> Operación escrita por el usuario
01 WS-TIPO-NORM        PIC X(15)     VALUE SPACES.  *> Operación limpia y en mayúsculas
01 WS-CONCEPTO-TXT     PIC X(25)     VALUE SPACES.  *> Concepto del movimiento
01 WS-IMPORTE-TXT      PIC X(15)     VALUE SPACES.  *> Importe leído como texto
01 WS-IMPORTE-NUM      PIC 9(6)V99   VALUE 0.         *> Importe numérico validado
01 WS-IMPORTE-SIGNO    PIC S9(6)V99  VALUE 0.         *> Importe con signo (+ o -)

*> Variables para releer el fichero al final
01 WS-FIN-LECTURA      PIC X(1)      VALUE "N".
01 WS-LINEA-LEIDA      PIC X(80)     VALUE SPACES.

*> Variables de edición para mostrar importes limpios por pantalla
01 WS-IMPORTE-EDIT     PIC -ZZZ,ZZ9.99.
01 WS-SALDO-EDIT       PIC -Z,ZZZ,ZZ9.99.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "========================================="
    DISPLAY "   EXTRACTO EN FICHERO (extracto_cuenta.txt)"
    DISPLAY "   Saldo inicial: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    DISPLAY "========================================="

    *> Abrimos el fichero en modo salida para registrar los movimientos
    OPEN OUTPUT ARCHIVO-EXTRACTO

    PERFORM UNTIL WS-TERMINAR = "S"
        DISPLAY "-----------------------------------------"
        DISPLAY "Operacion (INGRESO, RETIRO, FIN): "
        ACCEPT WS-TIPO-TXT

        MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-TIPO-TXT))
             TO WS-TIPO-NORM

        EVALUATE FUNCTION TRIM(WS-TIPO-NORM)
            WHEN "FIN"
                MOVE "S" TO WS-TERMINAR
                DISPLAY "Guardando y cerrando extracto..."

            WHEN "INGRESO"
                DISPLAY "Concepto: "
                ACCEPT WS-CONCEPTO-TXT
                DISPLAY "Importe a ingresar: "
                ACCEPT WS-IMPORTE-TXT
                COMPUTE WS-IMPORTE-NUM =
                    FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT))

                IF WS-IMPORTE-NUM > 0
                    ADD WS-IMPORTE-NUM TO WS-SALDO
                    MOVE WS-IMPORTE-NUM TO WS-IMPORTE-SIGNO
                    MOVE WS-IMPORTE-SIGNO TO WS-IMPORTE-EDIT

                    MOVE SPACES TO REG-LINEA-EXTRACTO
                    STRING "INGRESO | "
                           FUNCTION TRIM(WS-CONCEPTO-TXT)
                           " | +"
                           FUNCTION TRIM(WS-IMPORTE-EDIT)
                           " EUR"
                           DELIMITED BY SIZE
                           INTO REG-LINEA-EXTRACTO
                    END-STRING
                    WRITE REG-LINEA-EXTRACTO

                    DISPLAY "Registrado en fichero: +"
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
                        COMPUTE WS-IMPORTE-SIGNO = 0 - WS-IMPORTE-NUM
                        MOVE WS-IMPORTE-SIGNO TO WS-IMPORTE-EDIT

                        MOVE SPACES TO REG-LINEA-EXTRACTO
                        STRING "RETIRO  | "
                               FUNCTION TRIM(WS-CONCEPTO-TXT)
                               " | "
                               FUNCTION TRIM(WS-IMPORTE-EDIT)
                               " EUR"
                               DELIMITED BY SIZE
                               INTO REG-LINEA-EXTRACTO
                        END-STRING
                        WRITE REG-LINEA-EXTRACTO

                        DISPLAY "Registrado en fichero: "
                                FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR"
                    ELSE
                        MOVE WS-SALDO TO WS-SALDO-EDIT
                        DISPLAY "Saldo insuficiente. Disponible: "
                                FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
                    END-IF
                END-IF

            WHEN OTHER
                DISPLAY "Opcion no valida. Usa INGRESO, RETIRO o FIN."
        END-EVALUATE
    END-PERFORM

    CLOSE ARCHIVO-EXTRACTO

    *> Reabrimos el fichero en modo entrada para comprobar lo guardado
    DISPLAY "========================================="
    DISPLAY "      CONTENIDO LEIDO DESDE EL FICHERO   "
    DISPLAY "========================================="

    MOVE "N" TO WS-FIN-LECTURA
    OPEN INPUT ARCHIVO-EXTRACTO
        PERFORM UNTIL WS-FIN-LECTURA = "S"
            READ ARCHIVO-EXTRACTO INTO WS-LINEA-LEIDA
                AT END
                    MOVE "S" TO WS-FIN-LECTURA
                NOT AT END
                    DISPLAY FUNCTION TRIM(WS-LINEA-LEIDA)
            END-READ
        END-PERFORM
    CLOSE ARCHIVO-EXTRACTO

    MOVE WS-SALDO TO WS-SALDO-EDIT
    DISPLAY "-----------------------------------------"
    DISPLAY "Saldo final: " FUNCTION TRIM(WS-SALDO-EDIT) " EUR"
    DISPLAY "========================================="

    *> Finaliza la ejecución (se mantiene una línea en blanco al final)
    STOP RUN.
*> =====================================================================
*> Archivo: 06_Ficheros.cbl
*> Objetivo: Lectura y escritura de ficheros secuenciales en COBOL
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. FICHEROS-COBOL.

ENVIRONMENT DIVISION.
*> Configuración del entorno y asociación de ficheros lógicos a archivos físicos
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT ARCHIVO-MOVIMIENTOS
        ASSIGN TO "movimientos_demo.txt"
        ORGANIZATION IS LINE SEQUENTIAL.

DATA DIVISION.
*> Descripción del formato de registro del fichero
FILE SECTION.
FD ARCHIVO-MOVIMIENTOS.
01 REG-MOVIMIENTO        PIC X(60).

*> Variables de trabajo en memoria
WORKING-STORAGE SECTION.
01 WS-FIN-ARCHIVO        PIC X(1)      VALUE "N".
01 WS-LINEA-LEIDA        PIC X(60)     VALUE SPACES.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> 1. Escribir líneas nuevas en el fichero (OPEN OUTPUT crea/sobrescribe)
    OPEN OUTPUT ARCHIVO-MOVIMIENTOS
        MOVE "INGRESO | Nomina mensual | +1800.00 EUR" TO REG-MOVIMIENTO
        WRITE REG-MOVIMIENTO

        MOVE "RETIRO  | Compra supermercado | -85.40 EUR" TO REG-MOVIMIENTO
        WRITE REG-MOVIMIENTO
    CLOSE ARCHIVO-MOVIMIENTOS

    DISPLAY "Fichero escrito correctamente."

    *> 2. Leer el fichero línea a línea hasta llegar al final (AT END)
    MOVE "N" TO WS-FIN-ARCHIVO
    OPEN INPUT ARCHIVO-MOVIMIENTOS
        PERFORM UNTIL WS-FIN-ARCHIVO = "S"
            READ ARCHIVO-MOVIMIENTOS INTO WS-LINEA-LEIDA
                AT END
                    MOVE "S" TO WS-FIN-ARCHIVO
                NOT AT END
                    DISPLAY "Leido: " FUNCTION TRIM(WS-LINEA-LEIDA)
            END-READ
        END-PERFORM
    CLOSE ARCHIVO-MOVIMIENTOS

    *> Finaliza la ejecución (se mantiene una línea en blanco al final)
    STOP RUN.

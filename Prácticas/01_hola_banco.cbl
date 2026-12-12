*> =====================================================================
*> Práctica: 01_hola_banco.cbl
*> Objetivo: Estructura inicial de un programa en COBOL (formato libre)
*> =====================================================================

IDENTIFICATION DIVISION.
PROGRAM-ID. HOLA-BANCO.

ENVIRONMENT DIVISION.
*> Aquí irían las conexiones a ficheros externos cuando los necesitemos.

DATA DIVISION.
WORKING-STORAGE SECTION.
*> Variables de trabajo para mostrar información inicial en consola.
01 WS-ENTIDAD       PIC X(25) VALUE "Banca Digital Demo".
01 WS-ESTADO        PIC X(15) VALUE "INICIADO".
01 WS-SUCURSAL      PIC X(20) VALUE "Madrid Centro".

PROCEDURE DIVISION.
*> Bloque principal de ejecución.
    DISPLAY "=========================================".
    DISPLAY "Bienvenido al modulo inicial de COBOL."
    DISPLAY "Entidad: " WS-ENTIDAD
    DISPLAY "Sucursal inicial: " WS-SUCURSAL
    DISPLAY "Estado del proceso: " WS-ESTADO

    MOVE "Alcorcon Sur" TO WS-SUCURSAL.
    MOVE "VALIDADO" TO WS-ESTADO.

    DISPLAY "--- Tras actualizar datos ---"
    DISPLAY "Nueva sucursal: " WS-SUCURSAL
    DISPLAY "Nuevo estado: " WS-ESTADO
    DISPLAY "=========================================".
    STOP RUN.

*> =====================================================================
*> Archivo: 02_simulador_cuenta.cbl
*> Objetivo: Practicar variables PIC, ACCEPT, COMPUTE y MOVE en banca
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa dentro de COBOL
PROGRAM-ID. SIMULADOR-CUENTA.

DATA DIVISION.
*> Zona donde se declaran las variables en memoria (no se ejecutan acciones)
WORKING-STORAGE SECTION.

*> Datos identificativos de la cuenta (texto / alfanumérico)
01 WS-TITULAR         PIC X(25)     VALUE "Carlos Mendez".
01 WS-N-CUENTA        PIC X(10)     VALUE "ES91-0049".

*> Importes internos con 6 enteros y 2 decimales implícitos (V)
01 WS-SALDO-ACTUAL    PIC 9(6)V99   VALUE 1250.50.
01 WS-INGRESO-TXT     PIC X(12)     VALUE SPACES.    *> Entrada por teclado en texto
01 WS-INGRESO-NUM     PIC 9(6)V99   VALUE 0.         *> Importe convertido a numero
01 WS-SALDO-NUEVO     PIC 9(6)V99   VALUE 0.         *> Resultado tras sumar el ingreso

*> Variable de edición para mostrar el saldo con formato limpio (sin ceros a la izquierda)
01 WS-SALDO-FORMATO   PIC ZZZ,ZZ9.99.

PROCEDURE DIVISION.
*> Bloque principal de ejecución del programa
MAIN-PROGRAMA.

    *> 1. Cabecera y datos iniciales de la cuenta
    DISPLAY "=========================================".
    DISPLAY "Titular: " FUNCTION TRIM(WS-TITULAR).
    DISPLAY "Cuenta:  " FUNCTION TRIM(WS-N-CUENTA).

    *> Copiamos el saldo actual a la variable editada antes de mostrarlo
    MOVE WS-SALDO-ACTUAL TO WS-SALDO-FORMATO.
    DISPLAY "Saldo actual: " FUNCTION TRIM(WS-SALDO-FORMATO) " EUR".

    *> 2. Pedir el importe al usuario por consola
    DISPLAY "Introduce el importe a ingresar (ej. 250.25): ".
    ACCEPT WS-INGRESO-TXT.

    *> 3. Convertir el texto a numero (NUMVAL) y calcular el nuevo saldo (COMPUTE)
    COMPUTE WS-INGRESO-NUM = FUNCTION NUMVAL(FUNCTION TRIM(WS-INGRESO-TXT)).
    COMPUTE WS-SALDO-NUEVO = WS-SALDO-ACTUAL + WS-INGRESO-NUM.

    *> 4. Formatear y mostrar el saldo actualizado
    MOVE WS-SALDO-NUEVO TO WS-SALDO-FORMATO.
    DISPLAY "Nuevo saldo:  " FUNCTION TRIM(WS-SALDO-FORMATO) " EUR".
    DISPLAY "=========================================".

    *> Finaliza la ejecucion (mantener siempre una linea en blanco al final)
    STOP RUN.
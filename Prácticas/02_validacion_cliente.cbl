*> =====================================================================
*> Archivo: 02_validacion_cliente.cbl
*> Objetivo: Practicar FUNCTION TRIM, UPPER-CASE, LOWER-CASE y NUMVAL
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa en COBOL
PROGRAM-ID. VALIDACION-CLIENTE.

DATA DIVISION.
*> Zona de variables en memoria para la entrada, transformación y cálculo
WORKING-STORAGE SECTION.

*> Datos introducidos por consola (en formato texto)
01 WS-NOMBRE-ENTRADA  PIC X(30)     VALUE SPACES. *> Nombre tal como lo escribe el usuario
01 WS-OPERACION-TXT   PIC X(15)     VALUE SPACES. *> Código de operación (ej. ingreso, retiro)
01 WS-IMPORTE-TXT     PIC X(15)     VALUE SPACES. *> Importe introducido como texto

*> Datos ya tratados mediante funciones intrínsecas
01 WS-NOMBRE-LIMPIO   PIC X(30)     VALUE SPACES. *> Nombre sin espacios en los extremos
01 WS-NOMBRE-MAYUS    PIC X(30)     VALUE SPACES. *> Nombre en mayúsculas para ficha/cabecera
01 WS-OPERACION-MINUS PIC X(15)     VALUE SPACES. *> Operación en minúsculas para normalizar

*> Variables numéricas y de edición para el cálculo
01 WS-IMPORTE-NUM     PIC 9(6)V99   VALUE 0.        *> Importe numérico operable
01 WS-COMISION-NUM    PIC 9(6)V99   VALUE 0.        *> Comisión calculada (por ejemplo, 2%)
01 WS-IMPORTE-EDIT    PIC ZZZ,ZZ9.99.               *> Importe formateado sin ceros a la izquierda
01 WS-COMISION-EDIT   PIC ZZZ,ZZ9.99.               *> Comisión formateada sin ceros a la izquierda

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> 1. Pedir datos básicos por consola
    DISPLAY "=========================================".
    DISPLAY "Introduce el nombre del cliente: ".
    ACCEPT WS-NOMBRE-ENTRADA.

    DISPLAY "Introduce la operacion (ej. INGRESO o RETIRO): ".
    ACCEPT WS-OPERACION-TXT.

    DISPLAY "Introduce el importe (ej. 1200.50): ".
    ACCEPT WS-IMPORTE-TXT.

    *> 2. Limpiar y normalizar textos con TRIM, UPPER-CASE y LOWER-CASE
    MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-NOMBRE-ENTRADA)) TO WS-NOMBRE-MAYUS.
    MOVE FUNCTION TRIM(WS-NOMBRE-ENTRADA) TO WS-NOMBRE-LIMPIO.
    MOVE FUNCTION LOWER-CASE(FUNCTION TRIM(WS-OPERACION-TXT)) TO WS-OPERACION-MINUS.

    *> 3. Convertir importe a número con NUMVAL y calcular comision del 2%
    COMPUTE WS-IMPORTE-NUM = FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT)).
    COMPUTE WS-COMISION-NUM = WS-IMPORTE-NUM * 0.02.

    *> 4. Formatear importes y mostrar resumen
    MOVE WS-IMPORTE-NUM TO WS-IMPORTE-EDIT.
    MOVE WS-COMISION-NUM TO WS-COMISION-EDIT.

    DISPLAY "-----------------------------------------".
    DISPLAY "Cliente:   " FUNCTION TRIM(WS-NOMBRE-MAYUS).
    DISPLAY "Operacion: " FUNCTION TRIM(WS-OPERACION-MINUS).
    DISPLAY "Importe:   " FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR".
    DISPLAY "Comision:  " FUNCTION TRIM(WS-COMISION-EDIT) " EUR".
    DISPLAY "=========================================".

    *> Siempre dejar una línea vacía al final
    STOP RUN.
*> =====================================================================
*> Archivo: 02_Funciones.cbl
*> Objetivo: Funciones intrínsecas habituales en COBOL (formato libre)
*> =====================================================================

IDENTIFICATION DIVISION.
*> Identifica el nombre interno del programa dentro de COBOL
PROGRAM-ID. FUNCIONES-COBOL.

DATA DIVISION.
*> Zona donde se declaran las variables en memoria (no ejecuta acciones)
WORKING-STORAGE SECTION.

*> Variables de texto para practicar limpieza y cambio de mayúsculas/minúsculas
01 WS-TEXTO-SUCIO    PIC X(30)     VALUE "   Hola Banca COBOL   ". *> Texto con espacios en los extremos
01 WS-TEXTO-LIMPIO   PIC X(30)     VALUE SPACES.                   *> Almacena el texto sin espacios extremos
01 WS-MAYUSCULAS     PIC X(30)     VALUE SPACES.                   *> Almacena el texto en mayúsculas
01 WS-MINUSCULAS     PIC X(30)     VALUE SPACES.                   *> Almacena el texto en minúsculas

*> Variables para practicar conversión de texto a número y cálculos
01 WS-IMPORTE-TXT    PIC X(15)     VALUE "  1450.75 ".               *> Importe en formato texto con espacios
01 WS-IMPORTE-NUM    PIC 9(6)V99   VALUE 0.                          *> Importe convertido a número decimal (V = coma implícita)
01 WS-COMISION-NUM   PIC 9(6)V99   VALUE 0.                          *> Resultado numérico del cálculo de comisión
01 WS-IMPORTE-EDIT   PIC ZZZ,ZZ9.99.                                 *> Variable de edición para mostrar sin ceros a la izquierda

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> 1. FUNCTION TRIM: elimina espacios al principio y al final de una cadena
    MOVE FUNCTION TRIM(WS-TEXTO-SUCIO) TO WS-TEXTO-LIMPIO.
    DISPLAY "Texto original: [" WS-TEXTO-SUCIO "]".
    DISPLAY "Texto con TRIM: [" FUNCTION TRIM(WS-TEXTO-SUCIO) "]".

    *> 2. FUNCTION UPPER-CASE y LOWER-CASE: transforman el texto a mayúsculas o minúsculas
    MOVE FUNCTION UPPER-CASE(WS-TEXTO-LIMPIO) TO WS-MAYUSCULAS.
    MOVE FUNCTION LOWER-CASE(WS-TEXTO-LIMPIO) TO WS-MINUSCULAS.
    DISPLAY "Mayusculas:     " FUNCTION TRIM(WS-MAYUSCULAS).
    DISPLAY "Minusculas:     " FUNCTION TRIM(WS-MINUSCULAS).

    *> 3. FUNCTION NUMVAL: convierte un texto con aspecto numérico en un valor operable
    COMPUTE WS-IMPORTE-NUM = FUNCTION NUMVAL(FUNCTION TRIM(WS-IMPORTE-TXT)).
    COMPUTE WS-COMISION-NUM = WS-IMPORTE-NUM * 0.10.

    *> Copiamos el resultado a la variable de edición antes de imprimirlo por consola
    MOVE WS-COMISION-NUM TO WS-IMPORTE-EDIT.
    DISPLAY "Comision (10%): " FUNCTION TRIM(WS-IMPORTE-EDIT) " EUR".

    *> Finaliza la ejecución (se mantiene una línea en blanco al final)
    STOP RUN.
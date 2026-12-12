*> =====================================================================
*> Archivo: 01_Variables_Consola.cbl
*> Objetivo: Practicar tipos PIC, DISPLAY, MOVE y ACCEPT en formato libre
*> =====================================================================

IDENTIFICATION DIVISION.
PROGRAM-ID. VARIABLES-CONSOLA.

DATA DIVISION.
WORKING-STORAGE SECTION.

*> 1. VARIABLES BASICAS (Clausula PIC = longitud y tipo de dato)
*>    PIC X(30)   -> Texto (alfanumerico) de 30 caracteres
*>    PIC 9(4)    -> Numero entero de 4 digitos
*>    PIC 9(3)V99 -> Numero con 3 enteros y 2 decimales (V = coma implicita)
*>    PIC X       -> 1 caracter (ideal para indicadores tipo S/N)
01 WS-TEXTO          PIC X(30)     VALUE "Soy un dato tipo texto".
01 WS-NUMERO         PIC 9(4)      VALUE 5.
01 WS-DECIMAL        PIC 9(3)V99   VALUE 1.50.
01 WS-ACTIVO         PIC X         VALUE "S".

*> 2. VARIABLE DE EDICION (Formato limpio para mostrar decimales)
*>    Z oculta ceros a la izquierda; .99 imprime punto y dos decimales
01 WS-DECIMAL-EDIT   PIC Z(2)9.99.

*> 3. VARIABLES PARA ENTRADA DE DATOS POR CONSOLA (ACCEPT)
01 WS-NOMBRE-USR     PIC X(30)     VALUE SPACES.
01 WS-CORREO-USR     PIC X(50)     VALUE SPACES.
01 WS-EDAD-TXT       PIC X(3)      VALUE SPACES.
01 WS-EDAD-NUM       PIC 9(3)      VALUE 0.

PROCEDURE DIVISION.
MAIN-PROGRAMA.

    *> A) MOSTRAR VALORES POR CONSOLA (equivalente a System.out.println)
    DISPLAY "--- 1. VALORES INICIALES ---".
    DISPLAY WS-TEXTO.
    DISPLAY WS-NUMERO.
    DISPLAY WS-ACTIVO.

    *> B) COPIAR Y FORMATEAR DATOS (MOVE copia el valor de origen a destino)
    MOVE WS-DECIMAL TO WS-DECIMAL-EDIT.
    DISPLAY "Decimal formateado: " FUNCTION TRIM(WS-DECIMAL-EDIT).

    *> C) PEDIR DATOS POR CONSOLA (DISPLAY + ACCEPT = Scanner en Java)
    DISPLAY "--- 2. ENTRADA DE DATOS ---".
    DISPLAY "Cual es tu nombre? ".
    ACCEPT WS-NOMBRE-USR.

    DISPLAY "Cual es tu correo? ".
    ACCEPT WS-CORREO-USR.

    DISPLAY "Cual es tu edad? ".
    ACCEPT WS-EDAD-TXT.

    *> Convierte el texto leido a numero (FUNCTION NUMVAL)
    COMPUTE WS-EDAD-NUM = FUNCTION NUMVAL(FUNCTION TRIM(WS-EDAD-TXT)).

    *> D) MOSTRAR RESULTADOS INTRODUCIDOS
    DISPLAY "--- 3. DATOS REGISTRADOS ---".
    DISPLAY "Nombre ingresado: " FUNCTION TRIM(WS-NOMBRE-USR).
    DISPLAY "Correo ingresado: " FUNCTION TRIM(WS-CORREO-USR).
    DISPLAY "Edad ingresada: " WS-EDAD-NUM.

    *> Finaliza el programa (dejar siempre una linea en blanco debajo)
    STOP RUN.
    
*> =====================================================================
*> Archivo: 00_Introduccion.cbl
*> Objetivo: Esquema base y conceptos esenciales de COBOL (formato libre)
*> =====================================================================
*>
*> RESUMEN DE ESTRUCTURA EN 4 DIVISIONES:
*> 1. IDENTIFICATION DIVISION -> Identifica el programa (PROGRAM-ID).
*> 2. ENVIRONMENT DIVISION    -> Asocia ficheros externos (SELECT / ASSIGN).
*>                               Aqui NO se leen datos todavia.
*> 3. DATA DIVISION           -> Define moldes de ficheros (FD) y variables
*>                               en memoria (WORKING-STORAGE). Tampoco ejecuta.
*> 4. PROCEDURE DIVISION      -> Contiene la logica real: abrir ficheros,
*>                               leer/pedir datos, validar, calcular y mostrar.
*>
*> COMENTARIOS EN COBOL:
*> - Empiezan con "*>" (sirven tanto en linea propia como al final de linea).
*> =====================================================================

IDENTIFICATION DIVISION.
PROGRAM-ID. INTRODUCCION-COBOL.

ENVIRONMENT DIVISION.
*> Configuracion del entorno y conexion con ficheros externos.
*> Ejemplo habitual para ficheros de texto linea a linea:
*>   SELECT ARCHIVO ASSIGN TO "ruta.txt"
*>       ORGANIZATION IS LINE SEQUENTIAL
*>       FILE STATUS IS WS-FS-ARCHIVO.
*> (FILE STATUS = codigo de 2 caracteres; "00" indica operacion correcta).

DATA DIVISION.
WORKING-STORAGE SECTION.
*> Aqui se declararan las variables de trabajo en los siguientes temas.

PROCEDURE DIVISION.
    DISPLAY "Estructura basica de COBOL lista.".
    STOP RUN.
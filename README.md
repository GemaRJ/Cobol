# Aprendizaje de COBOL

Repositorio personal de estudio y práctica de **COBOL** (compilado con **GnuCOBOL** en formato libre `-free`), enfocado en lógica de cuenta y operaciones bancarias a través de lecciones teóricas y ejercicios prácticos progresivos.

## Estructura del proyecto

* **`Temario_Cobol/`**: lecciones teóricas numeradas de `00` a `07` (`00_Introduccion.cbl` hasta `07_Modularizacion.cbl`), cubriendo divisiones, variables (`PIC` y edición), funciones intrínsecas, condicionales (`IF` / `EVALUATE`), bucles (`PERFORM`), tablas (`OCCURS`), ficheros secuenciales (`LINE SEQUENTIAL`) y modularización con párrafos y notas sobre `CALL`.
* **`Prácticas/`**: ejercicios prácticos (`01_hola_banco.cbl` hasta `07_cajero_modular.cbl`) para aplicar cada bloque en escenarios de cajero, validación, extractos y modularización.
* **`.gitignore`**: mantiene el repositorio limpio evitando versionar binarios (`*.exe`) y archivos auxiliares no deseados.

## Compilación y ejecución

Desde la carpeta del archivo (`Temario_Cobol` o `Prácticas`) en PowerShell:

```powershell
cobc -x -free nombre_archivo.cbl -o nombre_archivo.exe
.\nombre_archivo.exe

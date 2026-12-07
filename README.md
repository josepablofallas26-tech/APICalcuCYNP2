# APICalcu

API REST para conversiones binarias, decimales, octales y hexadecimales.

- Swagger: `http://localhost:5059/swagger`
- Salud: `http://localhost:5059/api/salud`
- Script SQL: `BaseDatos/BD_CalculadoraConversiones.sql`

El API inicializa y valida la base antes de abrir el puerto. El script no usa `DROP DATABASE` ni elimina registros: las eliminaciones de historial son lógicas y conservan usuario y fecha de eliminación.

Además de las diez rutas de conversión y del CRUD de historial, `POST /api/conversiones/errores` ejecuta `sp_RegistrarError` para cubrir el procedimiento requerido por el examen.

El repositorio remoto de entrega debe crearse con el nombre **APICalcuCYNP2** y agregar a `Thatyana1997` como colaboradora.

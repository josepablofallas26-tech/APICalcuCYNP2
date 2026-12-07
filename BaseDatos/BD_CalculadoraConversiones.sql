/*
    Base de datos: CalculadoraConversiones
    Propósito: conversiones de bases numéricas e historial auditable.
    Fuente oficial de la estructura. No elimina bases ni registros existentes.
    Si detecta un esquema previo incompatible, se detiene sin modificar datos.
*/
USE master;
GO

IF DB_ID(N'CalculadoraConversiones') IS NULL
BEGIN
    CREATE DATABASE CalculadoraConversiones;
END;
GO

USE CalculadoraConversiones;
GO

IF OBJECT_ID(N'dbo.HistorialConversiones', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.HistorialConversiones
    (
        id_historial_conversion INT IDENTITY(1,1) NOT NULL,
        tipo_conversion VARCHAR(100) NOT NULL,
        valor_entrada VARCHAR(64) NOT NULL,
        valor_salida VARCHAR(64) NOT NULL,
        fecha_creacion DATETIME2 NOT NULL CONSTRAINT DF_HistorialConversiones_fecha_creacion DEFAULT SYSDATETIME(),
        usuario_creacion VARCHAR(100) NOT NULL,
        fecha_modificacion DATETIME2 NULL,
        usuario_modificacion VARCHAR(100) NULL,
        fecha_eliminacion DATETIME2 NULL,
        usuario_eliminacion VARCHAR(100) NULL,
        CONSTRAINT PK_HistorialConversiones PRIMARY KEY CLUSTERED (id_historial_conversion),
        CONSTRAINT CK_HistorialConversiones_tipo_conversion CHECK (LEN(LTRIM(RTRIM(tipo_conversion))) > 0),
        CONSTRAINT CK_HistorialConversiones_valor_entrada CHECK (LEN(LTRIM(RTRIM(valor_entrada))) > 0),
        CONSTRAINT CK_HistorialConversiones_valor_salida CHECK (LEN(LTRIM(RTRIM(valor_salida))) > 0),
        CONSTRAINT CK_HistorialConversiones_usuario_creacion CHECK (LEN(LTRIM(RTRIM(usuario_creacion))) > 0),
        CONSTRAINT CK_HistorialConversiones_usuario_eliminacion CHECK (usuario_eliminacion IS NULL OR LEN(LTRIM(RTRIM(usuario_eliminacion))) > 0)
    );
END;
GO

/* Migración no destructiva de la tabla de la versión anterior. */
IF OBJECT_ID(N'dbo.HistorialConversiones', N'U') IS NOT NULL
BEGIN
    DECLARE @ColumnasEsperadas TABLE
    (
        nombre_columna SYSNAME NOT NULL,
        tipo_dato SYSNAME NOT NULL,
        longitud_maxima SMALLINT NOT NULL,
        permite_nulos BIT NOT NULL
    );

    INSERT INTO @ColumnasEsperadas (nombre_columna, tipo_dato, longitud_maxima, permite_nulos)
    VALUES
        (N'id_historial_conversion', N'int', 4, 0),
        (N'tipo_conversion', N'varchar', 100, 0),
        (N'valor_entrada', N'varchar', 64, 0),
        (N'valor_salida', N'varchar', 64, 0),
        (N'fecha_creacion', N'datetime2', 8, 0),
        (N'usuario_creacion', N'varchar', 100, 0),
        (N'fecha_modificacion', N'datetime2', 8, 1),
        (N'usuario_modificacion', N'varchar', 100, 1);

    IF EXISTS
    (
        SELECT 1
        FROM @ColumnasEsperadas AS esperada
        LEFT JOIN sys.columns AS columna
            ON columna.object_id = OBJECT_ID(N'dbo.HistorialConversiones')
           AND columna.name = esperada.nombre_columna
        LEFT JOIN sys.types AS tipo ON tipo.user_type_id = columna.user_type_id
        WHERE columna.column_id IS NULL
           OR tipo.name <> esperada.tipo_dato
           OR columna.max_length <> esperada.longitud_maxima
           OR columna.is_nullable <> esperada.permite_nulos
    )
    BEGIN
        THROW 50010, 'La tabla HistorialConversiones existente es incompatible. Realice un respaldo y solicite una migración autorizada.', 1;
    END;

    IF COL_LENGTH(N'dbo.HistorialConversiones', N'fecha_eliminacion') IS NULL
        ALTER TABLE dbo.HistorialConversiones ADD fecha_eliminacion DATETIME2 NULL;
    IF COL_LENGTH(N'dbo.HistorialConversiones', N'usuario_eliminacion') IS NULL
        ALTER TABLE dbo.HistorialConversiones ADD usuario_eliminacion VARCHAR(100) NULL;

    IF EXISTS
    (
        SELECT 1 FROM dbo.HistorialConversiones
        WHERE NULLIF(LTRIM(RTRIM(tipo_conversion)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(valor_entrada)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(valor_salida)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(usuario_creacion)), '') IS NULL
           OR (usuario_eliminacion IS NOT NULL AND NULLIF(LTRIM(RTRIM(usuario_eliminacion)), '') IS NULL)
    )
    BEGIN
        THROW 50011, 'La tabla HistorialConversiones contiene datos inválidos. No se aplicaron restricciones para preservar la información existente.', 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_HistorialConversiones_tipo_conversion')
        ALTER TABLE dbo.HistorialConversiones ADD CONSTRAINT CK_HistorialConversiones_tipo_conversion CHECK (LEN(LTRIM(RTRIM(tipo_conversion))) > 0);
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_HistorialConversiones_valor_entrada')
        ALTER TABLE dbo.HistorialConversiones ADD CONSTRAINT CK_HistorialConversiones_valor_entrada CHECK (LEN(LTRIM(RTRIM(valor_entrada))) > 0);
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_HistorialConversiones_valor_salida')
        ALTER TABLE dbo.HistorialConversiones ADD CONSTRAINT CK_HistorialConversiones_valor_salida CHECK (LEN(LTRIM(RTRIM(valor_salida))) > 0);
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_HistorialConversiones_usuario_creacion')
        ALTER TABLE dbo.HistorialConversiones ADD CONSTRAINT CK_HistorialConversiones_usuario_creacion CHECK (LEN(LTRIM(RTRIM(usuario_creacion))) > 0);
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_HistorialConversiones_usuario_eliminacion')
        ALTER TABLE dbo.HistorialConversiones ADD CONSTRAINT CK_HistorialConversiones_usuario_eliminacion CHECK (usuario_eliminacion IS NULL OR LEN(LTRIM(RTRIM(usuario_eliminacion))) > 0);
END;
GO

IF OBJECT_ID(N'dbo.RegistroErrores', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.RegistroErrores
    (
        id_registro_error INT IDENTITY(1,1) NOT NULL,
        nombre_procedimiento VARCHAR(128) NOT NULL,
        numero_error INT NULL,
        severidad_error INT NULL,
        estado_error INT NULL,
        mensaje_error NVARCHAR(4000) NOT NULL,
        fecha_registro DATETIME2 NOT NULL CONSTRAINT DF_RegistroErrores_fecha_registro DEFAULT SYSDATETIME(),
        CONSTRAINT PK_RegistroErrores PRIMARY KEY CLUSTERED (id_registro_error),
        CONSTRAINT CK_RegistroErrores_nombre_procedimiento CHECK (LEN(LTRIM(RTRIM(nombre_procedimiento))) > 0),
        CONSTRAINT CK_RegistroErrores_mensaje_error CHECK (LEN(LTRIM(RTRIM(mensaje_error))) > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.RegistroErrores', N'U') IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.RegistroErrores') AND name = N'nombre_procedimiento')
        THROW 50012, 'La tabla RegistroErrores existente es incompatible. Realice un respaldo y solicite una migración autorizada.', 1;
    IF EXISTS (SELECT 1 FROM dbo.RegistroErrores WHERE NULLIF(LTRIM(RTRIM(nombre_procedimiento)), '') IS NULL OR NULLIF(LTRIM(RTRIM(mensaje_error)), '') IS NULL)
        THROW 50013, 'La tabla RegistroErrores contiene datos inválidos. No se aplicaron restricciones para preservar la información existente.', 1;
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_RegistroErrores_nombre_procedimiento')
        ALTER TABLE dbo.RegistroErrores ADD CONSTRAINT CK_RegistroErrores_nombre_procedimiento CHECK (LEN(LTRIM(RTRIM(nombre_procedimiento))) > 0);
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_RegistroErrores_mensaje_error')
        ALTER TABLE dbo.RegistroErrores ADD CONSTRAINT CK_RegistroErrores_mensaje_error CHECK (LEN(LTRIM(RTRIM(mensaje_error))) > 0);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.HistorialConversiones') AND name IN (N'idx_historial_conversiones_tipo_fecha', N'IX_HistorialConversiones_tipo_conversion'))
BEGIN
    CREATE INDEX idx_historial_conversiones_tipo_fecha ON dbo.HistorialConversiones(tipo_conversion, fecha_creacion DESC);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_RegistrarError
    @NombreProcedimiento VARCHAR(128),
    @NumeroError INT = NULL,
    @SeveridadError INT = NULL,
    @EstadoError INT = NULL,
    @MensajeError NVARCHAR(4000)
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(LTRIM(RTRIM(@NombreProcedimiento)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@MensajeError)), '') IS NULL
        THROW 50014, 'El procedimiento y el mensaje del error son obligatorios.', 1;

    INSERT INTO dbo.RegistroErrores (nombre_procedimiento, numero_error, severidad_error, estado_error, mensaje_error)
    VALUES (@NombreProcedimiento, @NumeroError, @SeveridadError, @EstadoError, @MensajeError);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_DecimalABinario (@ValorEntrada VARCHAR(64))
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @numero_decimal BIGINT = TRY_CONVERT(BIGINT, @ValorEntrada);
    DECLARE @resultado VARCHAR(64) = '';
    DECLARE @resto INT;
    IF @numero_decimal IS NULL OR @numero_decimal < 0 OR @ValorEntrada LIKE '%[^0-9]%' RETURN NULL;
    IF @numero_decimal = 0 RETURN '0';
    WHILE @numero_decimal > 0
    BEGIN
        SET @resto = @numero_decimal % 2;
        SET @resultado = CONVERT(VARCHAR(1), @resto) + @resultado;
        SET @numero_decimal = @numero_decimal / 2;
    END;
    RETURN @resultado;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_BinarioADecimal (@ValorEntrada VARCHAR(64))
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @resultado BIGINT = 0;
    DECLARE @indice INT = 1;
    DECLARE @longitud INT = LEN(@ValorEntrada);
    DECLARE @digito INT;
    IF NULLIF(@ValorEntrada, '') IS NULL OR @ValorEntrada LIKE '%[^01]%' RETURN NULL;
    WHILE @indice <= @longitud
    BEGIN
        SET @digito = CONVERT(INT, SUBSTRING(@ValorEntrada, @indice, 1));
        IF @resultado > (9223372036854775807 - @digito) / 2 RETURN NULL;
        SET @resultado = (@resultado * 2) + @digito;
        SET @indice = @indice + 1;
    END;
    RETURN CONVERT(VARCHAR(64), @resultado);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_DecimalAOctal (@ValorEntrada VARCHAR(64))
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @numero_decimal BIGINT = TRY_CONVERT(BIGINT, @ValorEntrada);
    DECLARE @resultado VARCHAR(64) = '';
    DECLARE @resto INT;
    IF @numero_decimal IS NULL OR @numero_decimal < 0 OR @ValorEntrada LIKE '%[^0-9]%' RETURN NULL;
    IF @numero_decimal = 0 RETURN '0';
    WHILE @numero_decimal > 0
    BEGIN
        SET @resto = @numero_decimal % 8;
        SET @resultado = CONVERT(VARCHAR(1), @resto) + @resultado;
        SET @numero_decimal = @numero_decimal / 8;
    END;
    RETURN @resultado;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_OctalADecimal (@ValorEntrada VARCHAR(64))
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @resultado BIGINT = 0;
    DECLARE @indice INT = 1;
    DECLARE @longitud INT = LEN(@ValorEntrada);
    DECLARE @digito INT;
    IF NULLIF(@ValorEntrada, '') IS NULL OR @ValorEntrada LIKE '%[^0-7]%' RETURN NULL;
    WHILE @indice <= @longitud
    BEGIN
        SET @digito = CONVERT(INT, SUBSTRING(@ValorEntrada, @indice, 1));
        IF @resultado > (9223372036854775807 - @digito) / 8 RETURN NULL;
        SET @resultado = (@resultado * 8) + @digito;
        SET @indice = @indice + 1;
    END;
    RETURN CONVERT(VARCHAR(64), @resultado);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_DecimalAHexadecimal (@ValorEntrada VARCHAR(64))
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @numero_decimal BIGINT = TRY_CONVERT(BIGINT, @ValorEntrada);
    DECLARE @resultado VARCHAR(64) = '';
    DECLARE @resto INT;
    DECLARE @simbolos VARCHAR(16) = '0123456789ABCDEF';
    IF @numero_decimal IS NULL OR @numero_decimal < 0 OR @ValorEntrada LIKE '%[^0-9]%' RETURN NULL;
    IF @numero_decimal = 0 RETURN '0';
    WHILE @numero_decimal > 0
    BEGIN
        SET @resto = @numero_decimal % 16;
        SET @resultado = SUBSTRING(@simbolos, @resto + 1, 1) + @resultado;
        SET @numero_decimal = @numero_decimal / 16;
    END;
    RETURN @resultado;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_HexadecimalADecimal (@ValorEntrada VARCHAR(64))
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @resultado BIGINT = 0;
    DECLARE @indice INT = 1;
    DECLARE @longitud INT = LEN(@ValorEntrada);
    DECLARE @digito INT;
    DECLARE @caracter CHAR(1);
    IF NULLIF(@ValorEntrada, '') IS NULL OR @ValorEntrada LIKE '%[^0-9A-Fa-f]%' RETURN NULL;
    WHILE @indice <= @longitud
    BEGIN
        SET @caracter = UPPER(SUBSTRING(@ValorEntrada, @indice, 1));
        SET @digito = CHARINDEX(@caracter, '0123456789ABCDEF') - 1;
        IF @resultado > (9223372036854775807 - @digito) / 16 RETURN NULL;
        SET @resultado = (@resultado * 16) + @digito;
        SET @indice = @indice + 1;
    END;
    RETURN CONVERT(VARCHAR(64), @resultado);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_BinarioAHexadecimal (@ValorEntrada VARCHAR(64)) RETURNS VARCHAR(64)
AS
BEGIN
    RETURN dbo.fn_DecimalAHexadecimal(dbo.fn_BinarioADecimal(@ValorEntrada));
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_HexadecimalABinario (@ValorEntrada VARCHAR(64)) RETURNS VARCHAR(64)
AS
BEGIN
    RETURN dbo.fn_DecimalABinario(dbo.fn_HexadecimalADecimal(@ValorEntrada));
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_BinarioAOctal (@ValorEntrada VARCHAR(64)) RETURNS VARCHAR(64)
AS
BEGIN
    RETURN dbo.fn_DecimalAOctal(dbo.fn_BinarioADecimal(@ValorEntrada));
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_OctalABinario (@ValorEntrada VARCHAR(64)) RETURNS VARCHAR(64)
AS
BEGIN
    RETURN dbo.fn_DecimalABinario(dbo.fn_OctalADecimal(@ValorEntrada));
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_InsertarHistorialConversion
    @TipoConversion VARCHAR(100), @ValorEntrada VARCHAR(64), @ValorSalida VARCHAR(64), @UsuarioCreacion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @IdHistorialConversion INT;
    BEGIN TRY
        IF NULLIF(LTRIM(RTRIM(@TipoConversion)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@ValorEntrada)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@ValorSalida)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@UsuarioCreacion)), '') IS NULL
            THROW 50020, 'Los datos obligatorios del historial no pueden estar vacíos.', 1;
        BEGIN TRANSACTION;
        INSERT INTO dbo.HistorialConversiones (tipo_conversion, valor_entrada, valor_salida, usuario_creacion)
        VALUES (@TipoConversion, @ValorEntrada, @ValorSalida, @UsuarioCreacion);
        SET @IdHistorialConversion = CONVERT(INT, SCOPE_IDENTITY());
        COMMIT TRANSACTION;
        SELECT id_historial_conversion, tipo_conversion, valor_entrada, valor_salida, fecha_creacion, usuario_creacion, fecha_modificacion, usuario_modificacion, fecha_eliminacion, usuario_eliminacion
        FROM dbo.HistorialConversiones WHERE id_historial_conversion = @IdHistorialConversion;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_RegistrarError @NombreProcedimiento = 'sp_InsertarHistorialConversion', @NumeroError = ERROR_NUMBER(), @SeveridadError = ERROR_SEVERITY(), @EstadoError = ERROR_STATE(), @MensajeError = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ObtenerHistorialConversiones
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT id_historial_conversion, tipo_conversion, valor_entrada, valor_salida, fecha_creacion, usuario_creacion, fecha_modificacion, usuario_modificacion, fecha_eliminacion, usuario_eliminacion
        FROM dbo.HistorialConversiones WHERE fecha_eliminacion IS NULL ORDER BY fecha_creacion DESC, id_historial_conversion DESC;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_RegistrarError @NombreProcedimiento = 'sp_ObtenerHistorialConversiones', @NumeroError = ERROR_NUMBER(), @SeveridadError = ERROR_SEVERITY(), @EstadoError = ERROR_STATE(), @MensajeError = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ObtenerHistorialConversionPorId @IdHistorialConversion INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT id_historial_conversion, tipo_conversion, valor_entrada, valor_salida, fecha_creacion, usuario_creacion, fecha_modificacion, usuario_modificacion, fecha_eliminacion, usuario_eliminacion
        FROM dbo.HistorialConversiones WHERE id_historial_conversion = @IdHistorialConversion AND fecha_eliminacion IS NULL;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_RegistrarError @NombreProcedimiento = 'sp_ObtenerHistorialConversionPorId', @NumeroError = ERROR_NUMBER(), @SeveridadError = ERROR_SEVERITY(), @EstadoError = ERROR_STATE(), @MensajeError = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ActualizarHistorialConversion
    @IdHistorialConversion INT, @TipoConversion VARCHAR(100), @ValorEntrada VARCHAR(64), @ValorSalida VARCHAR(64), @UsuarioModificacion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @IdHistorialConversion <= 0 OR NULLIF(LTRIM(RTRIM(@TipoConversion)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@ValorEntrada)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@ValorSalida)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@UsuarioModificacion)), '') IS NULL
            THROW 50021, 'Los datos de actualización del historial no son válidos.', 1;
        BEGIN TRANSACTION;
        UPDATE dbo.HistorialConversiones
        SET tipo_conversion = @TipoConversion, valor_entrada = @ValorEntrada, valor_salida = @ValorSalida, fecha_modificacion = SYSDATETIME(), usuario_modificacion = @UsuarioModificacion
        WHERE id_historial_conversion = @IdHistorialConversion AND fecha_eliminacion IS NULL;
        IF @@ROWCOUNT = 0 THROW 50022, 'No existe el historial de conversión indicado.', 1;
        COMMIT TRANSACTION;
        SELECT id_historial_conversion, tipo_conversion, valor_entrada, valor_salida, fecha_creacion, usuario_creacion, fecha_modificacion, usuario_modificacion, fecha_eliminacion, usuario_eliminacion
        FROM dbo.HistorialConversiones WHERE id_historial_conversion = @IdHistorialConversion;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_RegistrarError @NombreProcedimiento = 'sp_ActualizarHistorialConversion', @NumeroError = ERROR_NUMBER(), @SeveridadError = ERROR_SEVERITY(), @EstadoError = ERROR_STATE(), @MensajeError = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_EliminarHistorialConversion @IdHistorialConversion INT, @UsuarioEliminacion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @IdHistorialConversion <= 0 OR NULLIF(LTRIM(RTRIM(@UsuarioEliminacion)), '') IS NULL
            THROW 50023, 'El identificador y el usuario de eliminación son obligatorios.', 1;
        BEGIN TRANSACTION;
        UPDATE dbo.HistorialConversiones
        SET fecha_modificacion = SYSDATETIME(), usuario_modificacion = @UsuarioEliminacion, fecha_eliminacion = SYSDATETIME(), usuario_eliminacion = @UsuarioEliminacion
        WHERE id_historial_conversion = @IdHistorialConversion AND fecha_eliminacion IS NULL;
        IF @@ROWCOUNT = 0 THROW 50024, 'No existe el historial de conversión indicado.', 1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC dbo.sp_RegistrarError @NombreProcedimiento = 'sp_EliminarHistorialConversion', @NumeroError = ERROR_NUMBER(), @SeveridadError = ERROR_SEVERITY(), @EstadoError = ERROR_STATE(), @MensajeError = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BuscarHistorialConversionesPorTipo @TipoConversion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NULLIF(LTRIM(RTRIM(@TipoConversion)), '') IS NULL THROW 50025, 'El tipo de conversión es obligatorio.', 1;
        SELECT id_historial_conversion, tipo_conversion, valor_entrada, valor_salida, fecha_creacion, usuario_creacion, fecha_modificacion, usuario_modificacion, fecha_eliminacion, usuario_eliminacion
        FROM dbo.HistorialConversiones
        WHERE tipo_conversion LIKE '%' + @TipoConversion + '%' AND fecha_eliminacion IS NULL
        ORDER BY fecha_creacion DESC, id_historial_conversion DESC;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_RegistrarError @NombreProcedimiento = 'sp_BuscarHistorialConversionesPorTipo', @NumeroError = ERROR_NUMBER(), @SeveridadError = ERROR_SEVERITY(), @EstadoError = ERROR_STATE(), @MensajeError = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

/* Pruebas requeridas por el examen:
SELECT dbo.fn_BinarioADecimal('1100');       -- 12
SELECT dbo.fn_BinarioAHexadecimal('101010'); -- 2A
SELECT dbo.fn_BinarioAOctal('1111');         -- 17
SELECT dbo.fn_DecimalABinario('1500');       -- 10111011100
SELECT dbo.fn_DecimalAHexadecimal('3456');   -- D80
SELECT dbo.fn_DecimalAOctal('3520');         -- 6700
SELECT dbo.fn_HexadecimalABinario('1616');   -- 1011000010110
SELECT dbo.fn_HexadecimalADecimal('25');     -- 37
SELECT dbo.fn_OctalABinario('34');           -- 11100
SELECT dbo.fn_OctalADecimal('500');          -- 320
*/

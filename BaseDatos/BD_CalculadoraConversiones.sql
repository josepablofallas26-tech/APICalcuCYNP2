/*
    Base de datos: CalculadoraConversiones
    Propósito: conversiones de bases numéricas e historial auditable.
    Estándares aplicados: nomenclatura en español, procedimientos parametrizados,
    campos de auditoría, transacciones, TRY...CATCH y registro de errores.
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
        CONSTRAINT PK_HistorialConversiones PRIMARY KEY CLUSTERED (id_historial_conversion)
    );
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
        CONSTRAINT PK_RegistroErrores PRIMARY KEY CLUSTERED (id_registro_error)
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_HistorialConversiones_tipo_conversion'
      AND object_id = OBJECT_ID(N'dbo.HistorialConversiones')
)
BEGIN
    CREATE INDEX IX_HistorialConversiones_tipo_conversion
        ON dbo.HistorialConversiones(tipo_conversion, fecha_creacion DESC);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_RegistrarError
    @nombre_procedimiento VARCHAR(128),
    @numero_error INT,
    @severidad_error INT,
    @estado_error INT,
    @mensaje_error NVARCHAR(4000)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.RegistroErrores
    (
        nombre_procedimiento,
        numero_error,
        severidad_error,
        estado_error,
        mensaje_error
    )
    VALUES
    (
        @nombre_procedimiento,
        @numero_error,
        @severidad_error,
        @estado_error,
        @mensaje_error
    );
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_DecimalABinario
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @numero_decimal BIGINT = TRY_CONVERT(BIGINT, @valor_entrada);
    DECLARE @resultado VARCHAR(64) = '';
    DECLARE @resto INT;

    IF @numero_decimal IS NULL OR @numero_decimal < 0 OR @valor_entrada LIKE '%[^0-9]%'
    BEGIN
        RETURN NULL;
    END;

    IF @numero_decimal = 0
    BEGIN
        RETURN '0';
    END;

    WHILE @numero_decimal > 0
    BEGIN
        SET @resto = @numero_decimal % 2;
        SET @resultado = CONVERT(VARCHAR(1), @resto) + @resultado;
        SET @numero_decimal = @numero_decimal / 2;
    END;

    RETURN @resultado;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_BinarioADecimal
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @resultado BIGINT = 0;
    DECLARE @indice INT = 1;
    DECLARE @longitud INT = LEN(@valor_entrada);
    DECLARE @digito INT;

    IF NULLIF(@valor_entrada, '') IS NULL OR @valor_entrada LIKE '%[^01]%'
    BEGIN
        RETURN NULL;
    END;

    WHILE @indice <= @longitud
    BEGIN
        SET @digito = CONVERT(INT, SUBSTRING(@valor_entrada, @indice, 1));

        IF @resultado > (9223372036854775807 - @digito) / 2
        BEGIN
            RETURN NULL;
        END;

        SET @resultado = (@resultado * 2) + @digito;
        SET @indice = @indice + 1;
    END;

    RETURN CONVERT(VARCHAR(64), @resultado);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_DecimalAOctal
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @numero_decimal BIGINT = TRY_CONVERT(BIGINT, @valor_entrada);
    DECLARE @resultado VARCHAR(64) = '';
    DECLARE @resto INT;

    IF @numero_decimal IS NULL OR @numero_decimal < 0 OR @valor_entrada LIKE '%[^0-9]%'
    BEGIN
        RETURN NULL;
    END;

    IF @numero_decimal = 0
    BEGIN
        RETURN '0';
    END;

    WHILE @numero_decimal > 0
    BEGIN
        SET @resto = @numero_decimal % 8;
        SET @resultado = CONVERT(VARCHAR(1), @resto) + @resultado;
        SET @numero_decimal = @numero_decimal / 8;
    END;

    RETURN @resultado;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_OctalADecimal
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @resultado BIGINT = 0;
    DECLARE @indice INT = 1;
    DECLARE @longitud INT = LEN(@valor_entrada);
    DECLARE @digito INT;

    IF NULLIF(@valor_entrada, '') IS NULL OR @valor_entrada LIKE '%[^0-7]%'
    BEGIN
        RETURN NULL;
    END;

    WHILE @indice <= @longitud
    BEGIN
        SET @digito = CONVERT(INT, SUBSTRING(@valor_entrada, @indice, 1));

        IF @resultado > (9223372036854775807 - @digito) / 8
        BEGIN
            RETURN NULL;
        END;

        SET @resultado = (@resultado * 8) + @digito;
        SET @indice = @indice + 1;
    END;

    RETURN CONVERT(VARCHAR(64), @resultado);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_DecimalAHexadecimal
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @numero_decimal BIGINT = TRY_CONVERT(BIGINT, @valor_entrada);
    DECLARE @resultado VARCHAR(64) = '';
    DECLARE @resto INT;
    DECLARE @simbolos VARCHAR(16) = '0123456789ABCDEF';

    IF @numero_decimal IS NULL OR @numero_decimal < 0 OR @valor_entrada LIKE '%[^0-9]%'
    BEGIN
        RETURN NULL;
    END;

    IF @numero_decimal = 0
    BEGIN
        RETURN '0';
    END;

    WHILE @numero_decimal > 0
    BEGIN
        SET @resto = @numero_decimal % 16;
        SET @resultado = SUBSTRING(@simbolos, @resto + 1, 1) + @resultado;
        SET @numero_decimal = @numero_decimal / 16;
    END;

    RETURN @resultado;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_HexadecimalADecimal
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    DECLARE @resultado BIGINT = 0;
    DECLARE @indice INT = 1;
    DECLARE @longitud INT = LEN(@valor_entrada);
    DECLARE @digito INT;
    DECLARE @caracter CHAR(1);

    IF NULLIF(@valor_entrada, '') IS NULL OR @valor_entrada LIKE '%[^0-9A-Fa-f]%'
    BEGIN
        RETURN NULL;
    END;

    WHILE @indice <= @longitud
    BEGIN
        SET @caracter = UPPER(SUBSTRING(@valor_entrada, @indice, 1));
        SET @digito = CHARINDEX(@caracter, '0123456789ABCDEF') - 1;

        IF @resultado > (9223372036854775807 - @digito) / 16
        BEGIN
            RETURN NULL;
        END;

        SET @resultado = (@resultado * 16) + @digito;
        SET @indice = @indice + 1;
    END;

    RETURN CONVERT(VARCHAR(64), @resultado);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_BinarioAHexadecimal
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    RETURN dbo.fn_DecimalAHexadecimal(dbo.fn_BinarioADecimal(@valor_entrada));
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_HexadecimalABinario
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    RETURN dbo.fn_DecimalABinario(dbo.fn_HexadecimalADecimal(@valor_entrada));
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_BinarioAOctal
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    RETURN dbo.fn_DecimalAOctal(dbo.fn_BinarioADecimal(@valor_entrada));
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_OctalABinario
(
    @valor_entrada VARCHAR(64)
)
RETURNS VARCHAR(64)
AS
BEGIN
    RETURN dbo.fn_DecimalABinario(dbo.fn_OctalADecimal(@valor_entrada));
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_InsertarHistorialConversion
    @tipo_conversion VARCHAR(100),
    @valor_entrada VARCHAR(64),
    @valor_salida VARCHAR(64),
    @usuario_creacion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @id_historial_conversion INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.HistorialConversiones
        (
            tipo_conversion,
            valor_entrada,
            valor_salida,
            usuario_creacion
        )
        VALUES
        (
            @tipo_conversion,
            @valor_entrada,
            @valor_salida,
            @usuario_creacion
        );

        SET @id_historial_conversion = CONVERT(INT, SCOPE_IDENTITY());
        COMMIT TRANSACTION;

        SELECT
            id_historial_conversion,
            tipo_conversion,
            valor_entrada,
            valor_salida,
            fecha_creacion,
            usuario_creacion,
            fecha_modificacion,
            usuario_modificacion
        FROM dbo.HistorialConversiones
        WHERE id_historial_conversion = @id_historial_conversion;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        EXEC dbo.sp_RegistrarError
            @nombre_procedimiento = 'sp_InsertarHistorialConversion',
            @numero_error = ERROR_NUMBER(),
            @severidad_error = ERROR_SEVERITY(),
            @estado_error = ERROR_STATE(),
            @mensaje_error = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ObtenerHistorialConversiones
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT
            id_historial_conversion,
            tipo_conversion,
            valor_entrada,
            valor_salida,
            fecha_creacion,
            usuario_creacion,
            fecha_modificacion,
            usuario_modificacion
        FROM dbo.HistorialConversiones
        ORDER BY fecha_creacion DESC, id_historial_conversion DESC;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_RegistrarError
            @nombre_procedimiento = 'sp_ObtenerHistorialConversiones',
            @numero_error = ERROR_NUMBER(),
            @severidad_error = ERROR_SEVERITY(),
            @estado_error = ERROR_STATE(),
            @mensaje_error = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ObtenerHistorialConversionPorId
    @id_historial_conversion INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT
            id_historial_conversion,
            tipo_conversion,
            valor_entrada,
            valor_salida,
            fecha_creacion,
            usuario_creacion,
            fecha_modificacion,
            usuario_modificacion
        FROM dbo.HistorialConversiones
        WHERE id_historial_conversion = @id_historial_conversion;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_RegistrarError
            @nombre_procedimiento = 'sp_ObtenerHistorialConversionPorId',
            @numero_error = ERROR_NUMBER(),
            @severidad_error = ERROR_SEVERITY(),
            @estado_error = ERROR_STATE(),
            @mensaje_error = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ActualizarHistorialConversion
    @id_historial_conversion INT,
    @tipo_conversion VARCHAR(100),
    @valor_entrada VARCHAR(64),
    @valor_salida VARCHAR(64),
    @usuario_modificacion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.HistorialConversiones
        SET
            tipo_conversion = @tipo_conversion,
            valor_entrada = @valor_entrada,
            valor_salida = @valor_salida,
            fecha_modificacion = SYSDATETIME(),
            usuario_modificacion = @usuario_modificacion
        WHERE id_historial_conversion = @id_historial_conversion;

        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR('No existe el historial de conversión indicado.', 16, 1);
        END;

        COMMIT TRANSACTION;

        SELECT
            id_historial_conversion,
            tipo_conversion,
            valor_entrada,
            valor_salida,
            fecha_creacion,
            usuario_creacion,
            fecha_modificacion,
            usuario_modificacion
        FROM dbo.HistorialConversiones
        WHERE id_historial_conversion = @id_historial_conversion;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        EXEC dbo.sp_RegistrarError
            @nombre_procedimiento = 'sp_ActualizarHistorialConversion',
            @numero_error = ERROR_NUMBER(),
            @severidad_error = ERROR_SEVERITY(),
            @estado_error = ERROR_STATE(),
            @mensaje_error = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_EliminarHistorialConversion
    @id_historial_conversion INT,
    @usuario_modificacion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DELETE FROM dbo.HistorialConversiones
        WHERE id_historial_conversion = @id_historial_conversion;

        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR('No existe el historial de conversión indicado.', 16, 1);
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        EXEC dbo.sp_RegistrarError
            @nombre_procedimiento = 'sp_EliminarHistorialConversion',
            @numero_error = ERROR_NUMBER(),
            @severidad_error = ERROR_SEVERITY(),
            @estado_error = ERROR_STATE(),
            @mensaje_error = ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_BuscarHistorialConversionesPorTipo
    @tipo_conversion VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT
            id_historial_conversion,
            tipo_conversion,
            valor_entrada,
            valor_salida,
            fecha_creacion,
            usuario_creacion,
            fecha_modificacion,
            usuario_modificacion
        FROM dbo.HistorialConversiones
        WHERE tipo_conversion LIKE '%' + @tipo_conversion + '%'
        ORDER BY fecha_creacion DESC, id_historial_conversion DESC;
    END TRY
    BEGIN CATCH
        EXEC dbo.sp_RegistrarError
            @nombre_procedimiento = 'sp_BuscarHistorialConversionesPorTipo',
            @numero_error = ERROR_NUMBER(),
            @severidad_error = ERROR_SEVERITY(),
            @estado_error = ERROR_STATE(),
            @mensaje_error = ERROR_MESSAGE();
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

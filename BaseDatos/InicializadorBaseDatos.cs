using Microsoft.Data.SqlClient;

namespace APICalcu.BaseDatos;

/// <summary>Ejecuta el script SQL incluido cuando la base local aún no está preparada.</summary>
public class InicializadorBaseDatos
{
    private readonly IConfiguration _configuracion;
    private readonly IWebHostEnvironment _entorno;
    private readonly ILogger<InicializadorBaseDatos> _registrador;

    public InicializadorBaseDatos(
        IConfiguration configuracion,
        IWebHostEnvironment entorno,
        ILogger<InicializadorBaseDatos> registrador)
    {
        _configuracion = configuracion;
        _entorno = entorno;
        _registrador = registrador;
    }

    public async Task InicializarAsync()
    {
        if (!_configuracion.GetValue<bool>("InicializarBaseDatos"))
        {
            return;
        }

        var cadenaConexion = _configuracion.GetConnectionString("ConexionPredeterminada");

        if (string.IsNullOrWhiteSpace(cadenaConexion))
        {
            throw new InvalidOperationException("No se configuró la cadena de conexión ConexionPredeterminada.");
        }

        var constructorCadena = new SqlConnectionStringBuilder(cadenaConexion)
        {
            InitialCatalog = "master"
        };
        var rutaScript = Path.Combine(_entorno.ContentRootPath, "BaseDatos", "BD_CalculadoraConversiones.sql");

        if (!File.Exists(rutaScript))
        {
            throw new FileNotFoundException("No se encontró el script oficial de la base de datos.", rutaScript);
        }

        var script = await File.ReadAllTextAsync(rutaScript);
        var lotes = System.Text.RegularExpressions.Regex.Split(script, @"^\s*GO\s*(?:--.*)?$", System.Text.RegularExpressions.RegexOptions.Multiline | System.Text.RegularExpressions.RegexOptions.IgnoreCase);
        var tiempoEspera = Math.Max(5, _configuracion.GetValue<int>("TiempoEsperaSqlSegundos", 30));

        await using var conexion = new SqlConnection(constructorCadena.ConnectionString);
        await conexion.OpenAsync();

        var numeroLote = 0;
        foreach (var lote in lotes.Where(loteActual => !string.IsNullOrWhiteSpace(loteActual)))
        {
            numeroLote++;
            try
            {
                await using var comando = new SqlCommand(lote, conexion);
                comando.CommandTimeout = tiempoEspera;
                await comando.ExecuteNonQueryAsync();
            }
            catch (Exception excepcion)
            {
                _registrador.LogError(excepcion, "Falló el lote {NumeroLote} del script oficial de la base de datos.", numeroLote);
                throw;
            }
        }

        if (!await VerificarDisponibilidadAsync())
        {
            throw new InvalidOperationException("La base de datos se inicializó, pero no contiene todos los objetos requeridos.");
        }

        _registrador.LogInformation("La base de datos CalculadoraConversiones está disponible.");
    }

    /// <summary>Comprueba conexión y los objetos requeridos antes de declarar saludable la API.</summary>
    public async Task<bool> VerificarDisponibilidadAsync()
    {
        var cadenaConexion = _configuracion.GetConnectionString("ConexionPredeterminada");
        if (string.IsNullOrWhiteSpace(cadenaConexion))
        {
            return false;
        }

        const string consultaDisponibilidad = """
            SELECT CASE WHEN
                OBJECT_ID(N'dbo.HistorialConversiones', N'U') IS NOT NULL
                AND OBJECT_ID(N'dbo.RegistroErrores', N'U') IS NOT NULL
                AND COL_LENGTH(N'dbo.HistorialConversiones', N'fecha_eliminacion') IS NOT NULL
                AND COL_LENGTH(N'dbo.HistorialConversiones', N'usuario_eliminacion') IS NOT NULL
                AND OBJECT_ID(N'dbo.sp_RegistrarError', N'P') IS NOT NULL
                AND OBJECT_ID(N'dbo.sp_InsertarHistorialConversion', N'P') IS NOT NULL
                AND OBJECT_ID(N'dbo.sp_ObtenerHistorialConversiones', N'P') IS NOT NULL
                AND OBJECT_ID(N'dbo.sp_ObtenerHistorialConversionPorId', N'P') IS NOT NULL
                AND OBJECT_ID(N'dbo.sp_ActualizarHistorialConversion', N'P') IS NOT NULL
                AND OBJECT_ID(N'dbo.sp_EliminarHistorialConversion', N'P') IS NOT NULL
                AND OBJECT_ID(N'dbo.sp_BuscarHistorialConversionesPorTipo', N'P') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_DecimalABinario', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_BinarioADecimal', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_DecimalAOctal', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_OctalADecimal', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_DecimalAHexadecimal', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_HexadecimalADecimal', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_BinarioAHexadecimal', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_HexadecimalABinario', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_BinarioAOctal', N'FN') IS NOT NULL
                AND OBJECT_ID(N'dbo.fn_OctalABinario', N'FN') IS NOT NULL
            THEN 1 ELSE 0 END;
            """;

        try
        {
            await using var conexion = new SqlConnection(cadenaConexion);
            await conexion.OpenAsync();
            await using var comando = new SqlCommand(consultaDisponibilidad, conexion)
            {
                CommandTimeout = Math.Max(5, _configuracion.GetValue<int>("TiempoEsperaSqlSegundos", 30))
            };
            return Convert.ToInt32(await comando.ExecuteScalarAsync()) == 1;
        }
        catch (Exception excepcion)
        {
            _registrador.LogWarning(excepcion, "La verificación de disponibilidad de SQL Server no fue satisfactoria.");
            return false;
        }
    }
}

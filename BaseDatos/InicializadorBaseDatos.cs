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
        var script = await File.ReadAllTextAsync(rutaScript);
        var lotes = System.Text.RegularExpressions.Regex.Split(script, @"^\s*GO\s*(?:--.*)?$", System.Text.RegularExpressions.RegexOptions.Multiline | System.Text.RegularExpressions.RegexOptions.IgnoreCase);

        await using var conexion = new SqlConnection(constructorCadena.ConnectionString);
        await conexion.OpenAsync();

        foreach (var lote in lotes.Where(loteActual => !string.IsNullOrWhiteSpace(loteActual)))
        {
            await using var comando = new SqlCommand(lote, conexion);
            comando.CommandTimeout = 5;
            await comando.ExecuteNonQueryAsync();
        }

        _registrador.LogInformation("La base de datos CalculadoraConversiones está disponible.");
    }
}

using APICalcu.Datos;
using APICalcu.Modelos;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using System.Data;

namespace APICalcu.Repositorios;

/// <summary>Encapsula el acceso a los procedimientos y funciones SQL de conversiones.</summary>
public class RepositorioHistorialConversion : IRepositorioHistorialConversion
{
    private static readonly ISet<string> FuncionesPermitidas = new HashSet<string>(StringComparer.Ordinal)
    {
        "fn_DecimalABinario",
        "fn_BinarioADecimal",
        "fn_DecimalAOctal",
        "fn_OctalADecimal",
        "fn_DecimalAHexadecimal",
        "fn_HexadecimalADecimal",
        "fn_BinarioAHexadecimal",
        "fn_HexadecimalABinario",
        "fn_BinarioAOctal",
        "fn_OctalABinario"
    };

    private readonly ContextoCalculadora _contexto;
    private readonly ILogger<RepositorioHistorialConversion> _registrador;

    public RepositorioHistorialConversion(
        ContextoCalculadora contexto,
        ILogger<RepositorioHistorialConversion> registrador)
    {
        _contexto = contexto;
        _registrador = registrador;
    }

    public async Task<HistorialConversion> CrearAsync(HistorialConversion historialConversion)
    {
        try
        {
            var parametros = CrearParametrosHistorial(historialConversion);
            var parametrosCreacion = new[] { parametros[1], parametros[2], parametros[3], parametros[4] };
            var historialCreado = await _contexto.HistorialConversiones
                .FromSqlRaw(
                    "EXEC dbo.sp_InsertarHistorialConversion @TipoConversion, @ValorEntrada, @ValorSalida, @UsuarioCreacion",
                    parametrosCreacion)
                .AsNoTracking()
                .SingleAsync();

            return historialCreado;
        }
        catch (Exception excepcion)
        {
            _registrador.LogError(excepcion, "No se pudo crear el historial de conversión.");
            throw;
        }
    }

    public async Task<IReadOnlyList<HistorialConversion>> ObtenerTodosAsync()
    {
        try
        {
            return await _contexto.HistorialConversiones
                .FromSqlRaw("EXEC dbo.sp_ObtenerHistorialConversiones")
                .AsNoTracking()
                .ToListAsync();
        }
        catch (Exception excepcion)
        {
            _registrador.LogError(excepcion, "No se pudo obtener el historial de conversiones.");
            throw;
        }
    }

    public async Task<HistorialConversion?> ObtenerPorIdAsync(int idHistorialConversion)
    {
        try
        {
            var parametroId = new SqlParameter("@IdHistorialConversion", SqlDbType.Int) { Value = idHistorialConversion };

            return await _contexto.HistorialConversiones
                .FromSqlRaw("EXEC dbo.sp_ObtenerHistorialConversionPorId @IdHistorialConversion", parametroId)
                .AsNoTracking()
                .SingleOrDefaultAsync();
        }
        catch (Exception excepcion)
        {
            _registrador.LogError(excepcion, "No se pudo obtener el historial {IdHistorialConversion}.", idHistorialConversion);
            throw;
        }
    }

    public async Task<HistorialConversion> ActualizarAsync(HistorialConversion historialConversion)
    {
        try
        {
            var parametros = CrearParametrosHistorial(historialConversion);
            var parametrosActualizacion = new[] { parametros[0], parametros[1], parametros[2], parametros[3], parametros[5] };
            var historialActualizado = await _contexto.HistorialConversiones
                .FromSqlRaw(
                    "EXEC dbo.sp_ActualizarHistorialConversion @IdHistorialConversion, @TipoConversion, @ValorEntrada, @ValorSalida, @UsuarioModificacion",
                    parametrosActualizacion)
                .AsNoTracking()
                .SingleAsync();

            return historialActualizado;
        }
        catch (Exception excepcion)
        {
            _registrador.LogError(excepcion, "No se pudo actualizar el historial {IdHistorialConversion}.", historialConversion.IdHistorialConversion);
            throw;
        }
    }

    public async Task EliminarAsync(int idHistorialConversion, string usuarioModificacion)
    {
        try
        {
            var parametroId = new SqlParameter("@IdHistorialConversion", SqlDbType.Int) { Value = idHistorialConversion };
            var parametroUsuario = new SqlParameter("@UsuarioEliminacion", SqlDbType.VarChar, 100) { Value = usuarioModificacion };

            await _contexto.Database.ExecuteSqlRawAsync(
                "EXEC dbo.sp_EliminarHistorialConversion @IdHistorialConversion, @UsuarioEliminacion",
                parametroId,
                parametroUsuario);
        }
        catch (Exception excepcion)
        {
            _registrador.LogError(excepcion, "No se pudo eliminar el historial {IdHistorialConversion}.", idHistorialConversion);
            throw;
        }
    }

    public async Task<IReadOnlyList<HistorialConversion>> BuscarPorTipoAsync(string tipoConversion)
    {
        try
        {
            var parametroTipo = new SqlParameter("@TipoConversion", SqlDbType.VarChar, 100) { Value = tipoConversion };

            return await _contexto.HistorialConversiones
                .FromSqlRaw("EXEC dbo.sp_BuscarHistorialConversionesPorTipo @TipoConversion", parametroTipo)
                .AsNoTracking()
                .ToListAsync();
        }
        catch (Exception excepcion)
        {
            _registrador.LogError(excepcion, "No se pudo buscar el historial por tipo de conversión.");
            throw;
        }
    }

    public async Task<string> EjecutarFuncionAsync(string nombreFuncion, string valorEntrada)
    {
        if (!FuncionesPermitidas.Contains(nombreFuncion))
        {
            throw new ArgumentException("La función de conversión solicitada no existe.", nameof(nombreFuncion));
        }

        try
        {
            var parametroEntrada = new SqlParameter("@ValorEntrada", SqlDbType.VarChar, 64) { Value = valorEntrada };
            var consulta = $"SELECT dbo.{nombreFuncion}(@ValorEntrada) AS valor_salida";
            var resultado = await _contexto.ResultadosFunciones
                .FromSqlRaw(consulta, parametroEntrada)
                .AsNoTracking()
                .SingleAsync();

            if (string.IsNullOrWhiteSpace(resultado.ValorSalida))
            {
                throw new ArgumentException("El valor no es válido para la base numérica seleccionada.", nameof(valorEntrada));
            }

            return resultado.ValorSalida;
        }
        catch (Exception excepcion) when (excepcion is not ArgumentException)
        {
            _registrador.LogError(excepcion, "No se pudo ejecutar la función {NombreFuncion}.", nombreFuncion);
            throw;
        }
    }

    public async Task RegistrarErrorAsync(RegistroError registroError)
    {
        try
        {
            var parametros = new[]
            {
                new SqlParameter("@NombreProcedimiento", SqlDbType.VarChar, 128) { Value = registroError.NombreProcedimiento },
                new SqlParameter("@NumeroError", SqlDbType.Int) { Value = (object?)registroError.NumeroError ?? DBNull.Value },
                new SqlParameter("@SeveridadError", SqlDbType.Int) { Value = (object?)registroError.SeveridadError ?? DBNull.Value },
                new SqlParameter("@EstadoError", SqlDbType.Int) { Value = (object?)registroError.EstadoError ?? DBNull.Value },
                new SqlParameter("@MensajeError", SqlDbType.NVarChar, 4000) { Value = registroError.MensajeError }
            };

            await _contexto.Database.ExecuteSqlRawAsync(
                "EXEC dbo.sp_RegistrarError @NombreProcedimiento, @NumeroError, @SeveridadError, @EstadoError, @MensajeError",
                parametros);
        }
        catch (Exception excepcion)
        {
            _registrador.LogError(excepcion, "No se pudo registrar el error del procedimiento {NombreProcedimiento}.", registroError.NombreProcedimiento);
            throw;
        }
    }

    private static SqlParameter[] CrearParametrosHistorial(HistorialConversion historialConversion)
    {
        return
        [
            new SqlParameter("@IdHistorialConversion", SqlDbType.Int) { Value = historialConversion.IdHistorialConversion },
            new SqlParameter("@TipoConversion", SqlDbType.VarChar, 100) { Value = historialConversion.TipoConversion },
            new SqlParameter("@ValorEntrada", SqlDbType.VarChar, 64) { Value = historialConversion.ValorEntrada },
            new SqlParameter("@ValorSalida", SqlDbType.VarChar, 64) { Value = historialConversion.ValorSalida },
            new SqlParameter("@UsuarioCreacion", SqlDbType.VarChar, 100) { Value = historialConversion.UsuarioCreacion },
            new SqlParameter("@UsuarioModificacion", SqlDbType.VarChar, 100) { Value = historialConversion.UsuarioModificacion ?? historialConversion.UsuarioCreacion }
        ];
    }
}

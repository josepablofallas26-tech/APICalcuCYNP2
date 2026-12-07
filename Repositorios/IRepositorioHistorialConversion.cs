using APICalcu.Modelos;

namespace APICalcu.Repositorios;

/// <summary>Define las operaciones de acceso a datos para el historial de conversiones.</summary>
public interface IRepositorioHistorialConversion
{
    Task<HistorialConversion> CrearAsync(HistorialConversion historialConversion);
    Task<IReadOnlyList<HistorialConversion>> ObtenerTodosAsync();
    Task<HistorialConversion?> ObtenerPorIdAsync(int idHistorialConversion);
    Task<HistorialConversion> ActualizarAsync(HistorialConversion historialConversion);
    Task EliminarAsync(int idHistorialConversion, string usuarioModificacion);
    Task<IReadOnlyList<HistorialConversion>> BuscarPorTipoAsync(string tipoConversion);
    Task<string> EjecutarFuncionAsync(string nombreFuncion, string valorEntrada);
    Task RegistrarErrorAsync(RegistroError registroError);
}

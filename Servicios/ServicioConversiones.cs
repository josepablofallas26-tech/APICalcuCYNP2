using APICalcu.Modelos;
using APICalcu.Repositorios;
using System.Text.RegularExpressions;

namespace APICalcu.Servicios;

/// <summary>Valida, ejecuta y registra las conversiones solicitadas por los clientes.</summary>
public class ServicioConversiones
{
    private readonly IRepositorioHistorialConversion _repositorio;
    private readonly ILogger<ServicioConversiones> _registrador;

    public ServicioConversiones(
        IRepositorioHistorialConversion repositorio,
        ILogger<ServicioConversiones> registrador)
    {
        _repositorio = repositorio;
        _registrador = registrador;
    }

    public async Task<ResultadoConversion> ConvertirAsync(
        string valorEntrada,
        string tipoConversion,
        string nombreFuncion,
        string patronValidacion)
    {
        if (string.IsNullOrWhiteSpace(valorEntrada) || !Regex.IsMatch(valorEntrada, patronValidacion))
        {
            throw new ArgumentException("El valor de entrada no corresponde a la base numérica seleccionada.", nameof(valorEntrada));
        }

        var valorNormalizado = valorEntrada.Trim().ToUpperInvariant();
        var valorSalida = await _repositorio.EjecutarFuncionAsync(nombreFuncion, valorNormalizado);
        var historialConversion = new HistorialConversion
        {
            TipoConversion = tipoConversion,
            ValorEntrada = valorNormalizado,
            ValorSalida = valorSalida,
            UsuarioCreacion = "SistemaAPI"
        };
        var historialCreado = await _repositorio.CrearAsync(historialConversion);

        _registrador.LogInformation(
            "Se completó la conversión {TipoConversion} con historial {IdHistorialConversion}.",
            tipoConversion,
            historialCreado.IdHistorialConversion);

        return new ResultadoConversion
        {
            TipoConversion = historialCreado.TipoConversion,
            ValorEntrada = historialCreado.ValorEntrada,
            ValorSalida = historialCreado.ValorSalida,
            IdHistorialConversion = historialCreado.IdHistorialConversion,
            FechaCreacion = historialCreado.FechaCreacion
        };
    }
}

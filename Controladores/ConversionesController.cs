using APICalcu.Modelos;
using APICalcu.Repositorios;
using APICalcu.Servicios;
using Microsoft.AspNetCore.Mvc;

namespace APICalcu.Controladores;

/// <summary>Expone los endpoints de conversión y el CRUD del historial.</summary>
[ApiController]
[Route("api/[controller]")]
public class ConversionesController : ControllerBase
{
    private const string PatronBinario = "^[01]+$";
    private const string PatronOctal = "^[0-7]+$";
    private const string PatronDecimal = "^[0-9]+$";
    private const string PatronHexadecimal = "^[0-9A-Fa-f]+$";

    private readonly ServicioConversiones _servicioConversiones;
    private readonly IRepositorioHistorialConversion _repositorio;
    private readonly ILogger<ConversionesController> _registrador;

    public ConversionesController(
        ServicioConversiones servicioConversiones,
        IRepositorioHistorialConversion repositorio,
        ILogger<ConversionesController> registrador)
    {
        _servicioConversiones = servicioConversiones;
        _repositorio = repositorio;
        _registrador = registrador;
    }

    /// <summary>Convierte un valor decimal a binario mediante fn_DecimalABinario.</summary>
    [HttpGet("decimal-a-binario/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> DecimalABinario(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Decimal a binario", "fn_DecimalABinario", PatronDecimal);

    /// <summary>Convierte un valor binario a decimal mediante fn_BinarioADecimal.</summary>
    [HttpGet("binario-a-decimal/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> BinarioADecimal(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Binario a decimal", "fn_BinarioADecimal", PatronBinario);

    /// <summary>Convierte un valor decimal a octal mediante fn_DecimalAOctal.</summary>
    [HttpGet("decimal-a-octal/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> DecimalAOctal(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Decimal a octal", "fn_DecimalAOctal", PatronDecimal);

    /// <summary>Convierte un valor octal a decimal mediante fn_OctalADecimal.</summary>
    [HttpGet("octal-a-decimal/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> OctalADecimal(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Octal a decimal", "fn_OctalADecimal", PatronOctal);

    /// <summary>Convierte un valor decimal a hexadecimal mediante fn_DecimalAHexadecimal.</summary>
    [HttpGet("decimal-a-hexadecimal/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> DecimalAHexadecimal(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Decimal a hexadecimal", "fn_DecimalAHexadecimal", PatronDecimal);

    /// <summary>Convierte un valor hexadecimal a decimal mediante fn_HexadecimalADecimal.</summary>
    [HttpGet("hexadecimal-a-decimal/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> HexadecimalADecimal(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Hexadecimal a decimal", "fn_HexadecimalADecimal", PatronHexadecimal);

    /// <summary>Convierte un valor binario a hexadecimal mediante fn_BinarioAHexadecimal.</summary>
    [HttpGet("binario-a-hexadecimal/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> BinarioAHexadecimal(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Binario a hexadecimal", "fn_BinarioAHexadecimal", PatronBinario);

    /// <summary>Convierte un valor hexadecimal a binario mediante fn_HexadecimalABinario.</summary>
    [HttpGet("hexadecimal-a-binario/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> HexadecimalABinario(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Hexadecimal a binario", "fn_HexadecimalABinario", PatronHexadecimal);

    /// <summary>Convierte un valor binario a octal mediante fn_BinarioAOctal.</summary>
    [HttpGet("binario-a-octal/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> BinarioAOctal(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Binario a octal", "fn_BinarioAOctal", PatronBinario);

    /// <summary>Convierte un valor octal a binario mediante fn_OctalABinario.</summary>
    [HttpGet("octal-a-binario/{valorEntrada}")]
    [ProducesResponseType(typeof(ResultadoConversion), StatusCodes.Status200OK)]
    public Task<ActionResult<ResultadoConversion>> OctalABinario(string valorEntrada) =>
        EjecutarConversionAsync(valorEntrada, "Octal a binario", "fn_OctalABinario", PatronOctal);

    /// <summary>Obtiene todos los registros del historial.</summary>
    [HttpGet("historial")]
    [ProducesResponseType(typeof(IReadOnlyList<HistorialConversion>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<HistorialConversion>>> ObtenerHistorialAsync()
    {
        return Ok(await _repositorio.ObtenerTodosAsync());
    }

    /// <summary>Obtiene un registro de historial por su identificador.</summary>
    [HttpGet("historial/{idHistorialConversion:int}")]
    [ProducesResponseType(typeof(HistorialConversion), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<HistorialConversion>> ObtenerHistorialPorIdAsync(int idHistorialConversion)
    {
        var historialConversion = await _repositorio.ObtenerPorIdAsync(idHistorialConversion);
        return historialConversion is null ? NotFound() : Ok(historialConversion);
    }

    /// <summary>Crea manualmente un registro de historial.</summary>
    [HttpPost("historial")]
    [ProducesResponseType(typeof(HistorialConversion), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<HistorialConversion>> CrearHistorialAsync([FromBody] HistorialConversion historialConversion)
    {
        if (!ModelState.IsValid)
        {
            return ValidationProblem(ModelState);
        }

        var historialCreado = await _repositorio.CrearAsync(historialConversion);
        return CreatedAtAction(nameof(ObtenerHistorialPorIdAsync), new { historialCreado.IdHistorialConversion }, historialCreado);
    }

    /// <summary>Actualiza un registro de historial existente.</summary>
    [HttpPut("historial/{idHistorialConversion:int}")]
    [ProducesResponseType(typeof(HistorialConversion), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<HistorialConversion>> ActualizarHistorialAsync(
        int idHistorialConversion,
        [FromBody] HistorialConversion historialConversion)
    {
        if (idHistorialConversion != historialConversion.IdHistorialConversion)
        {
            return BadRequest("El identificador de la ruta no coincide con el registro enviado.");
        }

        if (await _repositorio.ObtenerPorIdAsync(idHistorialConversion) is null)
        {
            return NotFound();
        }

        return Ok(await _repositorio.ActualizarAsync(historialConversion));
    }

    /// <summary>Elimina un registro de historial.</summary>
    [HttpDelete("historial/{idHistorialConversion:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> EliminarHistorialAsync(int idHistorialConversion)
    {
        if (await _repositorio.ObtenerPorIdAsync(idHistorialConversion) is null)
        {
            return NotFound();
        }

        await _repositorio.EliminarAsync(idHistorialConversion, "SistemaAPI");
        return NoContent();
    }

    /// <summary>Busca registros de historial por tipo de conversión.</summary>
    [HttpGet("historial/tipo/{tipoConversion}")]
    [ProducesResponseType(typeof(IReadOnlyList<HistorialConversion>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<HistorialConversion>>> BuscarHistorialPorTipoAsync(string tipoConversion)
    {
        if (string.IsNullOrWhiteSpace(tipoConversion))
        {
            return BadRequest("El tipo de conversión es obligatorio.");
        }

        return Ok(await _repositorio.BuscarPorTipoAsync(tipoConversion));
    }

    /// <summary>Registra un error mediante sp_RegistrarError, como solicita el examen.</summary>
    [HttpPost("errores")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> RegistrarErrorAsync([FromBody] RegistroError registroError)
    {
        if (!ModelState.IsValid
            || string.IsNullOrWhiteSpace(registroError.NombreProcedimiento)
            || string.IsNullOrWhiteSpace(registroError.MensajeError))
        {
            return BadRequest("El procedimiento y el mensaje del error son obligatorios.");
        }

        await _repositorio.RegistrarErrorAsync(registroError);
        return NoContent();
    }

    /// <summary>Expone una respuesta controlada para errores no manejados.</summary>
    [ApiExplorerSettings(IgnoreApi = true)]
    [Route("/api/errores/no-controlado")]
    public IActionResult ErrorNoControlado()
    {
        var caracteristicaError = HttpContext.Features.Get<Microsoft.AspNetCore.Diagnostics.IExceptionHandlerPathFeature>();
        _registrador.LogError(caracteristicaError?.Error, "Se controló una excepción no manejada en la API para {Ruta}.", caracteristicaError?.Path);
        return Problem("Ocurrió un error no controlado. Revise el registro de la aplicación.", statusCode: StatusCodes.Status500InternalServerError);
    }

    private async Task<ActionResult<ResultadoConversion>> EjecutarConversionAsync(
        string valorEntrada,
        string tipoConversion,
        string nombreFuncion,
        string patronValidacion)
    {
        try
        {
            return Ok(await _servicioConversiones.ConvertirAsync(valorEntrada, tipoConversion, nombreFuncion, patronValidacion));
        }
        catch (ArgumentException excepcion)
        {
            return BadRequest(excepcion.Message);
        }
        catch (Exception excepcion)
        {
            _registrador.LogError(excepcion, "Falló la conversión {TipoConversion}.", tipoConversion);
            return Problem("No se pudo completar la conversión. Revise el registro de errores.", statusCode: StatusCodes.Status500InternalServerError);
        }
    }
}

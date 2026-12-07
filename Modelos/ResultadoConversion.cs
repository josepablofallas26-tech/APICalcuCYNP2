namespace APICalcu.Modelos;

/// <summary>Contiene el resultado generado por una función de conversión.</summary>
public class ResultadoConversion
{
    public string TipoConversion { get; set; } = string.Empty;
    public string ValorEntrada { get; set; } = string.Empty;
    public string ValorSalida { get; set; } = string.Empty;
    public int IdHistorialConversion { get; set; }
    public DateTime FechaCreacion { get; set; }
}

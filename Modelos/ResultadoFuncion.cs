using System.ComponentModel.DataAnnotations.Schema;

namespace APICalcu.Modelos;

/// <summary>Modelo sin llave utilizado para leer el valor retornado por una función SQL.</summary>
public class ResultadoFuncion
{
    [Column("valor_salida")]
    public string? ValorSalida { get; set; }
}

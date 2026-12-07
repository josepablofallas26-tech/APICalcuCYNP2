using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace APICalcu.Modelos;

/// <summary>Representa la información recibida por el procedimiento de registro de errores.</summary>
public class RegistroError
{
    [Key]
    [Column("id_registro_error")]
    public int IdRegistroError { get; set; }

    [Required]
    [StringLength(128)]
    [Column("nombre_procedimiento")]
    public string NombreProcedimiento { get; set; } = string.Empty;

    [Column("numero_error")]
    public int? NumeroError { get; set; }

    [Column("severidad_error")]
    public int? SeveridadError { get; set; }

    [Column("estado_error")]
    public int? EstadoError { get; set; }

    [Required]
    [StringLength(4000)]
    [Column("mensaje_error")]
    public string MensajeError { get; set; } = string.Empty;

    [Column("fecha_registro")]
    public DateTime FechaRegistro { get; set; }
}

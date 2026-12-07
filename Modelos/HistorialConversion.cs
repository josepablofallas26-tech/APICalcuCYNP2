using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace APICalcu.Modelos;

/// <summary>Representa un registro auditable de una conversión de bases numéricas.</summary>
public class HistorialConversion
{
    [Key]
    [Column("id_historial_conversion")]
    public int IdHistorialConversion { get; set; }

    [Required]
    [StringLength(100)]
    [Column("tipo_conversion")]
    public string TipoConversion { get; set; } = string.Empty;

    [Required]
    [StringLength(64)]
    [Column("valor_entrada")]
    public string ValorEntrada { get; set; } = string.Empty;

    [Required]
    [StringLength(64)]
    [Column("valor_salida")]
    public string ValorSalida { get; set; } = string.Empty;

    [Column("fecha_creacion")]
    public DateTime FechaCreacion { get; set; }

    [Required]
    [StringLength(100)]
    [Column("usuario_creacion")]
    public string UsuarioCreacion { get; set; } = string.Empty;

    [Column("fecha_modificacion")]
    public DateTime? FechaModificacion { get; set; }

    [StringLength(100)]
    [Column("usuario_modificacion")]
    public string? UsuarioModificacion { get; set; }

    [Column("fecha_eliminacion")]
    public DateTime? FechaEliminacion { get; set; }

    [StringLength(100)]
    [Column("usuario_eliminacion")]
    public string? UsuarioEliminacion { get; set; }
}

using APICalcu.Modelos;
using Microsoft.EntityFrameworkCore;

namespace APICalcu.Datos;

/// <summary>Contexto de Entity Framework que mapea las estructuras de la base de datos.</summary>
public class ContextoCalculadora : DbContext
{
    public ContextoCalculadora(DbContextOptions<ContextoCalculadora> opciones) : base(opciones)
    {
    }

    public DbSet<HistorialConversion> HistorialConversiones => Set<HistorialConversion>();
    public DbSet<ResultadoFuncion> ResultadosFunciones => Set<ResultadoFuncion>();
    public DbSet<RegistroError> RegistrosErrores => Set<RegistroError>();

    protected override void OnModelCreating(ModelBuilder constructorModelo)
    {
        constructorModelo.Entity<HistorialConversion>(entidad =>
        {
            entidad.ToTable("HistorialConversiones");
            entidad.Property(historial => historial.TipoConversion).HasColumnType("varchar(100)").IsUnicode(false);
            entidad.Property(historial => historial.ValorEntrada).HasColumnType("varchar(64)").IsUnicode(false);
            entidad.Property(historial => historial.ValorSalida).HasColumnType("varchar(64)").IsUnicode(false);
            entidad.Property(historial => historial.UsuarioCreacion).HasColumnType("varchar(100)").IsUnicode(false);
            entidad.Property(historial => historial.UsuarioModificacion).HasColumnType("varchar(100)").IsUnicode(false);
            entidad.Property(historial => historial.UsuarioEliminacion).HasColumnType("varchar(100)").IsUnicode(false);
            entidad.Property(historial => historial.FechaCreacion).HasColumnType("datetime2");
            entidad.Property(historial => historial.FechaModificacion).HasColumnType("datetime2");
            entidad.Property(historial => historial.FechaEliminacion).HasColumnType("datetime2");
        });
        constructorModelo.Entity<RegistroError>(entidad =>
        {
            entidad.ToTable("RegistroErrores");
            entidad.Property(error => error.NombreProcedimiento).HasColumnType("varchar(128)").IsUnicode(false);
            entidad.Property(error => error.MensajeError).HasColumnType("nvarchar(4000)");
            entidad.Property(error => error.FechaRegistro).HasColumnType("datetime2");
        });
        constructorModelo.Entity<ResultadoFuncion>().HasNoKey().ToView(null);
        base.OnModelCreating(constructorModelo);
    }
}

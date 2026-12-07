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

    protected override void OnModelCreating(ModelBuilder constructorModelo)
    {
        constructorModelo.Entity<HistorialConversion>().ToTable("HistorialConversiones");
        constructorModelo.Entity<ResultadoFuncion>().HasNoKey().ToView(null);
        base.OnModelCreating(constructorModelo);
    }
}

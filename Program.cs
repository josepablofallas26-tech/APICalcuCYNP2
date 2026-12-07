using APICalcu.BaseDatos;
using APICalcu.Datos;
using APICalcu.Repositorios;
using APICalcu.Servicios;
using Microsoft.EntityFrameworkCore;

var constructor = WebApplication.CreateBuilder(args);

constructor.Services.AddControllers();
constructor.Services.AddEndpointsApiExplorer();
constructor.Services.AddSwaggerGen();
constructor.Services.AddDbContext<ContextoCalculadora>(opciones =>
    opciones.UseSqlServer(
        constructor.Configuration.GetConnectionString("ConexionPredeterminada"),
        configuracionSql => configuracionSql.CommandTimeout(Math.Max(5, constructor.Configuration.GetValue<int>("TiempoEsperaSqlSegundos", 30)))));
constructor.Services.AddScoped<IRepositorioHistorialConversion, RepositorioHistorialConversion>();
constructor.Services.AddScoped<ServicioConversiones>();
constructor.Services.AddScoped<InicializadorBaseDatos>();
var aplicacion = constructor.Build();

try
{
    using var alcance = aplicacion.Services.CreateScope();
    var inicializador = alcance.ServiceProvider.GetRequiredService<InicializadorBaseDatos>();
    await inicializador.InicializarAsync();
}
catch (Exception excepcion)
{
    aplicacion.Logger.LogCritical(excepcion, "La API no se iniciará porque la base de datos no está preparada.");
    throw;
}

aplicacion.UseExceptionHandler("/api/errores/no-controlado");
aplicacion.UseSwagger();
aplicacion.UseSwaggerUI();
aplicacion.MapGet("/api/salud", async (InicializadorBaseDatos inicializador) =>
{
    return await inicializador.VerificarDisponibilidadAsync()
        ? Results.Ok(new { estado = "Disponible" })
        : Results.Problem("SQL Server o los objetos requeridos no están disponibles.", statusCode: StatusCodes.Status503ServiceUnavailable);
});
aplicacion.MapControllers();

aplicacion.Run();

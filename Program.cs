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
        configuracionSql => configuracionSql.CommandTimeout(5)));
constructor.Services.AddScoped<IRepositorioHistorialConversion, RepositorioHistorialConversion>();
constructor.Services.AddScoped<ServicioConversiones>();
constructor.Services.AddScoped<InicializadorBaseDatos>();
constructor.Services.AddCors(opciones =>
{
    opciones.AddPolicy("InterfazLocal", politica => politica
        .AllowAnyOrigin()
        .AllowAnyHeader()
        .AllowAnyMethod());
});

var aplicacion = constructor.Build();

aplicacion.UseExceptionHandler("/api/errores/no-controlado");
aplicacion.UseSwagger();
aplicacion.UseSwaggerUI();
aplicacion.UseCors("InterfazLocal");
aplicacion.MapGet("/api/salud", () => Results.Ok(new { estado = "Disponible" }));
aplicacion.MapControllers();

_ = Task.Run(async () =>
{
    try
    {
        using var alcance = aplicacion.Services.CreateScope();
        var inicializador = alcance.ServiceProvider.GetRequiredService<InicializadorBaseDatos>();
        await inicializador.InicializarAsync();
    }
    catch (Exception excepcion)
    {
        aplicacion.Logger.LogError(excepcion, "No fue posible inicializar la base de datos.");
    }
});

aplicacion.Run();

using Npgsql;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddSingleton<NpgsqlDataSource>(_ =>
{
    var connString = builder.Configuration.GetConnectionString("Postgres")
        ?? throw new InvalidOperationException("Falta ConnectionStrings:Postgres");
    return NpgsqlDataSource.Create(connString);
});

var app = builder.Build();

app.MapGet("/health", async (NpgsqlDataSource db, ILogger<Program> logger) =>
{
    await using var cmd = db.CreateCommand("SELECT 1");
    var result = await cmd.ExecuteScalarAsync();
    logger.LogInformation("Health check OK contra PostgreSQL: {Result}", result);
    return Results.Ok(new { status = "ok", db = result });
});

app.MapGet("/ubicaciones", async (NpgsqlDataSource db, ILogger<Program> logger) =>
{
    await using var cmd = db.CreateCommand(
        "SELECT id, codigo, nombre, descripcion FROM ubicaciones ORDER BY id");
    await using var reader = await cmd.ExecuteReaderAsync();

    var lista = new List<object>();
    while (await reader.ReadAsync())
    {
        lista.Add(new
        {
            id = reader.GetInt32(0),
            codigo = reader.GetString(1),
            nombre = reader.GetString(2),
            descripcion = reader.IsDBNull(3) ? null : reader.GetString(3)
        });
    }

    logger.LogInformation("Consultadas {Count} ubicaciones", lista.Count);
    return Results.Ok(lista);
});

app.Run();
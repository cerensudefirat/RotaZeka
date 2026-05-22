using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using RotaZeka.Application;
using RotaZeka.Application.Common.Auth;
using RotaZeka.Application.Common.Interfaces;
using RotaZeka.Infrastructure;
using RotaZeka.Infrastructure.AI;
using RotaZeka.Infrastructure.Data;
using RotaZeka.Infrastructure.Data.Seed;
using RotaZeka.WebAPI.Middlewares;
using System.Text;

var builder = WebApplication.CreateBuilder(args);

// --------------------
// 1) Controllers
// --------------------
builder.Services.AddControllers();

// --------------------
// 2) DbContext (PostgreSQL)
// --------------------
builder.Services.AddDbContext<AppDbContext>(options =>
{
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection"));

    // ✅ Debug/teşhis kolaylığı (Prod’da kapatmak istersen env'e göre koşullandır)
    if (builder.Environment.IsDevelopment())
    {
        options.EnableDetailedErrors();
        options.EnableSensitiveDataLogging();
    }
});

// ✅ IAppDbContext aynı instance üzerinden çözülür
builder.Services.AddScoped<IAppDbContext>(sp => sp.GetRequiredService<AppDbContext>());

// --------------------
// 3) MediatR (Application)
// --------------------
builder.Services.AddMediatR(cfg =>
    cfg.RegisterServicesFromAssembly(typeof(AssemblyReference).Assembly));

// --------------------
// 4) Infrastructure (JWT, hashers vb.)
// --------------------
builder.Services.AddInfrastructure();

// ✅ Current user
builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<ICurrentUserService, CurrentUserService>();

// --------------------
// 5) JWT Auth
// --------------------
builder.Services.Configure<JwtOptions>(builder.Configuration.GetSection("Jwt"));

var jwt = builder.Configuration.GetSection("Jwt").Get<JwtOptions>()
          ?? throw new InvalidOperationException("JWT ayarları eksik!");

var keyBytes = Encoding.UTF8.GetBytes(jwt.Key);

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(keyBytes),
            ValidateIssuer = false,
            ValidateAudience = false,
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero
        };
    });

builder.Services.AddAuthorization();

// --------------------
// 6) Gemini AI
// --------------------
builder.Services.Configure<GeminiOptions>(builder.Configuration.GetSection("Gemini"));

builder.Services.AddHttpClient<GeminiService>(client =>
{
    client.BaseAddress = new Uri("https://generativelanguage.googleapis.com");
});

builder.Services.AddScoped<IGenerativeAiService, GeminiService>();
builder.Services.AddMemoryCache();

// --------------------
// 7) Swagger
// --------------------
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo { Title = "RotaZeka API", Version = "v1" });

    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Description = "JWT Authorization header using the Bearer scheme. Example: \"Bearer {token}\"",
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.ApiKey,
        Scheme = "Bearer"
    });

    c.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" }
            },
            new List<string>()
        }
    });
});

// --------------------
// 8) Middlewares
// --------------------
builder.Services.AddTransient<ExceptionHandlingMiddleware>();

var app = builder.Build();

// --------------------
// 9) Pipeline
// --------------------
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();

app.UseMiddleware<ExceptionHandlingMiddleware>();

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

// --------------------
// 10) Seed (dev için)
// --------------------
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    await DbSeeder.SeedAsync(db);
}

app.Run();
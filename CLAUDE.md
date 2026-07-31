# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

Strategia360 is a political campaign field-operations backend: it tracks citizens (`Ciudadano`), door-to-door visits (`Visita`), voting-intention surveys (`VisitaIntencionVoto`/`IntencionVotoOpcion`), the volunteer/canvassing org structure (`Centuria`, `Territorio`, `UsuarioOrganizacional`, `RolOrganizacional`), field reports (`ReporteOrganizacional`), and a recommendation/reward loop (`AccionRecomendada`, `ResultadoAccion`, `PoliticaAprendida`).

The repo currently contains a single service: an ASP.NET Core 9 Web API at `services/Strategia.Service.Api`. There is no frontend, test project, or CI workflow in this repo.

## Commands

Run all commands from `services/` (where the `.sln` lives) or `services/Strategia.Service.Api/`.

```powershell
# restore & build
dotnet restore Strategia.Service.Api.sln
dotnet build Strategia.Service.Api.sln

# run locally (Swagger UI opens at /swagger, Development env)
dotnet run --project Strategia.Service.Api

# publish (matches what the Dockerfile does)
dotnet publish Strategia.Service.Api -c Release -o out
```

There is no test project in the solution — do not invent test commands.

### Docker

The `Dockerfile` expects the build context to be `services/` (it does `COPY ./Assemblies/` before `COPY Strategia.Service.Api/`), so build from there:

```powershell
docker build -t <image> -f Strategia.Service.Api/Dockerfile .
```

`docs/deploy-production.ps1` is the manual production deploy script (builds, pushes to Docker Hub, SSHes into the droplet, and recreates the `strategia360` container on the `makala-local-net` network). It embeds real host/credentials — treat it as reference, not something to run casually.

## Architecture

Standard layered Web API, one folder per layer under `Strategia.Service.Api/`:

```
Controllers  →  Services (Interface/Implementation)  →  Repositories (Interface/Implementation)  →  ContextDatabase (EF Core)
                        ↑ AutoMapper (Helper/MappingConfiguracion.cs) maps Models ↔ DTOs (DTOs/Input, DTOs/Output)
```

- **Controllers** are thin: `[Route("api/[controller]")]`, one constructor-injected service, each action is a one-line delegation (`=> Ok(await _service.XyzAsync(...))`). Follow this exact shape for new endpoints — no logic in the controller.
- **Services** hold validation and orchestration (see `VisitService.ValidarRegistroCiudadanoVisita` for the validation style: throw plain `Exception` with a Spanish user-facing message; there's no custom exception hierarchy). Services depend on a repository interface, `IMapper`, and sometimes the `ContextDatabase` directly.
- **Repositories** do the actual EF Core querying (`AsNoTracking()` for reads, explicit transactions via `_Context.Database.BeginTransactionAsync()` for multi-table writes — see `VisitRepository.SaveCitizenAndVisitAsync` for the upsert-citizen-then-insert-visit-then-insert-intentions pattern).
- **Models** (`Models/*.cs`) are EF Core entities. `Persistences/ContextDatabase.cs` is a large scaffolded-style `OnModelCreating` — most entity configuration (indexes, `HasMaxLength`, `IsUnicode(false)`, default values like `('PENDIENTE')`/`(getdate())`) lives there, not via data annotations or `IEntityTypeConfiguration`. When adding a field to a model, add the matching `entity.Property(...)` block here too.
- **DTOs** are split into `DTOs/Input` (request bodies) and `DTOs/Output` (response shapes); mappings are centralized in one AutoMapper `Profile` (`Helper/MappingConfiguracion.cs`), not scattered per-feature.
- New features (new entity + CRUD) go through all four layers plus a DI registration for the service/repository pair in `Program.cs` (`AddScoped<IXService, XService>()` / `AddScoped<IXRepository, XRepository>()`).

### Multi-tenancy convention

Most tables key off `Tienda` (store/tenant) and `Ciudad` (city) as the effective tenant discriminator, plus soft-delete via an `Activo` bit (default `1`) rather than hard deletes. Repository queries filter by `Tienda`/`Ciudad` and respect an `includeInactive` flag rather than deleting rows — follow this pattern for new queries instead of adding hard deletes.

### Shared infrastructure (`DFast.Common`)

`services/Assemblies/DFast.Common.dll` is a private, prebuilt shared library (referenced via `<Reference>` + `HintPath` in the `.csproj`, not a NuGet package) that supplies cross-cutting plumbing wired up in `Program.cs`:

- `CommonContext` — base class for `ContextDatabase`.
- `ISqlAccess`/`SqlAccess` + `AddSPSql()` — raw/stored-procedure SQL access alongside EF Core.
- `AddJwt()` / `JwtOptions` / `IAccessTokenService` / `AccessTokenValidatorMiddleware` — JWT auth.
- `AddProxyHttp()` + `restEase.services` config (`appsettings.json` `restEase:services`) — typed HTTP clients to sibling services (`dfast-notification`, `dfast-configuracion`).
- `GatewaySessionHandlerMiddleware`, `UseErrorHandler()`, `UseBaseResponseMiddleware()` — centralized session handling, exception-to-response translation, and response envelope, applied globally in the request pipeline.
- `AddSwaggerGen()`/CORS/Serilog are configured directly in `Program.cs` (not via `DFast.Common`).

Because this DLL isn't source in this repo, don't assume you can inspect or change its behavior — treat its public surface as a fixed dependency.

### Configuration

`appsettings.json` itself is nearly empty; real settings live in `appsettings.Development.json` and `appsettings.Production.json` (selected via `ASPNETCORE_ENVIRONMENT`), covering `bdd:cn` (SQL Server connection string), `redis`, `jwt`, `proxy`, `restEase:services`, Serilog, and metrics/tracing (Zipkin/Elastic — currently disabled in `Program.cs`, the wiring is commented out). These environment files contain live credentials committed to the repo — be careful not to echo their contents back into logs, PRs, or generated docs, and don't add new secrets here without checking with the user first.

INSERT INTO [dajimene_dfast].[Security].[Usuario] (
    Id,
    [Key],
    Email,
    Sistema,
    Institucion,
    Rol,
    [Password],
    TipoIdentificacion,
    Identificacion,
    Nombres,
    Apellidos,
    Telefono1,
    Telefono2,
    Direccion,
    Activo,
    Oficina,
    UbicacionGeografica2,
    FechaUltimoAcceso,
    Estado,
    Estacion,
    Intentos,
    FechaCaducidadPass
)
SELECT
    NEWID(),
    src.[Key],
    NULL,
    'STRATEGIA',
    'ADN',
    'VISITADOR',
    'gGqA1HgtCgwFvvjjicHVGnGqwsOhTrW69tRjhEZpXu5yh0JRMzi/YQL1BQSNSkdH',
    'CEDULA',
    NULL,
    src.Nombres,
    src.Apellidos,
    NULL,
    NULL,
    NULL,
    1,
    0,
    'PEDERNALES',
    NULL,
    NULL,
    NULL,
    0,
    NULL
FROM (
    VALUES
        ('mobando',     'Miguel',    'Obando'),
        ('yzambrano',   'Yajaira', 'Zambrano'),
        ('lsabando',   'Luis',  'Sabando'),
        ('rpalacios',   'Ruth',      'Palacios'),
        ('arayo',  'Alisson',  'Rayo'),
        ('mintriago',   'Milena',    'Intriago'),
        ('ycoppiano',  'Yuli',     'Coppiano'),
) AS src([Key], Nombres, Apellidos)
WHERE NOT EXISTS (
    SELECT 1
    FROM [dajimene_dfast].[Security].[Usuario] u
    WHERE u.Sistema = 'STRATEGIA'
      AND u.[Key] = src.[Key]
);

select * from [dajimene_dfast].[Security].[Usuario]
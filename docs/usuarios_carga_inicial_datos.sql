INSERT INTO [dajimene_dfast].[Security].[Usuario] (
    Id,    [Key],    Email,    Sistema,    Institucion,    Rol,    [Password],    TipoIdentificacion,    Identificacion,    Nombres,
    Apellidos,    Telefono1,    Telefono2,    Direccion,    Activo,    Oficina,    UbicacionGeografica2,    FechaUltimoAcceso,    Estado,    Estacion,    Intentos,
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
        ('portiz',    'Paola',   'Ortiz'),
        ('jmoreira',  'José',    'Moreira'),
        ('jarcentales','José',   'Arcentales'),
        ('jviteri',   'Julio',   'Viteri'),
        ('vespinoza', 'Víctor',  'Espinoza'),
        ('jcedeno',   'Julio',   'Cedeño'),
        ('lzambrano', 'Luis',    'Zambrano'),
        ('ereyna',    'Evelin',  'Reyna'),
        ('jquinones', 'Juana',   'Quiñones'),
        ('despinoza', 'Dixon',   'Espinoza'),
        ('jarroyo',   'José',    'Arroyo'),
        ('bchang',    'Brayan',  'Chang'),
        ('evalencia', 'Evelin',  'Valencia'),
        ('lmoreira',  'Luis',    'Moreira'),
        ('jvarga',    'Julady',  'Varga'),
        ('jalvarez',  'Julián',  'Álvarez'),
        ('dsabado',   'Diego',   'Sábado'),
        ('jponce',    'Javier',  'Ponce'),
        ('jrosales',  'Jessica', 'Rosales'),
        ('pcaimayo',  'Patricia','Caimayo'),
		('otoapanta',  'Omar','Toapanta'),
		('emero',  'Elio', 'Mero')
) AS src([Key], Nombres, Apellidos)
WHERE NOT EXISTS (
    SELECT 1
    FROM [dajimene_dfast].[Security].[Usuario] u
    WHERE u.Sistema = 'STRATEGIA'
      AND u.[Key] = src.[Key]
);
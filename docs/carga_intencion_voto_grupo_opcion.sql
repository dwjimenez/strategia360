SET NOCOUNT ON;
GO

BEGIN TRANSACTION;

DELETE FROM dbo.IntencionVotoOpcion;
DELETE FROM dbo.IntencionVotoGrupo;

DBCC CHECKIDENT ('dbo.IntencionVotoOpcion', RESEED, 0);
DBCC CHECKIDENT ('dbo.IntencionVotoGrupo', RESEED, 0);

COMMIT TRANSACTION;
GO

/*==============================================================*/
/* 1. MAESTRO DETALLE DE INTENCION DE VOTO                      */
/*==============================================================*/

INSERT INTO dbo.IntencionVotoGrupo
(
    Tienda, Ciudad, CodigoDignidad, FieldName, ObsFieldName, ObsLabel, Titulo, Orden, Activo,
    FechaCreacion, UsuarioCreacion, OficinaCreacion, EstacionCreacion
)
SELECT
    v.Tienda,
    v.Ciudad,
    v.CodigoDignidad,
    v.FieldName,
    v.ObsFieldName,
    v.ObsLabel,
    v.Titulo,
    v.Orden,
    1,
    GETDATE(),
    'SEED',
    1,
    'SCRIPT'
FROM
(
    VALUES
    ('ADN', 'PEDERNALES', 'ALCALDE',  'votoAlcalde',  'obsAlcalde',  'Observacion para alcalde',  'Alcalde',  1),
    ('ADN', 'PEDERNALES', 'CONCEJAL', 'votoConcejal', 'obsConcejal', 'Observacion para concejal', 'Concejal', 2),
    ('ADN', 'PEDERNALES', 'VOCALES',  'votoVocales',  'obsVocales',  'Observacion para vocales',  'Vocales',  3)
) v(Tienda, Ciudad, CodigoDignidad, FieldName, ObsFieldName, ObsLabel, Titulo, Orden);
GO

INSERT INTO dbo.IntencionVotoOpcion
(
    IdIntencionVotoGrupo, CodigoIntencionVotoOpcion, NombreOpcion, Orden, Activo,
    FechaCreacion, UsuarioCreacion, OficinaCreacion, EstacionCreacion
)
SELECT
    g.IdIntencionVotoGrupo,
    v.CodigoIntencionVotoOpcion,
    v.NombreOpcion,
    v.Orden,
    1,
    GETDATE(),
    'SEED',
    1,
    'SCRIPT'
FROM
(
    VALUES
    ('ADN', 'PEDERNALES', 'ALCALDE',  'PATRICIA_SALTOS', 'Patricia Saltos',   1),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'DIEGO_CELORIO',   'Diego Celorio',     2),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'SANTOS_CEDENO',   'Santos Cedeno',     3),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'ROSY_PUERTAS',    'Rosy Puertas',      4),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'DAVID_ZAMBRANO',  'David Zambrano',    5),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'EDUARDO_CHICA',   'Eduardo Chica',     6),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'ALC_INDECISO',    'Indeciso',          7),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'ALC_BLANCO',      'Voto blanco',       8),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'ALC_NULO',        'Voto nulo',         9),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'ALC_NO_VOTA',     'No vota',           10),
    ('ADN', 'PEDERNALES', 'ALCALDE',  'ALC_NO_RESPONDE', 'No responde',       11),

    ('ADN', 'PEDERNALES', 'CONCEJAL', 'CON_NUESTRO',     'Nuestra lista',     1),
    ('ADN', 'PEDERNALES', 'CONCEJAL', 'CON_COMP_A',      'Contrincante A',    2),
    ('ADN', 'PEDERNALES', 'CONCEJAL', 'CON_COMP_B',      'Contrincante B',    3),
    ('ADN', 'PEDERNALES', 'CONCEJAL', 'CON_INDECISO',    'Indeciso',          4),
    ('ADN', 'PEDERNALES', 'CONCEJAL', 'CON_BLANCO',      'Voto blanco',       5),
    ('ADN', 'PEDERNALES', 'CONCEJAL', 'CON_NULO',        'Voto nulo',         6),
    ('ADN', 'PEDERNALES', 'CONCEJAL', 'CON_NO_VOTA',     'No vota',           7),
    ('ADN', 'PEDERNALES', 'CONCEJAL', 'CON_NO_RESPONDE', 'No responde',       8),

    ('ADN', 'PEDERNALES', 'VOCALES',  'VOC_NUESTRO',     'Nuestra lista',     1),
    ('ADN', 'PEDERNALES', 'VOCALES',  'VOC_COMP_A',      'Contrincante A',    2),
    ('ADN', 'PEDERNALES', 'VOCALES',  'VOC_COMP_B',      'Contrincante B',    3),
    ('ADN', 'PEDERNALES', 'VOCALES',  'VOC_INDECISO',    'Indeciso',          4),
    ('ADN', 'PEDERNALES', 'VOCALES',  'VOC_BLANCO',      'Voto blanco',       5),
    ('ADN', 'PEDERNALES', 'VOCALES',  'VOC_NULO',        'Voto nulo',         6),
    ('ADN', 'PEDERNALES', 'VOCALES',  'VOC_NO_VOTA',     'No vota',           7),
    ('ADN', 'PEDERNALES', 'VOCALES',  'VOC_NO_RESPONDE', 'No responde',       8)
) v(Tienda, Ciudad, CodigoDignidad, CodigoIntencionVotoOpcion, NombreOpcion, Orden)
INNER JOIN dbo.IntencionVotoGrupo g
    ON g.Tienda = v.Tienda
   AND g.Ciudad = v.Ciudad
   AND g.CodigoDignidad = v.CodigoDignidad;
GO

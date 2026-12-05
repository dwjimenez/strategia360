SET NOCOUNT ON;
GO

/*
    Script de comparacion:
    - Limpia Ciudadano, Visita y VisitaIntencionVoto
    - Reinicia identidades
    - Inserta 500 ciudadanos
    - Inserta 1000 visitas (2 por ciudadano)
    - Inserta 3 intenciones de voto por visita: ALCALDE, CONCEJAL, VOCALES
    - Fechas distribuidas entre 2026-05-01 y 2026-09-30
*/

DECLARE @Tienda VARCHAR(32) = 'ADN';
DECLARE @Ciudad VARCHAR(64) = 'PEDERNALES';
DECLARE @UsuarioSistema VARCHAR(32) = 'SEED_COMPARE';
DECLARE @Oficina INT = 1;
DECLARE @Estacion VARCHAR(32) = 'SCRIPT_COMPARE';
DECLARE @FechaInicio DATE = '2026-05-01';
DECLARE @FechaFin DATE = '2026-09-30';

IF OBJECT_ID('tempdb..#TerritoriosBase') IS NOT NULL DROP TABLE #TerritoriosBase;
IF OBJECT_ID('tempdb..#NombresBase') IS NOT NULL DROP TABLE #NombresBase;
IF OBJECT_ID('tempdb..#ApellidosBase') IS NOT NULL DROP TABLE #ApellidosBase;

BEGIN TRANSACTION;

DELETE FROM dbo.VisitaIntencionVoto;
DBCC CHECKIDENT ('dbo.VisitaIntencionVoto', RESEED, 0);

DELETE FROM dbo.Visita;
DBCC CHECKIDENT ('dbo.Visita', RESEED, 0);

DELETE FROM dbo.Ciudadano;
DBCC CHECKIDENT ('dbo.Ciudadano', RESEED, 0);

COMMIT TRANSACTION;

SELECT
    ROW_NUMBER() OVER (ORDER BY t.CodigoCenturia, t.CodigoTerritorio) AS RowNum,
    t.CodigoCenturia,
    t.CodigoTerritorio,
    ISNULL(NULLIF(LTRIM(RTRIM(t.Parroquia)), ''), t.CodigoCenturia) AS Parroquia,
    ISNULL(NULLIF(LTRIM(RTRIM(t.Barrio)), ''), t.CodigoTerritorio) AS Barrio
INTO #TerritoriosBase
FROM dbo.Territorio t
WHERE t.Tienda = @Tienda
  AND t.Ciudad = @Ciudad
  AND ISNULL(t.Activo, 1) = 1;

IF NOT EXISTS (SELECT 1 FROM #TerritoriosBase)
BEGIN
    RAISERROR('No existen territorios activos para ADN / PEDERNALES.', 16, 1);
    RETURN;
END;

SELECT ROW_NUMBER() OVER (ORDER BY Nombre) AS RowNum, Nombre
INTO #NombresBase
FROM
(
    VALUES
        ('Carlos'),
        ('Diana'),
        ('Felipe'),
        ('Gabriela'),
        ('Henry'),
        ('Ines'),
        ('Javier'),
        ('Karen'),
        ('Luis'),
        ('Maria'),
        ('Nestor'),
        ('Olga'),
        ('Pablo'),
        ('Rocio'),
        ('Sergio'),
        ('Tatiana'),
        ('Ulises'),
        ('Valeria'),
        ('Walter'),
        ('Yadira')
) q(Nombre);

SELECT ROW_NUMBER() OVER (ORDER BY Apellido) AS RowNum, Apellido
INTO #ApellidosBase
FROM
(
    VALUES
        ('Alvarez'),
        ('Cedeño'),
        ('Cevallos'),
        ('Chang'),
        ('Espinoza'),
        ('Galarza'),
        ('Mejia'),
        ('Mendoza'),
        ('Mero'),
        ('Moncayo'),
        ('Morales'),
        ('Moreira'),
        ('Mosquera'),
        ('Ortiz'),
        ('Pardo'),
        ('Ponce'),
        ('Quinones'),
        ('Reyna'),
        ('Rosales'),
        ('Viteri')
) q(Apellido);

DECLARE @TotalTerritorios INT = (SELECT COUNT(*) FROM #TerritoriosBase);
DECLARE @TotalNombres INT = (SELECT COUNT(*) FROM #NombresBase);
DECLARE @TotalApellidos INT = (SELECT COUNT(*) FROM #ApellidosBase);
DECLARE @TotalDias INT = DATEDIFF(DAY, @FechaInicio, @FechaFin);

;WITH UsuariosBase AS
(
    SELECT *
    FROM
    (
        VALUES
            (1, 'portiz'),
            (2, 'jmoreira'),
            (3, 'jarcentales'),
            (4, 'jviteri'),
            (5, 'vespinoza'),
            (6, 'jcedeno'),
            (7, 'lzambrano'),
            (8, 'ereyna'),
            (9, 'jquinones'),
            (10, 'despinoza'),
            (11, 'jarroyo'),
            (12, 'bchang'),
            (13, 'evalencia'),
            (14, 'lmoreira'),
            (15, 'jvarga'),
            (16, 'jalvarez'),
            (17, 'dsabado'),
            (18, 'jponce'),
            (19, 'jrosales'),
            (20, 'pcaimayo'),
            (21, 'fpardo'),
            (22, 'ggalarza'),
            (23, 'gmorales'),
            (24, 'rmoncayo'),
            (25, 'wvalencia'),
            (26, 'cmendoza'),
            (27, 'jzambrano'),
            (28, 'mcedeno'),
            (29, 'lmejia'),
            (30, 'mintriago'),
            (31, 'lcevallos'),
            (32, 'pmosquera'),
            (33, 'adminadn'),
            (34, 'emero')
    ) q(RowNum, CodigoUsuario)
),
OpcionesAlcalde AS
(
    SELECT *
    FROM
    (
        VALUES
            (1, 'PATRICIA_SALTOS'),
            (2, 'DIEGO_CELORIO'),
            (3, 'SANTOS_CEDENO'),
            (4, 'ROSY_PUERTAS'),
            (5, 'DAVID_ZAMBRANO'),
            (6, 'EDUARDO_CHICA'),
            (7, 'ALC_INDECISO'),
            (8, 'ALC_BLANCO'),
            (9, 'ALC_NULO'),
            (10, 'ALC_NO_VOTA'),
            (11, 'ALC_NO_RESPONDE')
    ) q(RowNum, CodigoIntencionVotoOpcion)
),
OpcionesConcejal AS
(
    SELECT *
    FROM
    (
        VALUES
            (1, 'CON_NUESTRO'),
            (2, 'CON_COMP_A'),
            (3, 'CON_COMP_B'),
            (4, 'CON_INDECISO'),
            (5, 'CON_BLANCO'),
            (6, 'CON_NULO'),
            (7, 'CON_NO_VOTA'),
            (8, 'CON_NO_RESPONDE')
    ) q(RowNum, CodigoIntencionVotoOpcion)
),
OpcionesVocales AS
(
    SELECT *
    FROM
    (
        VALUES
            (1, 'VOC_NUESTRO'),
            (2, 'VOC_COMP_A'),
            (3, 'VOC_COMP_B'),
            (4, 'VOC_INDECISO'),
            (5, 'VOC_BLANCO'),
            (6, 'VOC_NULO'),
            (7, 'VOC_NO_VOTA'),
            (8, 'VOC_NO_RESPONDE')
    ) q(RowNum, CodigoIntencionVotoOpcion)
),
NumerosCiudadano AS
(
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1
    FROM NumerosCiudadano
    WHERE n < 500
),
CiudadanosSimulados AS
(
    SELECT
        n,
        'CMP' + RIGHT('0000' + CAST(n AS VARCHAR(10)), 4) AS Codigo,
        ((n - 1) % @TotalTerritorios) + 1 AS TerritorioRowNum,
        ((n - 1) % @TotalNombres) + 1 AS NombreRowNum1,
        ((n + 5) % @TotalNombres) + 1 AS NombreRowNum2,
        ((n - 1) % @TotalApellidos) + 1 AS ApellidoRowNum1,
        ((n + 3) % @TotalApellidos) + 1 AS ApellidoRowNum2,
        '09' + RIGHT('00000000' + CAST(700000 + n AS VARCHAR(10)), 8) AS NumeroCelular,
        CASE WHEN n % 2 = 0 THEN 'femenino' ELSE 'masculino' END AS Genero,
        2 + (n % 5) AS MiembrosFamilia,
        1 + (n % 4) AS MiembrosVotan,
        CASE WHEN n % 11 = 0 THEN 1 ELSE 0 END AS MiembrosDiscapacidad,
        CAST(-0.145000 + ((n % 200) * 0.000310) AS DECIMAL(18,10)) AS PosX,
        CAST(-79.980000 + ((n % 200) * 0.000270) AS DECIMAL(18,10)) AS PosY
    FROM NumerosCiudadano
),
CiudadanosInsertar AS
(
    SELECT
        c.n,
        c.Codigo,
        t.CodigoTerritorio,
        t.CodigoCenturia,
        CASE WHEN c.n % 4 = 0 THEN n1.Nombre + ' ' + n2.Nombre ELSE n1.Nombre END AS Nombres,
        a1.Apellido + ' ' + a2.Apellido AS Apellidos,
        c.NumeroCelular,
        c.Genero,
        c.MiembrosFamilia,
        CASE WHEN c.MiembrosVotan > c.MiembrosFamilia THEN c.MiembrosFamilia ELSE c.MiembrosVotan END AS MiembrosVotan,
        c.MiembrosDiscapacidad,
        t.Parroquia,
        t.Barrio,
        'Sector ' + t.Barrio + ', lote ' + CAST(c.n AS VARCHAR(10)) AS Direccion,
        c.PosX,
        c.PosY
    FROM CiudadanosSimulados c
    INNER JOIN #TerritoriosBase t
        ON t.RowNum = c.TerritorioRowNum
    INNER JOIN #NombresBase n1
        ON n1.RowNum = c.NombreRowNum1
    INNER JOIN #NombresBase n2
        ON n2.RowNum = c.NombreRowNum2
    INNER JOIN #ApellidosBase a1
        ON a1.RowNum = c.ApellidoRowNum1
    INNER JOIN #ApellidosBase a2
        ON a2.RowNum = c.ApellidoRowNum2
)
INSERT INTO dbo.Ciudadano
(
    Tienda, Ciudad, CodigoTerritorio, CodigoCenturia, Codigo, Nombres, Apellidos,
    NumeroCelular, Genero, MiembrosFamilia, MiembrosVotan, MiembrosDiscapacidad,
    Parroquia, Barrio, Direccion, PosX, PosY, Activo,
    FechaCreacion, UsuarioCreacion, OficinaCreacion, EstacionCreacion
)
SELECT
    @Tienda,
    @Ciudad,
    c.CodigoTerritorio,
    c.CodigoCenturia,
    c.Codigo,
    c.Nombres,
    c.Apellidos,
    c.NumeroCelular,
    c.Genero,
    c.MiembrosFamilia,
    c.MiembrosVotan,
    c.MiembrosDiscapacidad,
    c.Parroquia,
    c.Barrio,
    c.Direccion,
    c.PosX,
    c.PosY,
    1,
    GETDATE(),
    @UsuarioSistema,
    @Oficina,
    @Estacion
FROM CiudadanosInsertar c
OPTION (MAXRECURSION 0);

;WITH UsuariosBase AS
(
    SELECT *
    FROM
    (
        VALUES
            (1, 'portiz'),
            (2, 'jmoreira'),
            (3, 'jarcentales'),
            (4, 'jviteri'),
            (5, 'vespinoza'),
            (6, 'jcedeno'),
            (7, 'lzambrano'),
            (8, 'ereyna'),
            (9, 'jquinones'),
            (10, 'despinoza'),
            (11, 'jarroyo'),
            (12, 'bchang'),
            (13, 'evalencia'),
            (14, 'lmoreira'),
            (15, 'jvarga'),
            (16, 'jalvarez'),
            (17, 'dsabado'),
            (18, 'jponce'),
            (19, 'jrosales'),
            (20, 'pcaimayo'),
            (21, 'fpardo'),
            (22, 'ggalarza'),
            (23, 'gmorales'),
            (24, 'rmoncayo'),
            (25, 'wvalencia'),
            (26, 'cmendoza'),
            (27, 'jzambrano'),
            (28, 'mcedeno'),
            (29, 'lmejia'),
            (30, 'mintriago'),
            (31, 'lcevallos'),
            (32, 'pmosquera'),
            (33, 'adminadn'),
            (34, 'emero')
    ) q(RowNum, CodigoUsuario)
),
CiudadanosBase AS
(
    SELECT
        ROW_NUMBER() OVER (ORDER BY c.IdCiudadano) AS RowNum,
        c.IdCiudadano,
        c.Codigo,
        c.Nombres,
        c.Apellidos,
        c.CodigoCenturia,
        c.CodigoTerritorio,
        c.PosX,
        c.PosY
    FROM dbo.Ciudadano c
    WHERE c.Tienda = @Tienda
      AND c.Ciudad = @Ciudad
      AND c.Codigo LIKE 'CMP%'
),
PlanVisitas AS
(
    SELECT
        c.RowNum AS VisitSeed,
        c.IdCiudadano,
        c.CodigoCenturia,
        c.CodigoTerritorio,
        c.Nombres,
        c.Apellidos,
        c.PosX,
        c.PosY,
        1 AS NumeroVisitaCiudadano,
        DATEADD(DAY, (c.RowNum - 1) % (@TotalDias + 1), @FechaInicio) AS FechaVisita
    FROM CiudadanosBase c

    UNION ALL

    SELECT
        500 + c.RowNum AS VisitSeed,
        c.IdCiudadano,
        c.CodigoCenturia,
        c.CodigoTerritorio,
        c.Nombres,
        c.Apellidos,
        c.PosX,
        c.PosY,
        2 AS NumeroVisitaCiudadano,
        DATEADD(DAY, ((c.RowNum - 1) % (@TotalDias + 1)) + 20 + (c.RowNum % 25), @FechaInicio) AS FechaVisita
    FROM CiudadanosBase c
),
VisitasPreparadas AS
(
    SELECT
        p.*,
        u.CodigoUsuario
    FROM PlanVisitas p
    INNER JOIN UsuariosBase u
        ON u.RowNum = (((p.VisitSeed - 1) % 34) + 1)
)
INSERT INTO dbo.Visita
(
    IdCiudadano, Tienda, Ciudad, CodigoUsuario, CodigoCenturia, CodigoTerritorio,
    FechaVisita, ProblemaInterno, ProblemaFamiliar, TemaInteresReal, ReferidoNombres, ReferidoTelefono,
    NotaEncuestador, PosX, PosY, EstadoSync, Activo,
    FechaCreacion, UsuarioCreacion, OficinaCreacion, EstacionCreacion
)
SELECT
    v.IdCiudadano,
    @Tienda,
    @Ciudad,
    v.CodigoUsuario,
    v.CodigoCenturia,
    v.CodigoTerritorio,
    DATEADD(MINUTE, v.VisitSeed % 720, CAST(v.FechaVisita AS DATETIME)),
    CASE v.VisitSeed % 7
        WHEN 0 THEN 'Debilidad de coordinacion local.'
        WHEN 1 THEN 'Poca presencia de brigadas.'
        WHEN 2 THEN 'Seguimiento irregular a lideres.'
        WHEN 3 THEN 'Baja organizacion territorial.'
        WHEN 4 THEN 'Falta de articulacion barrial.'
        WHEN 5 THEN 'Escasa movilizacion de estructura.'
        ELSE 'Necesidad de refuerzo operativo.'
    END,
    CASE v.VisitSeed % 7
        WHEN 0 THEN 'Preocupacion por seguridad.'
        WHEN 1 THEN 'Solicitud de empleo.'
        WHEN 2 THEN 'Problemas en vias.'
        WHEN 3 THEN 'Atencion de salud insuficiente.'
        WHEN 4 THEN 'Servicios basicos limitados.'
        WHEN 5 THEN 'Apoyo al emprendimiento.'
        ELSE 'Necesidades productivas del hogar.'
    END,
    CASE v.VisitSeed % 7
        WHEN 0 THEN 'Seguridad'
        WHEN 1 THEN 'Empleo'
        WHEN 2 THEN 'Vialidad'
        WHEN 3 THEN 'Salud'
        WHEN 4 THEN 'Servicios basicos'
        WHEN 5 THEN 'Emprendimiento'
        ELSE 'Produccion'
    END,
    CASE
        WHEN v.VisitSeed % 9 = 0 THEN 'Referido ' + CAST(v.VisitSeed AS VARCHAR(10))
        WHEN v.VisitSeed % 13 = 0 THEN 'Contacto ' + CAST(v.VisitSeed AS VARCHAR(10))
        ELSE NULL
    END,
    CASE
        WHEN v.VisitSeed % 9 = 0 THEN '098' + RIGHT('0000000' + CAST(v.VisitSeed AS VARCHAR(10)), 7)
        WHEN v.VisitSeed % 13 = 0 THEN '097' + RIGHT('0000000' + CAST(v.VisitSeed AS VARCHAR(10)), 7)
        ELSE NULL
    END,
    CASE
        WHEN v.NumeroVisitaCiudadano = 1 THEN 'Primera visita de levantamiento a ' + v.Nombres + ' ' + v.Apellidos + '.'
        ELSE 'Segunda visita de seguimiento a ' + v.Nombres + ' ' + v.Apellidos + '.'
    END,
    v.PosX,
    v.PosY,
    'SINCRONIZADO',
    1,
    GETDATE(),
    @UsuarioSistema,
    @Oficina,
    @Estacion
FROM VisitasPreparadas v
WHERE CAST(v.FechaVisita AS DATE) <= @FechaFin;

;WITH VisitasBase AS
(
    SELECT
        v.IdVisita
    FROM dbo.Visita v
    INNER JOIN dbo.Ciudadano c
        ON c.IdCiudadano = v.IdCiudadano
    WHERE c.Tienda = @Tienda
      AND c.Ciudad = @Ciudad
      AND c.Codigo LIKE 'CMP%'
),
IntencionesGeneradas AS
(
    SELECT
        v.IdVisita,
        'ALCALDE' AS CodigoDignidad,
        CASE ((v.IdVisita - 1) % 11) + 1
            WHEN 1 THEN 'PATRICIA_SALTOS'
            WHEN 2 THEN 'DIEGO_CELORIO'
            WHEN 3 THEN 'SANTOS_CEDENO'
            WHEN 4 THEN 'ROSY_PUERTAS'
            WHEN 5 THEN 'DAVID_ZAMBRANO'
            WHEN 6 THEN 'EDUARDO_CHICA'
            WHEN 7 THEN 'ALC_INDECISO'
            WHEN 8 THEN 'ALC_BLANCO'
            WHEN 9 THEN 'ALC_NULO'
            WHEN 10 THEN 'ALC_NO_VOTA'
            ELSE 'ALC_NO_RESPONDE'
        END AS CodigoIntencionVotoOpcion,
        'Registro comparativo de alcalde para visita ' + CAST(v.IdVisita AS VARCHAR(10)) AS Observacion
    FROM VisitasBase v

    UNION ALL

    SELECT
        v.IdVisita,
        'CONCEJAL',
        CASE ((v.IdVisita - 1) % 8) + 1
            WHEN 1 THEN 'CON_NUESTRO'
            WHEN 2 THEN 'CON_COMP_A'
            WHEN 3 THEN 'CON_COMP_B'
            WHEN 4 THEN 'CON_INDECISO'
            WHEN 5 THEN 'CON_BLANCO'
            WHEN 6 THEN 'CON_NULO'
            WHEN 7 THEN 'CON_NO_VOTA'
            ELSE 'CON_NO_RESPONDE'
        END,
        'Registro comparativo de concejal para visita ' + CAST(v.IdVisita AS VARCHAR(10))
    FROM VisitasBase v

    UNION ALL

    SELECT
        v.IdVisita,
        'VOCALES',
        CASE ((v.IdVisita - 1) % 8) + 1
            WHEN 1 THEN 'VOC_NUESTRO'
            WHEN 2 THEN 'VOC_COMP_A'
            WHEN 3 THEN 'VOC_COMP_B'
            WHEN 4 THEN 'VOC_INDECISO'
            WHEN 5 THEN 'VOC_BLANCO'
            WHEN 6 THEN 'VOC_NULO'
            WHEN 7 THEN 'VOC_NO_VOTA'
            ELSE 'VOC_NO_RESPONDE'
        END,
        'Registro comparativo de vocales para visita ' + CAST(v.IdVisita AS VARCHAR(10))
    FROM VisitasBase v
)
INSERT INTO dbo.VisitaIntencionVoto
(
    IdVisita, CodigoDignidad, CodigoIntencionVotoOpcion, Observacion,
    FechaCreacion, UsuarioCreacion, OficinaCreacion, EstacionCreacion
)
SELECT
    i.IdVisita,
    i.CodigoDignidad,
    i.CodigoIntencionVotoOpcion,
    i.Observacion,
    GETDATE(),
    @UsuarioSistema,
    @Oficina,
    @Estacion
FROM IntencionesGeneradas i
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.VisitaIntencionVoto iv
    WHERE iv.IdVisita = i.IdVisita
      AND iv.CodigoDignidad = i.CodigoDignidad
);

PRINT 'Script completado: 500 ciudadanos, 1000 visitas y 3000 registros en VisitaIntencionVoto.';
GO

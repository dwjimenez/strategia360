SET NOCOUNT ON;
GO

/*
    Script de simulacion masiva con datos mas reales:
    - 700 ciudadanos simulados
    - 1000 visitas simuladas
    - 300 ciudadanos con una segunda visita en una fecha distinta
    - 3 intenciones de voto por visita: ALCALDE, CONCEJAL, VOCALES
    - Nombres y apellidos construidos a partir de usuarios reales de los archivos:
        docs/usuarios_carga_dos_datos.sql
        docs/usuarios_carga_inicial_datos.sql

    Requisitos previos:
    - dbo.Centuria
    - dbo.Territorio
    - dbo.IntencionVotoOpcion
    - dbo.UsuarioOrganizacional
*/

DECLARE @Tienda VARCHAR(32) = 'ADN';
DECLARE @Ciudad VARCHAR(64) = 'PEDERNALES';
DECLARE @UsuarioSistema VARCHAR(32) = 'SEED_SIM';
DECLARE @Oficina INT = 1;
DECLARE @Estacion VARCHAR(32) = 'SCRIPT_SIM';

IF OBJECT_ID('tempdb..#TerritoriosSim') IS NOT NULL DROP TABLE #TerritoriosSim;
IF OBJECT_ID('tempdb..#NombresBase') IS NOT NULL DROP TABLE #NombresBase;
IF OBJECT_ID('tempdb..#ApellidosBase') IS NOT NULL DROP TABLE #ApellidosBase;

SELECT
    ROW_NUMBER() OVER (ORDER BY t.CodigoCenturia, t.CodigoTerritorio) AS RowNum,
    t.CodigoCenturia,
    t.CodigoTerritorio,
    ISNULL(NULLIF(LTRIM(RTRIM(t.Parroquia)), ''), t.CodigoCenturia) AS Parroquia,
    ISNULL(NULLIF(LTRIM(RTRIM(t.Barrio)), ''), t.CodigoTerritorio) AS Barrio
INTO #TerritoriosSim
FROM dbo.Territorio t
WHERE t.Tienda = 'ADN'
  AND t.Ciudad = 'PEDERNALES'
  AND ISNULL(t.Activo, 1) = 1;

IF NOT EXISTS (SELECT 1 FROM #TerritoriosSim)
BEGIN
    RAISERROR('No existen territorios activos para ADN / PEDERNALES.', 16, 1);
    RETURN;
END;

SELECT ROW_NUMBER() OVER (ORDER BY Nombre) AS RowNum, Nombre
INTO #NombresBase
FROM
(
    SELECT DISTINCT Nombre
    FROM
    (
        VALUES
            ('Felipe'),
            ('Guillermo'),
            ('Geovanny'),
            ('Rene'),
            ('Williams'),
            ('Carlos'),
            ('Jimmy'),
            ('Mady'),
            ('Lilian'),
            ('Mell'),
            ('Lenin'),
            ('Paola'),
            ('Jose'),
            ('Julio'),
            ('Victor'),
            ('Luis'),
            ('Evelin'),
            ('Juana'),
            ('Dixon'),
            ('Brayan'),
            ('Julady'),
            ('Julian'),
            ('Diego'),
            ('Javier'),
            ('Jessica'),
            ('Patricia'),
            ('Omar'),
            ('Elio')
    ) q(Nombre)
) x;

SELECT ROW_NUMBER() OVER (ORDER BY Apellido) AS RowNum, Apellido
INTO #ApellidosBase
FROM
(
    SELECT DISTINCT Apellido
    FROM
    (
        VALUES
            ('Pardo'),
            ('Galarza'),
            ('Morales'),
            ('Moncayo'),
            ('Valencia'),
            ('Mendoza'),
            ('Zambrano'),
            ('Cedeno'),
            ('Mejia'),
            ('Intriago'),
            ('Cevallos'),
            ('Mosquera'),
            ('Ortiz'),
            ('Moreira'),
            ('Arcentales'),
            ('Viteri'),
            ('Espinoza'),
            ('Reyna'),
            ('Quinones'),
            ('Arroyo'),
            ('Chang'),
            ('Varga'),
            ('Alvarez'),
            ('Sabado'),
            ('Ponce'),
            ('Rosales'),
            ('Caimayo'),
            ('Toapanta'),
            ('Mero')
) q(Apellido)
) x;

DECLARE @TotalTerritorios INT = (SELECT COUNT(*) FROM #TerritoriosSim);
DECLARE @TotalNombres INT = (SELECT COUNT(*) FROM #NombresBase);
DECLARE @TotalApellidos INT = (SELECT COUNT(*) FROM #ApellidosBase);
DECLARE @TotalUsuarios INT = 34;

;WITH NumerosCiudadano AS
(
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1
    FROM NumerosCiudadano
    WHERE n < 700
),
CiudadanosSimulados AS
(
    SELECT
        n,
        'SIMC' + RIGHT('0000' + CAST(n AS VARCHAR(10)), 4) AS Codigo,
        ((n - 1) % @TotalTerritorios) + 1 AS TerritorioRowNum,
        ((n - 1) % @TotalNombres) + 1 AS NombreRowNum1,
        ((n + 7) % @TotalNombres) + 1 AS NombreRowNum2,
        ((n - 1) % @TotalApellidos) + 1 AS ApellidoRowNum1,
        ((n + 11) % @TotalApellidos) + 1 AS ApellidoRowNum2,
        '09' + RIGHT('00000000' + CAST(610000 + n AS VARCHAR(10)), 8) AS NumeroCelular,
        CASE WHEN n % 2 = 0 THEN 'femenino' ELSE 'masculino' END AS Genero,
        2 + (n % 5) AS MiembrosFamilia,
        CASE
            WHEN 1 + (n % 5) > 2 + (n % 5) THEN 2 + (n % 5)
            ELSE 1 + (n % 5)
        END AS MiembrosVotan,
        CASE WHEN n % 9 = 0 THEN 1 ELSE 0 END AS MiembrosDiscapacidad,
        CAST(-0.120000 + ((n % 200) * 0.000240) AS DECIMAL(18,10)) AS PosX,
        CAST(-80.080000 + ((n % 200) * 0.000210) AS DECIMAL(18,10)) AS PosY
    FROM NumerosCiudadano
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
    t.CodigoTerritorio,
    t.CodigoCenturia,
    c.Codigo,
    CASE
        WHEN c.n % 5 = 0 THEN n1.Nombre + ' ' + n2.Nombre
        ELSE n1.Nombre
    END AS Nombres,
    a1.Apellido + ' ' + a2.Apellido AS Apellidos,
    c.NumeroCelular,
    c.Genero,
    c.MiembrosFamilia,
    CASE WHEN c.MiembrosVotan > c.MiembrosFamilia THEN c.MiembrosFamilia ELSE c.MiembrosVotan END,
    c.MiembrosDiscapacidad,
    t.Parroquia,
    t.Barrio,
    'Sector ' + t.Barrio + ', referencia casa ' + CAST(c.n AS VARCHAR(10)),
    c.PosX,
    c.PosY,
    1,
    GETDATE(),
    @UsuarioSistema,
    @Oficina,
    @Estacion
FROM CiudadanosSimulados c
INNER JOIN #TerritoriosSim t
    ON t.RowNum = c.TerritorioRowNum
INNER JOIN #NombresBase n1
    ON n1.RowNum = c.NombreRowNum1
INNER JOIN #NombresBase n2
    ON n2.RowNum = c.NombreRowNum2
INNER JOIN #ApellidosBase a1
    ON a1.RowNum = c.ApellidoRowNum1
INNER JOIN #ApellidosBase a2
    ON a2.RowNum = c.ApellidoRowNum2
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Ciudadano x
    WHERE x.Tienda = @Tienda
      AND x.Ciudad = @Ciudad
      AND x.Codigo = c.Codigo
)
OPTION (MAXRECURSION 0);

;WITH CiudadanosBase AS
(
    SELECT
        ROW_NUMBER() OVER (ORDER BY c.IdCiudadano) AS RowNum,
        c.IdCiudadano,
        c.Codigo,
        c.Nombres,
        c.Apellidos,
        c.CodigoCenturia,
        c.CodigoTerritorio,
        c.Parroquia,
        c.Barrio,
        c.PosX,
        c.PosY
    FROM dbo.Ciudadano c
    WHERE c.Tienda = 'ADN'
      AND c.Ciudad = 'PEDERNALES'
      AND c.Codigo LIKE 'SIMC%'
),
PlanVisitas AS
(
    SELECT
        c.RowNum AS VisitSeed,
        c.IdCiudadano,
        c.Codigo,
        c.Nombres,
        c.Apellidos,
        c.CodigoCenturia,
        c.CodigoTerritorio,
        c.Parroquia,
        c.Barrio,
        c.PosX,
        c.PosY,
        1 AS NumeroVisitaCiudadano,
        DATEADD(DAY, -((c.RowNum * 2) % 210), CAST(GETDATE() AS DATE)) AS FechaVisita
    FROM CiudadanosBase c

    UNION ALL

    SELECT
        700 + c.RowNum AS VisitSeed,
        c.IdCiudadano,
        c.Codigo,
        c.Nombres,
        c.Apellidos,
        c.CodigoCenturia,
        c.CodigoTerritorio,
        c.Parroquia,
        c.Barrio,
        c.PosX,
        c.PosY,
        2 AS NumeroVisitaCiudadano,
        DATEADD(DAY, -(((c.RowNum * 2) % 210) + 10 + (c.RowNum % 45)), CAST(GETDATE() AS DATE)) AS FechaVisita
    FROM CiudadanosBase c
    WHERE c.RowNum <= 300
),
UsuariosBase AS
(
    SELECT *
    FROM
    (
        VALUES
            (1, 'bchang'),
            (2, 'cmendoza'),
            (3, 'despinoza'),
            (4, 'dsabado'),
            (5, 'dwjimenez@gmail.com'),
            (6, 'dwjimenez@hotmail.com'),
            (7, 'ereyna'),
            (8, 'evalencia'),
            (9, 'fpardo'),
            (10, 'ggalarza'),
            (11, 'gmorales'),
            (12, 'jalvarez'),
            (13, 'jarcentales'),
            (14, 'jarroyo'),
            (15, 'jcedeno'),
            (16, 'jmoreira'),
            (17, 'jponce'),
            (18, 'jquinones'),
            (19, 'jrosales'),
            (20, 'jvarga'),
            (21, 'jviteri'),
            (22, 'jzambrano'),
            (23, 'lcevallos'),
            (24, 'lmejia'),
            (25, 'lmoreira'),
            (26, 'lzambrano'),
            (27, 'mcedeno'),
            (28, 'mintriago'),
            (29, 'pcaimayo'),
            (30, 'pmosquera'),
            (31, 'portiz'),
            (32, 'rmoncayo'),
            (33, 'vespinoza'),
            (34, 'wvalencia')
    ) q(RowNum, CodigoUsuario)
),
VisitasConUsuario AS
(
    SELECT
        p.*,
        u.CodigoUsuario
    FROM PlanVisitas p
    INNER JOIN UsuariosBase u
        ON u.RowNum = (((p.VisitSeed - 1) % @TotalUsuarios) + 1)
)
INSERT INTO dbo.Visita
(
    IdCiudadano, Tienda, Ciudad, CodigoUsuario, CodigoCenturia, CodigoTerritorio,
    FechaVisita, ProblemaInterno, ProblemaFamiliar, TemaInteresReal, ReferidoNombres, ReferidoTelefono,
    NotaEncuestador, PosX, PosY, EstadoSync, Activo,
    FechaCreacion, UsuarioCreacion, OficinaCreacion, EstacionCreacion
)
SELECT
    p.IdCiudadano,
    @Tienda,
    @Ciudad,
    p.CodigoUsuario,
    p.CodigoCenturia,
    p.CodigoTerritorio,
    CAST(DATEADD(MINUTE, p.VisitSeed % 780, CAST(p.FechaVisita AS DATETIME)) AS DATETIME),
    CASE p.VisitSeed % 6
        WHEN 0 THEN 'Debilidad en coordinacion barrial.'
        WHEN 1 THEN 'Poca presencia organizativa en el sector.'
        WHEN 2 THEN 'Falta de seguimiento a lideres locales.'
        WHEN 3 THEN 'Estructura comunitaria dispersa.'
        WHEN 4 THEN 'Necesidad de brigadas de acompanamiento.'
        ELSE 'Baja articulacion territorial.'
    END,
    CASE p.VisitSeed % 6
        WHEN 0 THEN 'Preocupacion por seguridad.'
        WHEN 1 THEN 'Solicitud de apoyo en empleo.'
        WHEN 2 THEN 'Mal estado de vias.'
        WHEN 3 THEN 'Necesidad de atencion en salud.'
        WHEN 4 THEN 'Falta de servicios basicos.'
        ELSE 'Preocupacion por produccion local.'
    END,
    CASE p.VisitSeed % 6
        WHEN 0 THEN 'Seguridad'
        WHEN 1 THEN 'Empleo'
        WHEN 2 THEN 'Vialidad'
        WHEN 3 THEN 'Salud'
        WHEN 4 THEN 'Servicios basicos'
        ELSE 'Produccion'
    END,
    CASE
        WHEN p.VisitSeed % 8 = 0 THEN 'Felipe Pardo'
        WHEN p.VisitSeed % 11 = 0 THEN 'Paola Ortiz'
        ELSE NULL
    END,
    CASE
        WHEN p.VisitSeed % 8 = 0 THEN '0996108888'
        WHEN p.VisitSeed % 11 = 0 THEN '0996101111'
        ELSE NULL
    END,
    CASE
        WHEN p.NumeroVisitaCiudadano = 1 THEN 'Primera visita registrada a ' + p.Nombres + ' ' + p.Apellidos + '.'
        ELSE 'Segunda visita de seguimiento a ' + p.Nombres + ' ' + p.Apellidos + '.'
    END,
    p.PosX,
    p.PosY,
    'SINCRONIZADO',
    1,
    GETDATE(),
    @UsuarioSistema,
    @Oficina,
    @Estacion
FROM VisitasConUsuario p
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Visita v
    WHERE v.IdCiudadano = p.IdCiudadano
      AND CAST(v.FechaVisita AS DATE) = p.FechaVisita
);

;WITH VisitasSimuladas AS
(
    SELECT
        v.IdVisita,
        v.IdCiudadano,
        c.Codigo,
        c.Nombres,
        c.Apellidos,
        ROW_NUMBER() OVER (ORDER BY v.IdVisita) AS RowNum
    FROM dbo.Visita v
    INNER JOIN dbo.Ciudadano c
        ON c.IdCiudadano = v.IdCiudadano
    WHERE c.Tienda = 'ADN'
      AND c.Ciudad = 'PEDERNALES'
      AND c.Codigo LIKE 'SIMC%'
),
IntencionesBase AS
(
    SELECT
        v.IdVisita,
        'ALCALDE' AS CodigoDignidad,
        CASE v.RowNum % 8
            WHEN 0 THEN 'PATRICIA_SALTOS'
            WHEN 1 THEN 'DIEGO_CELORIO'
            WHEN 2 THEN 'SANTOS_CEDENO'
            WHEN 3 THEN 'ROSY_PUERTAS'
            WHEN 4 THEN 'DAVID_ZAMBRANO'
            WHEN 5 THEN 'EDUARDO_CHICA'
            WHEN 6 THEN 'ALC_INDECISO'
            ELSE 'ALC_NO_RESPONDE'
        END AS CodigoIntencionVotoOpcion,
        'Registro simulado de alcalde para ' + v.Nombres + ' ' + v.Apellidos AS Observacion
    FROM VisitasSimuladas v

    UNION ALL

    SELECT
        v.IdVisita,
        'CONCEJAL',
        CASE v.RowNum % 6
            WHEN 0 THEN 'CON_NUESTRO'
            WHEN 1 THEN 'CON_COMP_A'
            WHEN 2 THEN 'CON_COMP_B'
            WHEN 3 THEN 'CON_INDECISO'
            WHEN 4 THEN 'CON_NO_VOTA'
            ELSE 'CON_NO_RESPONDE'
        END,
        'Registro simulado de concejal para ' + v.Nombres + ' ' + v.Apellidos
    FROM VisitasSimuladas v

    UNION ALL

    SELECT
        v.IdVisita,
        'VOCALES',
        CASE v.RowNum % 6
            WHEN 0 THEN 'VOC_NUESTRO'
            WHEN 1 THEN 'VOC_COMP_A'
            WHEN 2 THEN 'VOC_COMP_B'
            WHEN 3 THEN 'VOC_INDECISO'
            WHEN 4 THEN 'VOC_NO_VOTA'
            ELSE 'VOC_NO_RESPONDE'
        END,
        'Registro simulado de vocales para ' + v.Nombres + ' ' + v.Apellidos
    FROM VisitasSimuladas v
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
FROM IntencionesBase i
WHERE EXISTS
(
    SELECT 1
    FROM dbo.IntencionVotoOpcion o
    WHERE o.CodigoIntencionVotoOpcion = i.CodigoIntencionVotoOpcion
)
AND NOT EXISTS
(
    SELECT 1
    FROM dbo.VisitaIntencionVoto x
    WHERE x.IdVisita = i.IdVisita
      AND x.CodigoDignidad = i.CodigoDignidad
);

PRINT 'Carga masiva realista completada: 700 ciudadanos simulados y hasta 1000 visitas.';
GO

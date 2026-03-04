create database Games; /*1CREACION DEL DATABASE*/


/*********************************************************************************************************************/


Use Games;  /*2USO  DEL DATABASE*/

/*********************************************************************************************************************/

 /*3 IMPORTAMOS LA INFORMACION*/


 /*********************************************************************************************************************/

 /*4RENOMBRAMOS LAS COLUMNOSN A NUESTRO IDIOMA ANTIVO*/


EXEC sp_rename 'TablaGeneral.Rank', 'Ranking', 'COLUMN';
EXEC sp_rename 'TablaGeneral.Name', 'Nombre', 'COLUMN';
EXEC sp_rename 'TablaGeneral.Platform', 'Plataforma', 'COLUMN';
EXEC sp_rename 'TablaGeneral.Year', 'Anio', 'COLUMN';
EXEC sp_rename 'TablaGeneral.Genre', 'Genero', 'COLUMN';
EXEC sp_rename 'TablaGeneral.Publisher', 'Empresa', 'COLUMN';
EXEC sp_rename 'TablaGeneral.NA_Sales', 'Ventas_NorteAmerica', 'COLUMN';
EXEC sp_rename 'TablaGeneral.EU_Sales', 'Ventas_Europa', 'COLUMN';
EXEC sp_rename 'TablaGeneral.JP_Sales', 'Ventas_Japon', 'COLUMN';
EXEC sp_rename 'TablaGeneral.Other_Sales', 'Ventas_Otros', 'COLUMN';
EXEC sp_rename 'TablaGeneral.Global_Sales', 'Ventas_Global', 'COLUMN';


/*********************************************************************************************************************/

/*5 REVISAMOS INFORMACION*/

SELECT TOP (1000) [Ranking]
      ,[Nombre]
      ,[Plataforma]
      ,[Anio]
      ,[Genero]
      ,[Empresa]
      ,[Ventas_NorteAmerica]
      ,[Ventas_Europa]
      ,[Ventas_Japon]
      ,[Ventas_Otros]
      ,[Ventas_Global]
  FROM [Games].[dbo].[TablaGeneral]
/*********************************************************************************************************************/

/*5 QUITAMOS LOS N/A EN NULL*/
UPDATE TablaGeneral
SET Anio = NULL
WHERE Anio = 'N/A';

/*5.1 CONVERTIMOS EN INT*/
ALTER TABLE TablaGeneral
ALTER COLUMN Anio INT;


/*5.2 ORDENAMOS POR DECADAS Y CANTIDAD DE JUEGOS PARA CONFIRMAR*/

SELECT 
    (Anio / 10) * 10 AS Decada, 
    COUNT(*) AS Cantidad_Juegos,
    SUM(Ventas_Global) AS Ventas_Totales
FROM TablaGeneral
WHERE Anio IS NOT NULL
GROUP BY (Anio / 10) * 10
ORDER BY Decada DESC;


/*********************************************************************************************************************/

/*6 NORMALIZAMOS: creacion de tabla empresas con ID,  e insertamos valores*/

CREATE TABLE Empresas (
    EmpresaID INT IDENTITY(1,1) PRIMARY KEY,
    NombreEmpresa NVARCHAR(100) UNIQUE
);


INSERT INTO Empresas (NombreEmpresa)
SELECT DISTINCT Empresa 
FROM TablaGeneral 
WHERE Empresa IS NOT NULL;


UPDATE tg /*ALIAS*/
SET tg.EmpresaID = e.EmpresaID
FROM TablaGeneral tg
JOIN Empresas e ON tg.Empresa = e.NombreEmpresa;

ALTER TABLE TablaGeneral ADD EmpresaID INT;


SELECT TOP 10 Nombre, Empresa, EmpresaID FROM TablaGeneral; /*CORROBORAMOS*/

/*********************************************************************************************************************/

/*6 NORMALIZAMOS: creacion de tabla Generos con ID,  e insertamos valores*/


CREATE TABLE Generos (
    GeneroID INT IDENTITY(1,1) PRIMARY KEY,
    NombreGenero NVARCHAR(50) UNIQUE
);


INSERT INTO Generos (NombreGenero)
SELECT DISTINCT Genero 
FROM TablaGeneral 
WHERE Genero IS NOT NULL;


ALTER TABLE TablaGeneral ADD GeneroID INT;


UPDATE tg
SET tg.GeneroID = g.GeneroID
FROM TablaGeneral tg
JOIN Generos g ON tg.Genero = g.NombreGenero;


/*CORROBORAMOS*/
SELECT TOP 20 
    Nombre, 
    Empresa, 
    EmpresaID, 
    Genero, 
    GeneroID
FROM TablaGeneral;


/*********************************************************************************************************************/

/*8 EVITAMOS QUE SE BORREN PK Y FK*/


ALTER TABLE TablaGeneral
ADD CONSTRAINT FK_Empresa
FOREIGN KEY (EmpresaID) REFERENCES Empresas(EmpresaID);


ALTER TABLE TablaGeneral
ADD CONSTRAINT FK_Genero
FOREIGN KEY (GeneroID) REFERENCES Generos(GeneroID);


ALTER TABLE TablaGeneral DROP COLUMN Empresa;
ALTER TABLE TablaGeneral DROP COLUMN Genero;



/*********************************************************************************************************************/

/*9 ANALISIS*/

/*¿Cuál es el Género más exitoso de la historia?*/
SELECT 
    g.NombreGenero, 
    SUM(t.Ventas_Global) AS Ventas_Totales
FROM TablaGeneral t
JOIN Generos g ON t.GeneroID = g.GeneroID
GROUP BY g.NombreGenero
ORDER BY Ventas_Totales DESC;

/*El "Market Share" por Región*/
SELECT 
    e.NombreEmpresa, 
    SUM(t.Ventas_Japon) AS Total_Japon,
    SUM(t.Ventas_NorteAmerica) AS Total_USA
FROM TablaGeneral t
JOIN Empresas e ON t.EmpresaID = e.EmpresaID
GROUP BY e.NombreEmpresa
ORDER BY Total_Japon DESC;


/*Subquery hits de la media*/

SELECT Nombre, Ventas_Global
FROM TablaGeneral
WHERE Ventas_Global > (
    SELECT AVG(Ventas_Global) 
    FROM TablaGeneral
);



SELECT 
    Nombre, 
    Ventas_Global,
    (SELECT SUM(Ventas_Global) FROM TablaGeneral) AS Ventas_Totales_Mundiales,
    (Ventas_Global / (SELECT SUM(Ventas_Global) FROM TablaGeneral)) * 100 AS Porcentaje_Del_Total
FROM TablaGeneral
WHERE Ventas_Global > 10; 


/*9 ANALISIS POR CTE*/


/*CTE: Juegos más vendidos (Top 10 Global)*/
WITH TopJuegos AS (
    SELECT 
        Ranking, 
        Nombre, 
        Ventas_Global
    FROM TablaGeneral
)

SELECT * FROM TopJuegos
ORDER BY Ventas_Global DESC;


/*CTE: El juego más vendido POR CADA EMPRESA*/
WITH VentasPorEmpresa AS (
    SELECT 
        e.NombreEmpresa,
        t.Nombre AS Juego,
        t.Ventas_Global,
        
        ROW_NUMBER() OVER(PARTITION BY e.NombreEmpresa ORDER BY t.Ventas_Global DESC) AS Posicion
    FROM TablaGeneral t
    JOIN Empresas e ON t.EmpresaID = e.EmpresaID
)


/*CTE: los 5 mejores de cada empresa*/
SELECT 
    NombreEmpresa, 
    Juego, 
    Ventas_Global
FROM VentasPorEmpresa
WHERE Posicion = 1
ORDER BY Ventas_Global DESC;


WITH RankingVentas AS (
    SELECT 
        e.NombreEmpresa,
        t.Nombre AS Videojuego,
        t.Ventas_Global,
        -- Agregamos corchetes a [Top] para que no choque con la palabra reservada
        ROW_NUMBER() OVER(PARTITION BY e.NombreEmpresa ORDER BY t.Ventas_Global DESC) AS [Top]
    FROM TablaGeneral t
    JOIN Empresas e ON t.EmpresaID = e.EmpresaID
)
-- Filtramos usando los corchetes también
SELECT 
    NombreEmpresa, 
    [Top], 
    Videojuego, 
    Ventas_Global
FROM RankingVentas
WHERE [Top] <= 5
ORDER BY NombreEmpresa ASC, [Top] ASC;
Análisis y Normalización de Ventas de Videojuegos 
Este proyecto demuestra la transformación de un dataset plano (archivo CSV con +16,000 registros) en una Base de Datos Relacional optimizada mediante SQL Server. Como sociólogo en transición al Análisis de Sistemas, mi enfoque se centró en la integridad estructural y la extracción de insights de negocio.

Habilidades Técnicas Aplicadas
Limpieza de Datos (ETL): Gestión de valores nulos (N/A), renombrado de columnas a español y estandarización de tipos de datos.

Normalización (Esquema Estrella): Descomposición de tablas planas en un modelo relacional con tablas de dimensiones (Empresas, Generos) y tablas de hechos (TablaGeneral).

Integridad Referencial: Implementación de claves primarias (PK) e identidad (IDENTITY), y claves foráneas (FK) con restricciones de integridad.

Consultas Avanzadas: Uso de CTEs (Common Table Expressions), Subqueries y funciones de ventana (ROW_NUMBER con PARTITION BY).

Análisis Destacados
Ranking por Empresa: Identificación del Top 5 de títulos más vendidos para cada desarrolladora.

Market Share Regional: Comparativa de desempeño de ventas entre Japón y Norteamérica.

Análisis de Éxitos: Filtrado de títulos que superan el promedio global de ventas.

Estructura del Script
El script sigue un orden lógico de ingeniería de datos:

Creación de DB y Limpieza.

Normalización y vinculación de IDs.

Aplicación de restricciones de seguridad (FK).

Bloque de Análisis de Negocio.
Dataset: Los datos utilizados en este proyecto provienen de Kaggle: https://www.kaggle.com/datasets/ricardoguzmanalfaro/videojuegosdata

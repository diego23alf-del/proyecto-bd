-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 03_consultas.sql  (consultas DML)
--
--  Cómo correrlo en Workbench: pon el cursor dentro de una consulta y
--  presiona Ctrl + Enter para ejecutar solo esa. Si corres todo el
--  archivo de golpe, Workbench solo te muestra el resultado de la última.
-- =====================================================================

USE renta_vehiculos;


-- =====================================================================
--  1. SELECT con WHERE
-- =====================================================================

-- 1.1  Comparación + lógicos (AND, NOT) + conjunto (IN)
--      Autos disponibles de las categorías compacto, sedán y SUV compacta
--      que no tengan demasiados kilómetros.
--      (la app lo usa en la pantalla de "nueva renta")
SELECT id_vehiculo, placas, marca, modelo, anio, kilometraje
FROM vehiculo
WHERE estado = 'disponible'
  AND id_categoria IN (2, 3, 4)
  AND NOT (kilometraje > 30000);

-- 1.2  BETWEEN + OR
--      Rentas del verano (junio a agosto) o que hayan sido canceladas.
SELECT id_contrato, fecha_inicio, fecha_fin_prevista, total, estado
FROM contrato
WHERE fecha_inicio BETWEEN '2026-06-01' AND '2026-08-31'
   OR estado = 'cancelado';

-- 1.3  LIKE + comparación
--      Clientes cuyo apellido empieza con R, nacidos después de 1990.
--      (buscador de clientes)
SELECT id_cliente, nombre, apellido_paterno, fecha_nacimiento, email
FROM cliente
WHERE apellido_paterno LIKE 'R%'
  AND fecha_nacimiento >= '1990-01-01';

-- 1.4  LIKE con comodines a los lados, operador distinto de (<>) y NOT IN
--      Vehículos 2023 o más nuevos, que no sean Toyota ni Ford y cuyo
--      modelo lleve una letra C.
SELECT placas, marca, modelo, anio
FROM vehiculo
WHERE anio >= 2023
  AND marca <> 'Toyota'
  AND marca NOT IN ('Ford')
  AND modelo LIKE '%C%';

-- 1.5  Licencias vencidas o que vencen en los próximos 60 días
--      (sirve para avisar al personal antes de rentarle a alguien)
SELECT cl.id_cliente,
       CONCAT_WS(' ', cl.nombre, cl.apellido_paterno, cl.apellido_materno) AS cliente,
       li.numero, li.fecha_vencimiento
FROM licencia li
INNER JOIN cliente cl ON cl.id_cliente = li.id_cliente
WHERE li.fecha_vencimiento <= DATE_ADD(CURDATE(), INTERVAL 60 DAY);


-- =====================================================================
--  2. SELECT con ORDER BY y LIMIT
-- =====================================================================

-- 2.1  Top 5 de autos con más kilometraje (descendente)
SELECT placas, marca, modelo, kilometraje
FROM vehiculo
ORDER BY kilometraje DESC
LIMIT 5;

-- 2.2  Categorías de la más barata a la más cara (ascendente)
SELECT nombre, tarifa_diaria
FROM categoria
ORDER BY tarifa_diaria ASC;

-- 2.3  Paginación: clientes ordenados por apellido, de 5 en 5
--      Página 1:
SELECT id_cliente, apellido_paterno, nombre, ciudad
FROM cliente
ORDER BY apellido_paterno ASC, nombre ASC
LIMIT 5 OFFSET 0;
--      Página 2:
SELECT id_cliente, apellido_paterno, nombre, ciudad
FROM cliente
ORDER BY apellido_paterno ASC, nombre ASC
LIMIT 5 OFFSET 5;


-- =====================================================================
--  3. GROUP BY y HAVING (reportes)
-- =====================================================================

-- 3.1  Rentas e ingresos por mes (sin contar las canceladas)
SELECT MONTH(fecha_inicio) AS mes,
       COUNT(*)            AS rentas,
       SUM(total)          AS ingresos
FROM contrato
WHERE estado <> 'cancelado'
GROUP BY MONTH(fecha_inicio)
ORDER BY mes;

-- 3.2  Clientes que han rentado 2 veces o más (GROUP BY + HAVING)
SELECT cl.id_cliente,
       CONCAT_WS(' ', cl.nombre, cl.apellido_paterno) AS cliente,
       COUNT(*)      AS rentas,
       SUM(c.total)  AS gastado
FROM cliente cl
INNER JOIN contrato c ON c.id_cliente = cl.id_cliente
WHERE c.estado <> 'cancelado'
GROUP BY cl.id_cliente, cl.nombre, cl.apellido_paterno
HAVING COUNT(*) >= 2
ORDER BY gastado DESC;

-- 3.3  Categorías cuyo ingreso total pasa de 10,000 pesos
SELECT ca.nombre AS categoria,
       COUNT(c.id_contrato) AS rentas,
       SUM(c.total)         AS ingresos
FROM categoria ca
INNER JOIN vehiculo v ON v.id_categoria = ca.id_categoria
INNER JOIN contrato c ON c.id_vehiculo = v.id_vehiculo
WHERE c.estado <> 'cancelado'
GROUP BY ca.id_categoria, ca.nombre
HAVING SUM(c.total) > 10000
ORDER BY ingresos DESC;


-- =====================================================================
--  4. Funciones de agregación (COUNT, SUM, AVG, MAX, MIN)
-- =====================================================================

-- 4.1  Resumen general de las rentas ya cerradas
--      (la app lo muestra en el panel de inicio)
SELECT COUNT(*)           AS rentas_cerradas,
       SUM(total)         AS ingresos_totales,
       ROUND(AVG(total), 2) AS renta_promedio,
       MAX(total)         AS renta_mas_cara,
       MIN(total)         AS renta_mas_barata
FROM contrato
WHERE estado = 'cerrado';

-- 4.2  Cuántos vehículos hay en cada estado
SELECT estado, COUNT(*) AS vehiculos
FROM vehiculo
GROUP BY estado;


-- =====================================================================
--  5. JOINs  (INNER, LEFT y RIGHT)
-- =====================================================================

-- 5.1  INNER JOIN de 5 tablas
--      Listado completo de rentas: quién, qué auto, de qué categoría y
--      qué empleado la atendió.
SELECT c.id_contrato,
       CONCAT_WS(' ', cl.nombre, cl.apellido_paterno)  AS cliente,
       CONCAT(v.marca, ' ', v.modelo)                  AS vehiculo,
       ca.nombre                                       AS categoria,
       CONCAT_WS(' ', e.nombre, e.apellido_paterno)    AS atendio,
       c.fecha_inicio, c.fecha_fin_prevista, c.total, c.estado
FROM contrato c
INNER JOIN cliente   cl ON cl.id_cliente   = c.id_cliente
INNER JOIN vehiculo  v  ON v.id_vehiculo   = c.id_vehiculo
INNER JOIN categoria ca ON ca.id_categoria = v.id_categoria
INNER JOIN empleado  e  ON e.id_empleado   = c.id_empleado
ORDER BY c.fecha_inicio DESC;

-- 5.2  INNER JOIN a través de la tabla pivote (contrato -> seguro)
--      Qué seguros lleva cada contrato y cuánto se cobró por ellos.
SELECT c.id_contrato,
       CONCAT_WS(' ', cl.nombre, cl.apellido_paterno) AS cliente,
       s.nombre                                        AS seguro,
       cs.costo_diario_aplicado
FROM contrato c
INNER JOIN cliente         cl ON cl.id_cliente  = c.id_cliente
INNER JOIN contrato_seguro cs ON cs.id_contrato = c.id_contrato
INNER JOIN seguro          s  ON s.id_seguro    = cs.id_seguro
WHERE c.id_contrato IN (1, 5, 19)
ORDER BY c.id_contrato, s.nombre;

-- 5.3  LEFT JOIN (con 3 tablas)
--      Vehículos que NUNCA se han rentado: salen con el contrato en NULL.
SELECT v.id_vehiculo, v.placas, v.marca, v.modelo,
       ca.nombre AS categoria,
       c.id_contrato
FROM vehiculo v
INNER JOIN categoria ca ON ca.id_categoria = v.id_categoria
LEFT JOIN  contrato  c  ON c.id_vehiculo   = v.id_vehiculo
WHERE c.id_contrato IS NULL;

-- 5.4  LEFT JOIN: clientes y cuántas licencias/rentas tienen
--      (incluye a quien no tiene licencia o no ha rentado)
SELECT cl.id_cliente,
       CONCAT_WS(' ', cl.nombre, cl.apellido_paterno) AS cliente,
       li.numero AS licencia,
       COUNT(c.id_contrato) AS rentas
FROM cliente cl
LEFT JOIN licencia li ON li.id_cliente = cl.id_cliente
LEFT JOIN contrato c  ON c.id_cliente  = cl.id_cliente
GROUP BY cl.id_cliente, cl.nombre, cl.apellido_paterno, li.numero
ORDER BY rentas ASC, cl.id_cliente;

-- 5.5  RIGHT JOIN
--      Todas las sucursales con su número de empleados, aunque no tengan
--      ninguno (Sahuayo sale con 0).
SELECT s.nombre AS sucursal,
       COUNT(e.id_empleado) AS empleados
FROM empleado e
RIGHT JOIN sucursal s ON s.id_sucursal = e.id_sucursal
GROUP BY s.id_sucursal, s.nombre
ORDER BY empleados ASC, s.nombre;

-- 5.6  RIGHT JOIN
--      Seguros que nadie ha contratado nunca.
SELECT s.id_seguro, s.nombre, s.costo_diario
FROM contrato_seguro cs
RIGHT JOIN seguro s ON s.id_seguro = cs.id_seguro
WHERE cs.id_contrato IS NULL;


-- =====================================================================
--  6. Subconsultas
-- =====================================================================

-- 6.1  NO correlacionada (se evalúa una sola vez)
--      Vehículos cuya categoría cobra más que el promedio de tarifas.
SELECT v.placas, v.marca, v.modelo, ca.nombre AS categoria, ca.tarifa_diaria
FROM vehiculo v
INNER JOIN categoria ca ON ca.id_categoria = v.id_categoria
WHERE ca.tarifa_diaria > (SELECT AVG(tarifa_diaria) FROM categoria)
ORDER BY ca.tarifa_diaria DESC;

-- 6.2  NO correlacionada en el WHERE con IN
--      Clientes que han tenido alguna renta de más de 8,000 pesos.
SELECT id_cliente, nombre, apellido_paterno, ciudad
FROM cliente
WHERE id_cliente IN (SELECT id_cliente FROM contrato WHERE total > 8000);

-- 6.3  NO correlacionada en el FROM (tabla derivada)
--      Ingreso por sucursal de los vehículos, usando una tabla temporal
--      calculada en la misma consulta.
SELECT s.nombre AS sucursal, t.ingresos
FROM sucursal s
INNER JOIN (
    SELECT v.id_sucursal, SUM(c.total) AS ingresos
    FROM vehiculo v
    INNER JOIN contrato c ON c.id_vehiculo = v.id_vehiculo
    WHERE c.estado <> 'cancelado'
    GROUP BY v.id_sucursal
) AS t ON t.id_sucursal = s.id_sucursal
ORDER BY t.ingresos DESC;

-- 6.4  CORRELACIONADA (se evalúa una vez por cada fila de afuera)
--      Rentas cuyo total es mayor al promedio de las rentas de su misma
--      categoría de vehículo.
SELECT c.id_contrato, v.marca, v.modelo, ca.nombre AS categoria, c.total
FROM contrato c
INNER JOIN vehiculo  v  ON v.id_vehiculo   = c.id_vehiculo
INNER JOIN categoria ca ON ca.id_categoria = v.id_categoria
WHERE c.estado = 'cerrado'
  AND c.total > (
        SELECT AVG(c2.total)
        FROM contrato c2
        INNER JOIN vehiculo v2 ON v2.id_vehiculo = c2.id_vehiculo
        WHERE v2.id_categoria = v.id_categoria
          AND c2.estado = 'cerrado'
      )
ORDER BY ca.nombre, c.total DESC;

-- 6.5  CORRELACIONADA con EXISTS
--      Clientes que tienen una renta activa en este momento.
SELECT cl.id_cliente,
       CONCAT_WS(' ', cl.nombre, cl.apellido_paterno) AS cliente
FROM cliente cl
WHERE EXISTS (
    SELECT 1
    FROM contrato c
    WHERE c.id_cliente = cl.id_cliente
      AND c.estado = 'activo'
);

-- 6.6  CORRELACIONADA con NOT EXISTS
--      Clientes que todavía no han rentado nada.
SELECT cl.id_cliente,
       CONCAT_WS(' ', cl.nombre, cl.apellido_paterno) AS cliente,
       cl.email
FROM cliente cl
WHERE NOT EXISTS (
    SELECT 1
    FROM contrato c
    WHERE c.id_cliente = cl.id_cliente
);


-- =====================================================================
--  7. UPDATE con condición específica
-- =====================================================================

-- 7.1  Mandar a mantenimiento un vehículo en particular, solo si está
--      disponible (no se toca ninguna otra fila).
--      Antes:
SELECT id_vehiculo, placas, estado FROM vehiculo WHERE placas = 'FRG-239-M';

UPDATE vehiculo
SET estado = 'mantenimiento'
WHERE placas = 'FRG-239-M'
  AND estado = 'disponible';

--      Después:
SELECT id_vehiculo, placas, estado FROM vehiculo WHERE placas = 'FRG-239-M';

--      Lo regresamos a como estaba:
UPDATE vehiculo
SET estado = 'disponible'
WHERE placas = 'FRG-239-M'
  AND estado = 'mantenimiento';


-- =====================================================================
--  8. DELETE con condición específica, verificando antes que exista
-- =====================================================================

-- Para no borrar datos reales, creamos un cliente de prueba con un
-- teléfono y luego lo eliminamos.
INSERT INTO cliente (nombre, apellido_paterno, fecha_nacimiento, email, calle, numero, colonia, ciudad, codigo_postal)
VALUES ('Prueba', 'Borrar', '2000-01-01', 'prueba.borrar@correo.com', 'Calle Falsa', '123', 'Centro', 'Morelia', '58000');

INSERT INTO cliente_telefono (telefono, tipo, id_cliente)
SELECT '443-000-0000', 'celular', id_cliente
FROM cliente
WHERE email = 'prueba.borrar@correo.com';

-- 8.1  Verificamos que exista y que no tenga contratos
--      (si el resultado es 1 en "existe" y 0 en "contratos", se puede borrar)
SELECT COUNT(*) AS existe,
       (SELECT COUNT(*)
        FROM contrato c
        INNER JOIN cliente x ON x.id_cliente = c.id_cliente
        WHERE x.email = 'prueba.borrar@correo.com') AS contratos
FROM cliente
WHERE email = 'prueba.borrar@correo.com';

-- 8.2  Ahora sí, el DELETE con su condición
DELETE FROM cliente
WHERE email = 'prueba.borrar@correo.com';

-- 8.3  Comprobamos que el teléfono también desapareció (ON DELETE CASCADE)
SELECT COUNT(*) AS telefonos_que_quedaron
FROM cliente_telefono
WHERE telefono = '443-000-0000';

-- 8.4  Y esto es lo que pasa con un cliente que SÍ tiene contratos
--      (ON DELETE RESTRICT). Quita los guiones de abajo para probarlo:
--      el motor responde con el error 1451 y no borra nada.
-- DELETE FROM cliente WHERE id_cliente = 1;

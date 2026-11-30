-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 09_indices_explain.sql
--
--  Para cada índice que creamos en 01_ddl.sql se muestra:
--    - la consulta de la aplicación que lo aprovecha
--    - un EXPLAIN normal (MySQL puede elegir el índice)
--    - un EXPLAIN con IGNORE INDEX (como si el índice no existiera)
--
--  En las columnas del resultado del EXPLAIN fíjate en:
--    possible_keys -> índices que MySQL podría usar
--    key           -> el que realmente usó (NULL = ninguno)
--    type          -> "ALL" es recorrer toda la tabla; "ref" o "range" es usar índice
--    rows          -> cuántas filas calcula que tiene que revisar
--
--  Ojo: con tan pocos datos (decenas de filas) a veces MySQL decide que
--  recorrer la tabla completa sale igual de barato y no usa el índice
--  aunque exista. Por eso también se incluye la versión con FORCE INDEX,
--  que obliga a usarlo para que se vea cómo lo aprovecharía cuando la
--  tabla crezca a miles de filas.
-- =====================================================================

USE renta_vehiculos;

-- Para ver qué índices tiene cada tabla
SHOW INDEX FROM vehiculo;
SHOW INDEX FROM contrato;
SHOW INDEX FROM cliente;
SHOW INDEX FROM pago;
SHOW INDEX FROM bitacora_auditoria;


-- =====================================================================
--  1. idx_vehiculo_estado_categoria  (compuesto: estado, id_categoria)
--  Consulta: autos disponibles de una categoría (pantalla Nueva renta)
-- =====================================================================
EXPLAIN SELECT id_vehiculo, placas, marca, modelo
FROM vehiculo
WHERE estado = 'disponible' AND id_categoria = 2;

EXPLAIN SELECT id_vehiculo, placas, marca, modelo
FROM vehiculo FORCE INDEX (idx_vehiculo_estado_categoria)
WHERE estado = 'disponible' AND id_categoria = 2;

EXPLAIN SELECT id_vehiculo, placas, marca, modelo
FROM vehiculo IGNORE INDEX (idx_vehiculo_estado_categoria)
WHERE estado = 'disponible' AND id_categoria = 2;


-- =====================================================================
--  2. idx_contrato_fechas  (compuesto: fecha_inicio, fecha_fin_prevista)
--  Consulta: rentas dentro de un rango de fechas, ordenadas (reportes)
-- =====================================================================
EXPLAIN SELECT id_contrato, fecha_inicio, fecha_fin_prevista, total
FROM contrato
WHERE fecha_inicio BETWEEN '2026-06-01' AND '2026-08-31'
ORDER BY fecha_inicio;

EXPLAIN SELECT id_contrato, fecha_inicio, fecha_fin_prevista, total
FROM contrato FORCE INDEX (idx_contrato_fechas)
WHERE fecha_inicio BETWEEN '2026-06-01' AND '2026-08-31'
ORDER BY fecha_inicio;

EXPLAIN SELECT id_contrato, fecha_inicio, fecha_fin_prevista, total
FROM contrato IGNORE INDEX (idx_contrato_fechas)
WHERE fecha_inicio BETWEEN '2026-06-01' AND '2026-08-31'
ORDER BY fecha_inicio;


-- =====================================================================
--  3. idx_cliente_apellidos  (compuesto: apellido_paterno, apellido_materno)
--  Consulta: buscador de clientes por apellido, ya ordenado
-- =====================================================================
EXPLAIN SELECT id_cliente, nombre, apellido_paterno, apellido_materno
FROM cliente
WHERE apellido_paterno LIKE 'R%'
ORDER BY apellido_paterno, apellido_materno;

EXPLAIN SELECT id_cliente, nombre, apellido_paterno, apellido_materno
FROM cliente FORCE INDEX (idx_cliente_apellidos)
WHERE apellido_paterno LIKE 'R%'
ORDER BY apellido_paterno, apellido_materno;

EXPLAIN SELECT id_cliente, nombre, apellido_paterno, apellido_materno
FROM cliente IGNORE INDEX (idx_cliente_apellidos)
WHERE apellido_paterno LIKE 'R%'
ORDER BY apellido_paterno, apellido_materno;


-- =====================================================================
--  4. idx_pago_fecha  (simple: fecha)
--  Consulta: lo cobrado en un mes (reporte de ingresos)
-- =====================================================================
EXPLAIN SELECT SUM(monto)
FROM pago
WHERE fecha BETWEEN '2026-11-01 00:00:00' AND '2026-11-30 23:59:59';

EXPLAIN SELECT SUM(monto)
FROM pago FORCE INDEX (idx_pago_fecha)
WHERE fecha BETWEEN '2026-11-01 00:00:00' AND '2026-11-30 23:59:59';

EXPLAIN SELECT SUM(monto)
FROM pago IGNORE INDEX (idx_pago_fecha)
WHERE fecha BETWEEN '2026-11-01 00:00:00' AND '2026-11-30 23:59:59';


-- =====================================================================
--  5. idx_bitacora_tabla_registro  (compuesto: tabla_afectada, id_registro)
--  Consulta: historial de cambios de un registro en particular
-- =====================================================================
EXPLAIN SELECT id_bitacora, campo_modificado, valor_anterior, valor_nuevo, usuario, fecha_hora
FROM bitacora_auditoria
WHERE tabla_afectada = 'contrato' AND id_registro = 19
ORDER BY fecha_hora;

EXPLAIN SELECT id_bitacora, campo_modificado, valor_anterior, valor_nuevo, usuario, fecha_hora
FROM bitacora_auditoria FORCE INDEX (idx_bitacora_tabla_registro)
WHERE tabla_afectada = 'contrato' AND id_registro = 19
ORDER BY fecha_hora;

EXPLAIN SELECT id_bitacora, campo_modificado, valor_anterior, valor_nuevo, usuario, fecha_hora
FROM bitacora_auditoria IGNORE INDEX (idx_bitacora_tabla_registro)
WHERE tabla_afectada = 'contrato' AND id_registro = 19
ORDER BY fecha_hora;

-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 05_pruebas_vistas_rutinas.sql
--
--  Pruebas de las vistas, funciones y procedimientos.
--  Se corre consulta por consulta (Ctrl + Enter), NO todo de golpe.
--  Las pruebas de la sección 4 crean y cierran un contrato de prueba,
--  así que modifican datos. Para dejar todo como al inicio basta con
--  volver a correr 01_ddl.sql, 02_seed.sql y 04_vistas_funciones_procedimientos.sql.
-- =====================================================================

USE renta_vehiculos;


-- =====================================================================
--  1. VISTAS
-- =====================================================================

-- Autos disponibles (pantalla "Nueva renta")
SELECT * FROM v_vehiculos_disponibles;

-- Rentas con nombres (listado de contratos)
SELECT * FROM v_contratos_detalle ORDER BY fecha_inicio DESC LIMIT 10;

-- Contratos que todavía tienen saldo pendiente (pantalla de pagos)
SELECT * FROM v_saldo_contratos WHERE saldo_pendiente > 0;

-- Ingresos por categoría (panel de inicio)
SELECT * FROM v_ingresos_por_categoria ORDER BY ingresos DESC;


-- =====================================================================
--  2. FUNCIONES
-- =====================================================================

-- Cada función sola
SELECT fn_nombre_completo('Daniela', 'Ortiz', NULL)           AS nombre_sin_materno,
       fn_nombre_completo('Laura', 'Méndez', 'Ríos')          AS nombre_con_materno,
       fn_edad('1990-04-12')                                  AS edad,
       fn_dias_renta('2026-02-14', '2026-02-18')              AS dias,
       fn_calcular_multa('2026-02-17', '2026-02-18', 750.00)  AS multa_1_dia,
       fn_calcular_multa('2026-02-17', '2026-02-17', 750.00)  AS multa_a_tiempo;

-- Funciones dentro de un SELECT y de un WHERE
-- (clientes entre 25 y 40 años)
SELECT id_cliente,
       fn_nombre_completo(nombre, apellido_paterno, apellido_materno) AS cliente,
       fn_edad(fecha_nacimiento) AS edad
FROM cliente
WHERE fn_edad(fecha_nacimiento) BETWEEN 25 AND 40
ORDER BY edad;

-- Rentas que se devolvieron tarde y cuánto fue la multa
SELECT id_contrato, fecha_fin_prevista, fecha_devolucion, tarifa_diaria,
       fn_calcular_multa(fecha_fin_prevista, fecha_devolucion, tarifa_diaria) AS multa
FROM contrato
WHERE fn_calcular_multa(fecha_fin_prevista, fecha_devolucion, tarifa_diaria) > 0;


-- =====================================================================
--  3. PROCEDIMIENTOS: reporte (devuelve tabla + valor OUT)
-- =====================================================================
CALL sp_reporte_ingresos('2026-01-01', '2026-12-31', @total_periodo);
SELECT @total_periodo AS total_del_periodo;

-- Con un rango inválido tiene que marcar error
-- CALL sp_reporte_ingresos('2026-12-31', '2026-01-01', @x);


-- =====================================================================
--  4. PROCEDIMIENTOS: flujo completo de una renta
--     (Cliente 1 renta el auto 4 con la asesora 5)
-- =====================================================================

-- 4.1  Crear el contrato (3 días desde hoy)
CALL sp_crear_contrato(1, 4, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 DAY), @id_contrato, @total_estimado);
SELECT @id_contrato AS contrato_nuevo, @total_estimado AS total_estimado;

-- El auto 4 debe haber pasado a "rentado"
SELECT id_vehiculo, placas, estado FROM vehiculo WHERE id_vehiculo = 4;

-- 4.2  Agregarle dos seguros
CALL sp_agregar_seguro(@id_contrato, 1);
CALL sp_agregar_seguro(@id_contrato, 2);

-- Total esperado: 3 días * (650 + 120 + 40) = 2,430
SELECT id_contrato, tarifa_diaria, total, estado FROM contrato WHERE id_contrato = @id_contrato;

-- 4.3  Devolverlo un día tarde (4 días de uso) con 13,000 km
CALL sp_cerrar_contrato(@id_contrato, DATE_ADD(CURDATE(), INTERVAL 4 DAY), 13000, @total_final, @multa);
SELECT @total_final AS total_final, @multa AS multa;
-- Esperado: 4 * (650 + 160) = 3,240 + multa de 325 = 3,565

-- El auto debe estar disponible otra vez con 13,000 km
SELECT id_vehiculo, placas, estado, kilometraje FROM vehiculo WHERE id_vehiculo = 4;


-- =====================================================================
--  5. PROCEDIMIENTOS: validaciones (cada una debe marcar su error)
--     Quita los guiones de una línea a la vez para probarla.
-- =====================================================================

-- Cliente sin licencia (cliente 13)
-- CALL sp_crear_contrato(13, 4, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 DAY), @a, @b);

-- Licencia vencida (cliente 12)
-- CALL sp_crear_contrato(12, 4, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 DAY), @a, @b);

-- Licencia que vence antes de terminar la renta (cliente 5, vence 15-dic-2026)
-- CALL sp_crear_contrato(5, 4, 5, CURDATE(), '2027-02-01', @a, @b);

-- Auto que ya está rentado (auto 6)
-- CALL sp_crear_contrato(1, 6, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 DAY), @a, @b);

-- Auto en mantenimiento (auto 12)
-- CALL sp_crear_contrato(1, 12, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 DAY), @a, @b);

-- Cerrar un contrato que ya estaba cerrado
-- CALL sp_cerrar_contrato(1, CURDATE(), 99999, @a, @b);

-- Seguro repetido en un contrato activo (el contrato 19 ya tiene el seguro 1)
-- CALL sp_agregar_seguro(19, 1);

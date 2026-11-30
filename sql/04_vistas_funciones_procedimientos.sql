-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 04_vistas_funciones_procedimientos.sql
--
--  Correr DESPUÉS de 01_ddl.sql y 02_seed.sql.
--  Se puede volver a correr las veces que haga falta: cada objeto se
--  borra antes de crearse.
-- =====================================================================

USE renta_vehiculos;


-- =====================================================================
--  PARTE A: FUNCIONES
--  (van primero porque las vistas y los procedimientos las usan)
-- =====================================================================

DROP FUNCTION IF EXISTS fn_nombre_completo;
DROP FUNCTION IF EXISTS fn_edad;
DROP FUNCTION IF EXISTS fn_dias_renta;
DROP FUNCTION IF EXISTS fn_calcular_multa;

DELIMITER $$

-- Junta nombre y apellidos en un solo texto. Si no hay apellido materno
-- no deja espacios de más.
CREATE FUNCTION fn_nombre_completo(
    p_nombre   VARCHAR(60),
    p_paterno  VARCHAR(60),
    p_materno  VARCHAR(60)
)
RETURNS VARCHAR(190)
DETERMINISTIC
BEGIN
    RETURN TRIM(CONCAT_WS(' ', p_nombre, p_paterno, p_materno));
END$$


-- Calcula la edad en años a partir de la fecha de nacimiento.
CREATE FUNCTION fn_edad(p_fecha_nacimiento DATE)
RETURNS INT
NO SQL
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, p_fecha_nacimiento, CURDATE());
END$$


-- Cuántos días se cobran de una renta. Mínimo 1, aunque se devuelva
-- el mismo día.
CREATE FUNCTION fn_dias_renta(p_inicio DATE, p_fin DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN GREATEST(DATEDIFF(p_fin, p_inicio), 1);
END$$


-- Multa por devolver tarde: 50% de la tarifa diaria por cada día de
-- retraso. Si se devuelve a tiempo (o todavía no se devuelve) es 0.
CREATE FUNCTION fn_calcular_multa(
    p_fecha_prevista    DATE,
    p_fecha_devolucion  DATE,
    p_tarifa            DECIMAL(10,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    DECLARE v_retraso INT;

    IF p_fecha_devolucion IS NULL THEN
        RETURN 0;
    END IF;

    SET v_retraso = DATEDIFF(p_fecha_devolucion, p_fecha_prevista);

    IF v_retraso <= 0 THEN
        RETURN 0;
    END IF;

    RETURN v_retraso * p_tarifa * 0.50;
END$$

DELIMITER ;


-- =====================================================================
--  PARTE B: VISTAS
-- =====================================================================

DROP VIEW IF EXISTS v_vehiculos_disponibles;
DROP VIEW IF EXISTS v_contratos_detalle;
DROP VIEW IF EXISTS v_saldo_contratos;
DROP VIEW IF EXISTS v_ingresos_por_categoria;

-- ---------------------------------------------------------------------
--  Vista 1: autos disponibles con su categoría, tarifa y sucursal.
--  Se usa en la pantalla de "Nueva renta" para elegir vehículo.
-- ---------------------------------------------------------------------
CREATE VIEW v_vehiculos_disponibles AS
SELECT v.id_vehiculo,
       v.placas,
       v.marca,
       v.modelo,
       v.anio,
       v.color,
       v.kilometraje,
       ca.id_categoria,
       ca.nombre         AS categoria,
       ca.tarifa_diaria,
       s.id_sucursal,
       s.nombre          AS sucursal,
       s.ciudad
FROM vehiculo v
INNER JOIN categoria ca ON ca.id_categoria = v.id_categoria
INNER JOIN sucursal  s  ON s.id_sucursal   = v.id_sucursal
WHERE v.estado = 'disponible';


-- ---------------------------------------------------------------------
--  Vista 2: el contrato "ya armado" con nombres en lugar de números.
--  Se usa en el listado de rentas de la aplicación.
-- ---------------------------------------------------------------------
CREATE VIEW v_contratos_detalle AS
SELECT c.id_contrato,
       c.id_cliente,
       fn_nombre_completo(cl.nombre, cl.apellido_paterno, cl.apellido_materno) AS cliente,
       CONCAT(v.marca, ' ', v.modelo)  AS vehiculo,
       v.placas,
       ca.nombre                       AS categoria,
       fn_nombre_completo(e.nombre, e.apellido_paterno, e.apellido_materno)    AS empleado,
       c.fecha_inicio,
       c.fecha_fin_prevista,
       c.fecha_devolucion,
       fn_dias_renta(c.fecha_inicio, COALESCE(c.fecha_devolucion, c.fecha_fin_prevista)) AS dias_renta,
       c.tarifa_diaria,
       c.total,
       c.estado
FROM contrato c
INNER JOIN cliente   cl ON cl.id_cliente   = c.id_cliente
INNER JOIN vehiculo  v  ON v.id_vehiculo   = c.id_vehiculo
INNER JOIN categoria ca ON ca.id_categoria = v.id_categoria
INNER JOIN empleado  e  ON e.id_empleado   = c.id_empleado;


-- ---------------------------------------------------------------------
--  Vista 3: cuánto se ha pagado de cada contrato y cuánto falta.
--  Se usa en la pantalla de pagos para ver saldos pendientes.
-- ---------------------------------------------------------------------
CREATE VIEW v_saldo_contratos AS
SELECT c.id_contrato,
       fn_nombre_completo(cl.nombre, cl.apellido_paterno, cl.apellido_materno) AS cliente,
       c.estado,
       c.total,
       COALESCE(SUM(p.monto), 0)             AS pagado,
       c.total - COALESCE(SUM(p.monto), 0)   AS saldo_pendiente
FROM contrato c
INNER JOIN cliente cl ON cl.id_cliente = c.id_cliente
LEFT JOIN  pago    p  ON p.id_contrato = c.id_contrato
GROUP BY c.id_contrato, cl.nombre, cl.apellido_paterno, cl.apellido_materno, c.estado, c.total;


-- ---------------------------------------------------------------------
--  Vista 4: ingresos por categoría de vehículo.
--  Se usa en el panel de inicio y en la pantalla de reportes.
--  (las categorías sin rentas salen con 0 gracias al LEFT JOIN)
-- ---------------------------------------------------------------------
CREATE VIEW v_ingresos_por_categoria AS
SELECT ca.id_categoria,
       ca.nombre                                   AS categoria,
       COUNT(c.id_contrato)                        AS rentas,
       COALESCE(SUM(c.total), 0)                   AS ingresos,
       ROUND(COALESCE(AVG(c.total), 0), 2)         AS promedio_por_renta
FROM categoria ca
LEFT JOIN vehiculo v ON v.id_categoria = ca.id_categoria
LEFT JOIN contrato c ON c.id_vehiculo  = v.id_vehiculo
                    AND c.estado <> 'cancelado'
GROUP BY ca.id_categoria, ca.nombre;


-- =====================================================================
--  PARTE C: PROCEDIMIENTOS ALMACENADOS
--
--  Ojo: ninguno abre su propia transacción (no tienen START TRANSACTION
--  ni COMMIT). Eso lo hace el backend, para poder juntar varios pasos
--  (crear contrato + seguros + pago) en una sola transacción y hacer
--  ROLLBACK de todo si algo falla.
--  Cuando una regla de negocio no se cumple, el procedimiento avisa con
--  SIGNAL y un mensaje claro que la app le muestra al usuario.
-- =====================================================================

DROP PROCEDURE IF EXISTS sp_crear_contrato;
DROP PROCEDURE IF EXISTS sp_agregar_seguro;
DROP PROCEDURE IF EXISTS sp_cerrar_contrato;
DROP PROCEDURE IF EXISTS sp_reporte_ingresos;

DELIMITER $$

-- ---------------------------------------------------------------------
--  sp_crear_contrato
--  Valida todo lo necesario para rentar, crea el contrato y marca el
--  vehículo como rentado.
--  Devuelve (OUT): el id del contrato nuevo y el total estimado.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_crear_contrato(
    IN  p_id_cliente      INT,
    IN  p_id_vehiculo     INT,
    IN  p_id_empleado     INT,
    IN  p_fecha_inicio    DATE,
    IN  p_fecha_fin       DATE,
    OUT p_id_contrato     INT,
    OUT p_total_estimado  DECIMAL(12,2)
)
BEGIN
    DECLARE v_fecha_nac        DATE;
    DECLARE v_venc_licencia    DATE;
    DECLARE v_estado_vehiculo  VARCHAR(15);
    DECLARE v_km               INT;
    DECLARE v_tarifa           DECIMAL(10,2);
    DECLARE v_dias             INT;

    -- 1. Las fechas tienen que tener sentido
    IF p_fecha_inicio IS NULL OR p_fecha_fin IS NULL OR p_fecha_fin < p_fecha_inicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Las fechas de la renta no son válidas.';
    END IF;

    IF p_fecha_inicio < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La renta no puede empezar en una fecha pasada.';
    END IF;

    -- 2. El cliente existe y es mayor de 21 años
    SELECT fecha_nacimiento INTO v_fecha_nac
    FROM cliente
    WHERE id_cliente = p_id_cliente;

    IF v_fecha_nac IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El cliente no existe.';
    END IF;

    IF fn_edad(v_fecha_nac) < 21 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El cliente debe tener al menos 21 años para rentar.';
    END IF;

    -- 3. Tiene licencia y le dura hasta que termine la renta
    SELECT fecha_vencimiento INTO v_venc_licencia
    FROM licencia
    WHERE id_cliente = p_id_cliente;

    IF v_venc_licencia IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El cliente no tiene licencia registrada.';
    END IF;

    IF v_venc_licencia < p_fecha_fin THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La licencia del cliente vence antes de que termine la renta.';
    END IF;

    -- 4. El empleado existe
    IF NOT EXISTS (SELECT 1 FROM empleado WHERE id_empleado = p_id_empleado) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El empleado no existe.';
    END IF;

    -- 5. El vehículo existe y está disponible
    --    (FOR UPDATE lo bloquea para que nadie más lo rente al mismo tiempo)
    SELECT v.estado, v.kilometraje, ca.tarifa_diaria
      INTO v_estado_vehiculo, v_km, v_tarifa
    FROM vehiculo v
    INNER JOIN categoria ca ON ca.id_categoria = v.id_categoria
    WHERE v.id_vehiculo = p_id_vehiculo
    FOR UPDATE;

    IF v_estado_vehiculo IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El vehículo no existe.';
    END IF;

    IF v_estado_vehiculo <> 'disponible' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El vehículo no está disponible.';
    END IF;

    -- 6. Todo en orden: se crea el contrato y se aparta el auto
    SET v_dias = fn_dias_renta(p_fecha_inicio, p_fecha_fin);

    INSERT INTO contrato
        (fecha_inicio, fecha_fin_prevista, km_salida, tarifa_diaria, total, estado,
         id_cliente, id_vehiculo, id_empleado)
    VALUES
        (p_fecha_inicio, p_fecha_fin, v_km, v_tarifa, v_dias * v_tarifa, 'activo',
         p_id_cliente, p_id_vehiculo, p_id_empleado);

    SET p_id_contrato    = LAST_INSERT_ID();
    SET p_total_estimado = v_dias * v_tarifa;

    UPDATE vehiculo
    SET estado = 'rentado'
    WHERE id_vehiculo = p_id_vehiculo;
END$$


-- ---------------------------------------------------------------------
--  sp_agregar_seguro
--  Agrega un seguro a un contrato activo y suma su costo al total
--  (costo diario * días de la renta).
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_agregar_seguro(
    IN p_id_contrato  INT,
    IN p_id_seguro    INT
)
BEGIN
    DECLARE v_estado  VARCHAR(10);
    DECLARE v_inicio  DATE;
    DECLARE v_fin     DATE;
    DECLARE v_costo   DECIMAL(10,2);

    SELECT estado, fecha_inicio, fecha_fin_prevista
      INTO v_estado, v_inicio, v_fin
    FROM contrato
    WHERE id_contrato = p_id_contrato
    FOR UPDATE;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El contrato no existe.';
    END IF;

    IF v_estado <> 'activo' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Solo se pueden agregar seguros a contratos activos.';
    END IF;

    SELECT costo_diario INTO v_costo
    FROM seguro
    WHERE id_seguro = p_id_seguro;

    IF v_costo IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El seguro no existe.';
    END IF;

    IF EXISTS (SELECT 1 FROM contrato_seguro
               WHERE id_contrato = p_id_contrato AND id_seguro = p_id_seguro) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ese seguro ya está agregado al contrato.';
    END IF;

    INSERT INTO contrato_seguro (id_contrato, id_seguro, costo_diario_aplicado)
    VALUES (p_id_contrato, p_id_seguro, v_costo);

    UPDATE contrato
    SET total = total + fn_dias_renta(v_inicio, v_fin) * v_costo
    WHERE id_contrato = p_id_contrato;
END$$


-- ---------------------------------------------------------------------
--  sp_cerrar_contrato
--  Registra la devolución: calcula días reales, seguros y multa por
--  retraso, cierra el contrato y deja el auto disponible con su nuevo
--  kilometraje.
--  Devuelve (OUT): el total final y la multa que se cobró.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_cerrar_contrato(
    IN  p_id_contrato       INT,
    IN  p_fecha_devolucion  DATE,
    IN  p_km_regreso        INT,
    OUT p_total_final       DECIMAL(12,2),
    OUT p_multa             DECIMAL(12,2)
)
BEGIN
    DECLARE v_estado        VARCHAR(10);
    DECLARE v_inicio        DATE;
    DECLARE v_fin_prevista  DATE;
    DECLARE v_km_salida     INT;
    DECLARE v_tarifa        DECIMAL(10,2);
    DECLARE v_id_vehiculo   INT;
    DECLARE v_dias          INT;
    DECLARE v_seguros_dia   DECIMAL(10,2);

    SELECT estado, fecha_inicio, fecha_fin_prevista, km_salida, tarifa_diaria, id_vehiculo
      INTO v_estado, v_inicio, v_fin_prevista, v_km_salida, v_tarifa, v_id_vehiculo
    FROM contrato
    WHERE id_contrato = p_id_contrato
    FOR UPDATE;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El contrato no existe.';
    END IF;

    IF v_estado <> 'activo' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ese contrato ya está cerrado o cancelado.';
    END IF;

    IF p_fecha_devolucion IS NULL OR p_fecha_devolucion < v_inicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de devolución no es válida.';
    END IF;

    IF p_km_regreso IS NULL OR p_km_regreso < v_km_salida THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Los kilómetros de regreso no pueden ser menores a los de salida.';
    END IF;

    -- Lo que cuestan por día todos los seguros del contrato
    SELECT COALESCE(SUM(costo_diario_aplicado), 0) INTO v_seguros_dia
    FROM contrato_seguro
    WHERE id_contrato = p_id_contrato;

    SET v_dias        = fn_dias_renta(v_inicio, p_fecha_devolucion);
    SET p_multa       = fn_calcular_multa(v_fin_prevista, p_fecha_devolucion, v_tarifa);
    SET p_total_final = v_dias * (v_tarifa + v_seguros_dia) + p_multa;

    UPDATE contrato
    SET fecha_devolucion = p_fecha_devolucion,
        km_regreso       = p_km_regreso,
        total            = p_total_final,
        estado           = 'cerrado'
    WHERE id_contrato = p_id_contrato;

    UPDATE vehiculo
    SET estado      = 'disponible',
        kilometraje = p_km_regreso
    WHERE id_vehiculo = v_id_vehiculo;
END$$


-- ---------------------------------------------------------------------
--  sp_reporte_ingresos
--  Reporte de ingresos por categoría en un rango de fechas.
--  Regresa una tabla de resultados (SELECT final) y además, por OUT, el
--  total de dinero del periodo. Solo cuenta contratos cerrados.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_reporte_ingresos(
    IN  p_desde          DATE,
    IN  p_hasta          DATE,
    OUT p_total_periodo  DECIMAL(12,2)
)
BEGIN
    IF p_desde IS NULL OR p_hasta IS NULL OR p_desde > p_hasta THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El rango de fechas del reporte no es válido.';
    END IF;

    SELECT COALESCE(SUM(total), 0) INTO p_total_periodo
    FROM contrato
    WHERE estado = 'cerrado'
      AND fecha_inicio BETWEEN p_desde AND p_hasta;

    SELECT ca.nombre                              AS categoria,
           COUNT(c.id_contrato)                   AS rentas,
           COALESCE(SUM(c.total), 0)              AS ingresos,
           ROUND(COALESCE(AVG(c.total), 0), 2)    AS promedio_por_renta
    FROM categoria ca
    LEFT JOIN vehiculo v ON v.id_categoria = ca.id_categoria
    LEFT JOIN contrato c ON c.id_vehiculo  = v.id_vehiculo
                        AND c.estado = 'cerrado'
                        AND c.fecha_inicio BETWEEN p_desde AND p_hasta
    GROUP BY ca.id_categoria, ca.nombre
    ORDER BY ingresos DESC;
END$$

DELIMITER ;

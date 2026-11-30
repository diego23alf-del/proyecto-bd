-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 06_triggers.sql
--
--  Correr DESPUÉS de 01, 02 y 04. Importante que sea después del seed
--  (02): así los datos iniciales no llenan la bitácora de registros.
--  Se puede volver a correr: cada trigger se borra antes de crearse.
--
--  Resumen de los triggers:
--    1. trg_cliente_before_insert    BEFORE INSERT  en cliente
--    2. trg_pago_before_insert       BEFORE INSERT  en pago
--    3. trg_contrato_after_update    AFTER  UPDATE  en contrato   (auditoría)
--    4. trg_categoria_after_update   AFTER  UPDATE  en categoria  (auditoría)
--    5. trg_cliente_after_delete     AFTER  DELETE  en cliente    (auditoría)
--
--  Sobre el "quién" de la bitácora: se guarda @usuario_app si el backend
--  lo definió para la sesión (SET @usuario_app = '...'); si no, se guarda
--  el usuario de MySQL que hizo el cambio (por ejemplo app_admin@localhost).
-- =====================================================================

USE renta_vehiculos;

DROP TRIGGER IF EXISTS trg_cliente_before_insert;
DROP TRIGGER IF EXISTS trg_pago_before_insert;
DROP TRIGGER IF EXISTS trg_contrato_after_update;
DROP TRIGGER IF EXISTS trg_categoria_after_update;
DROP TRIGGER IF EXISTS trg_cliente_after_delete;

DELIMITER $$

-- ---------------------------------------------------------------------
--  1. BEFORE INSERT en cliente
--  Limpia los datos antes de guardarlos (quita espacios de sobra y
--  pasa el correo a minúsculas) y no deja registrar menores de edad.
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_cliente_before_insert
BEFORE INSERT ON cliente
FOR EACH ROW
BEGIN
    SET NEW.nombre           = TRIM(NEW.nombre);
    SET NEW.apellido_paterno = TRIM(NEW.apellido_paterno);
    SET NEW.apellido_materno = NULLIF(TRIM(NEW.apellido_materno), '');
    SET NEW.email            = LOWER(TRIM(NEW.email));

    IF fn_edad(NEW.fecha_nacimiento) < 18 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se puede registrar a un cliente menor de 18 años.';
    END IF;
END$$


-- ---------------------------------------------------------------------
--  2. BEFORE INSERT en pago
--  Revisa el pago antes de guardarlo: no se aceptan pagos en contratos
--  cancelados ni pagos que hagan que se pague más de lo que se debe.
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_pago_before_insert
BEFORE INSERT ON pago
FOR EACH ROW
BEGIN
    DECLARE v_estado  VARCHAR(10);
    DECLARE v_total   DECIMAL(12,2);
    DECLARE v_pagado  DECIMAL(12,2);

    SELECT estado, total INTO v_estado, v_total
    FROM contrato
    WHERE id_contrato = NEW.id_contrato;

    IF v_estado = 'cancelado' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No se pueden registrar pagos en un contrato cancelado.';
    END IF;

    SELECT COALESCE(SUM(monto), 0) INTO v_pagado
    FROM pago
    WHERE id_contrato = NEW.id_contrato;

    IF v_pagado + NEW.monto > v_total THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El pago es mayor al saldo pendiente del contrato.';
    END IF;
END$$


-- ---------------------------------------------------------------------
--  3. AFTER UPDATE en contrato  (AUDITORÍA)
--  Cada vez que cambia el estado o el total de un contrato se anota en
--  la bitácora: quién, cuándo, valor anterior y valor nuevo.
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_contrato_after_update
AFTER UPDATE ON contrato
FOR EACH ROW
BEGIN
    IF NOT (OLD.estado <=> NEW.estado) THEN
        INSERT INTO bitacora_auditoria
            (tabla_afectada, id_registro, accion, campo_modificado,
             valor_anterior, valor_nuevo, usuario)
        VALUES
            ('contrato', NEW.id_contrato, 'UPDATE', 'estado',
             OLD.estado, NEW.estado, COALESCE(@usuario_app, USER()));
    END IF;

    IF NOT (OLD.total <=> NEW.total) THEN
        INSERT INTO bitacora_auditoria
            (tabla_afectada, id_registro, accion, campo_modificado,
             valor_anterior, valor_nuevo, usuario)
        VALUES
            ('contrato', NEW.id_contrato, 'UPDATE', 'total',
             OLD.total, NEW.total, COALESCE(@usuario_app, USER()));
    END IF;
END$$


-- ---------------------------------------------------------------------
--  4. AFTER UPDATE en categoria  (AUDITORÍA)
--  Quedan registrados los cambios de precio de las tarifas.
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_categoria_after_update
AFTER UPDATE ON categoria
FOR EACH ROW
BEGIN
    IF NOT (OLD.tarifa_diaria <=> NEW.tarifa_diaria) THEN
        INSERT INTO bitacora_auditoria
            (tabla_afectada, id_registro, accion, campo_modificado,
             valor_anterior, valor_nuevo, usuario)
        VALUES
            ('categoria', NEW.id_categoria, 'UPDATE', 'tarifa_diaria',
             OLD.tarifa_diaria, NEW.tarifa_diaria, COALESCE(@usuario_app, USER()));
    END IF;
END$$


-- ---------------------------------------------------------------------
--  5. AFTER DELETE en cliente  (AUDITORÍA)
--  Si alguien borra a un cliente, queda guardado quién era y quién lo
--  borró.
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_cliente_after_delete
AFTER DELETE ON cliente
FOR EACH ROW
BEGIN
    INSERT INTO bitacora_auditoria
        (tabla_afectada, id_registro, accion, campo_modificado,
         valor_anterior, valor_nuevo, usuario)
    VALUES
        ('cliente', OLD.id_cliente, 'DELETE', NULL,
         CONCAT(OLD.nombre, ' ', OLD.apellido_paterno, ' <', OLD.email, '>'),
         NULL, COALESCE(@usuario_app, USER()));
END$$

DELIMITER ;

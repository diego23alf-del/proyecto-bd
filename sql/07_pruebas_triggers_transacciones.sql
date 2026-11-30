-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 07_pruebas_triggers_transacciones.sql
--
--  Se corre consulta por consulta (Ctrl + Enter), NO todo de golpe.
--  Estas pruebas modifican datos; para dejar todo como al inicio vuelve
--  a correr 01, 02, 04 y 06 en ese orden.
-- =====================================================================

USE renta_vehiculos;


-- =====================================================================
--  PARTE 1: TRIGGERS
-- =====================================================================

-- Para que la bitácora diga quién hizo el cambio con un nombre más claro
-- (si no se define, guarda el usuario de MySQL)
SET @usuario_app = 'Diego (prueba en Workbench)';


-- ---------------------------------------------------------------------
--  1.1  trg_cliente_before_insert
--  Se inserta un cliente con espacios y el correo en mayúsculas...
-- ---------------------------------------------------------------------
INSERT INTO cliente (nombre, apellido_paterno, apellido_materno, fecha_nacimiento, email, calle, numero, colonia, ciudad, codigo_postal)
VALUES ('   Pedro  ', ' Lara ', '', '1995-03-10', '  PEDRO.Lara@Correo.COM ', 'Calle Prueba', '1', 'Centro', 'Morelia', '58000');

-- ...y el trigger lo limpia: sin espacios, correo en minúsculas y el
-- apellido materno vacío queda como NULL.
SELECT id_cliente, CONCAT('[', nombre, ']') AS nombre, apellido_materno, email
FROM cliente
WHERE apellido_paterno = 'Lara';

-- Un menor de edad no se puede registrar (debe marcar error)
-- INSERT INTO cliente (nombre, apellido_paterno, fecha_nacimiento, email, calle, numero, colonia, ciudad, codigo_postal)
-- VALUES ('Menor', 'Prueba', '2015-05-05', 'menor@correo.com', 'Calle', '1', 'Centro', 'Morelia', '58000');


-- ---------------------------------------------------------------------
--  1.2  trg_pago_before_insert
--  Un pago de más (el contrato 19 debe 4,190 pesos todavía) debe marcar error
-- ---------------------------------------------------------------------
-- INSERT INTO pago (monto, metodo, id_contrato) VALUES (999999.00, 'tarjeta', 19);

-- Un pago en un contrato cancelado (el 9) también debe marcar error
-- INSERT INTO pago (monto, metodo, id_contrato) VALUES (500.00, 'efectivo', 9);

-- Un pago normal sí pasa
INSERT INTO pago (monto, metodo, id_contrato) VALUES (500.00, 'efectivo', 19);
SELECT * FROM v_saldo_contratos WHERE id_contrato = 19;


-- ---------------------------------------------------------------------
--  1.3  trg_contrato_after_update  (auditoría)
--  Cambiamos el total del contrato 21 y luego lo regresamos.
-- ---------------------------------------------------------------------
UPDATE contrato SET total = total + 100 WHERE id_contrato = 21;
UPDATE contrato SET total = total - 100 WHERE id_contrato = 21;

SELECT * FROM bitacora_auditoria
WHERE tabla_afectada = 'contrato' AND id_registro = 21
ORDER BY id_bitacora;


-- ---------------------------------------------------------------------
--  1.4  trg_categoria_after_update  (auditoría)
--  Cambio de precio de una tarifa (y lo regresamos).
-- ---------------------------------------------------------------------
UPDATE categoria SET tarifa_diaria = 480.00 WHERE id_categoria = 1;
UPDATE categoria SET tarifa_diaria = 450.00 WHERE id_categoria = 1;

SELECT * FROM bitacora_auditoria
WHERE tabla_afectada = 'categoria'
ORDER BY id_bitacora;


-- ---------------------------------------------------------------------
--  1.5  trg_cliente_after_delete
--  Borramos al cliente de prueba y vemos que quedó en la bitácora.
-- ---------------------------------------------------------------------
DELETE FROM cliente WHERE email = 'pedro.lara@correo.com';

SELECT * FROM bitacora_auditoria ORDER BY id_bitacora DESC LIMIT 3;


-- Toda la bitácora completa (quién, cuándo, antes y después)
SELECT id_bitacora, tabla_afectada, id_registro, accion, campo_modificado,
       valor_anterior, valor_nuevo, usuario, fecha_hora
FROM bitacora_auditoria
ORDER BY id_bitacora;


-- =====================================================================
--  PARTE 2: TRANSACCIONES
--
--  Una transacción agrupa varios pasos para que pasen TODOS o NINGUNO.
--  En la aplicación, el backend (Python) hace esto mismo: abre la
--  transacción, ejecuta los pasos, y si algo truena hace ROLLBACK.
--  Aquí lo hacemos a mano para poder verlo en Workbench.
--
--  La operación que protegemos es "registrar una renta", que toca
--  cuatro tablas: contrato, vehiculo, contrato_seguro y pago.
-- =====================================================================


-- ---------------------------------------------------------------------
--  ESCENARIO A: todo sale bien  -> COMMIT
--  El cliente 2 renta el auto 5 con la asesora 3, 3 días.
-- ---------------------------------------------------------------------
START TRANSACTION;

CALL sp_crear_contrato(2, 5, 3, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 DAY), @id_contrato, @total_estimado);
CALL sp_agregar_seguro(@id_contrato, 1);
INSERT INTO pago (monto, metodo, id_contrato) VALUES (1000.00, 'tarjeta', @id_contrato);

COMMIT;

-- Quedó guardado todo: contrato, seguro, anticipo y el auto rentado
SELECT * FROM v_contratos_detalle WHERE id_contrato = @id_contrato;
SELECT * FROM contrato_seguro     WHERE id_contrato = @id_contrato;
SELECT * FROM pago                WHERE id_contrato = @id_contrato;
SELECT id_vehiculo, placas, estado FROM vehiculo WHERE id_vehiculo = 5;


-- ---------------------------------------------------------------------
--  ESCENARIO B: falla a la mitad (seguro que no existe)  -> ROLLBACK
--  El cliente 6 intenta rentar el auto 7 (que está disponible).
--  Se crea el contrato y se aparta el auto, pero el seguro 99 no existe.
-- ---------------------------------------------------------------------
START TRANSACTION;

CALL sp_crear_contrato(6, 7, 2, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 DAY), @id_fallido, @total_fallido);

-- Dentro de la transacción ya se ve el contrato y el auto como rentado:
SELECT id_contrato, estado FROM contrato WHERE id_contrato = @id_fallido;
SELECT id_vehiculo, estado FROM vehiculo WHERE id_vehiculo = 7;

-- Este paso FALLA con "El seguro no existe.":
CALL sp_agregar_seguro(@id_fallido, 99);

-- En la aplicación aquí se captura la excepción y se ejecuta:
ROLLBACK;

-- Comprobación: el contrato ya no existe y el auto 7 volvió a "disponible"
SELECT COUNT(*) AS contratos_con_ese_id FROM contrato WHERE id_contrato = @id_fallido;
SELECT id_vehiculo, estado FROM vehiculo WHERE id_vehiculo = 7;


-- ---------------------------------------------------------------------
--  ESCENARIO C: falla por un trigger (pago de más)  -> ROLLBACK
--  Todo va bien hasta el pago: el anticipo es mayor que el total del
--  contrato, el trigger lo rechaza, y se deshace TODO lo anterior.
-- ---------------------------------------------------------------------
START TRANSACTION;

CALL sp_crear_contrato(6, 7, 2, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 DAY), @id_fallido2, @total_fallido2);
CALL sp_agregar_seguro(@id_fallido2, 1);

-- Este paso FALLA con "El pago es mayor al saldo pendiente del contrato.":
INSERT INTO pago (monto, metodo, id_contrato) VALUES (50000.00, 'tarjeta', @id_fallido2);

ROLLBACK;

-- Comprobación: no quedó nada (ni contrato, ni seguro, ni cambio en el auto)
SELECT COUNT(*) AS contratos_con_ese_id FROM contrato WHERE id_contrato = @id_fallido2;
SELECT COUNT(*) AS seguros_huerfanos    FROM contrato_seguro WHERE id_contrato = @id_fallido2;
SELECT id_vehiculo, estado FROM vehiculo WHERE id_vehiculo = 7;

-- Y la bitácora tampoco guardó los cambios del intento fallido, porque
-- los triggers corrieron dentro de la misma transacción.


-- ---------------------------------------------------------------------
--  ESCENARIO D: cerrar una renta (segunda operación con transacción)
--  Cerramos la renta del escenario A: devolución un día tarde, con
--  pago del saldo restante. Si algo falla, todo se deshace.
-- ---------------------------------------------------------------------
START TRANSACTION;

CALL sp_cerrar_contrato(@id_contrato, DATE_ADD(CURDATE(), INTERVAL 4 DAY), 30500, @total_final, @multa);
SELECT @total_final AS total_final, @multa AS multa;

-- Se cobra lo que falta (total final menos el anticipo de 1,000)
INSERT INTO pago (monto, metodo, id_contrato) VALUES (@total_final - 1000.00, 'efectivo', @id_contrato);

COMMIT;

SELECT * FROM v_saldo_contratos WHERE id_contrato = @id_contrato;
SELECT id_vehiculo, estado, kilometraje FROM vehiculo WHERE id_vehiculo = 5;

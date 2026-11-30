-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 08_usuarios_dcl.sql  (control de acceso)
--
--  Correr con el usuario root, después de 01, 02, 04 y 06.
--  Se puede volver a correr: los usuarios se borran y se vuelven a crear.
--
--  Usuarios:
--    app_admin   -> lo usa la aplicación cuando el usuario es "Administrador"
--    app_reader  -> lo usa la aplicación cuando el usuario es "Consulta"
--
--  Las contraseñas son de práctica para el proyecto. En un sistema real
--  irían en un archivo de configuración y serían mucho más largas.
-- =====================================================================

USE renta_vehiculos;

DROP USER IF EXISTS 'app_admin'@'localhost';
DROP USER IF EXISTS 'app_reader'@'localhost';

CREATE USER 'app_admin'@'localhost'  IDENTIFIED BY 'AdminRenta_2026';
CREATE USER 'app_reader'@'localhost' IDENTIFIED BY 'ReaderRenta_2026';


-- =====================================================================
--  app_admin: puede consultar, insertar, modificar y borrar en las
--  tablas del sistema, y ejecutar procedimientos y funciones.
--  NO puede crear ni borrar tablas, ni dar permisos a nadie.
--  La bitácora solo la puede LEER: nadie la edita desde la aplicación
--  (la llenan los triggers).
-- =====================================================================
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.sucursal         TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.categoria        TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.seguro           TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.cliente          TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.cliente_telefono TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.licencia         TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.empleado         TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.vehiculo         TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.contrato         TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.contrato_seguro  TO 'app_admin'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON renta_vehiculos.pago             TO 'app_admin'@'localhost';

GRANT SELECT ON renta_vehiculos.bitacora_auditoria TO 'app_admin'@'localhost';

-- Vistas
GRANT SELECT ON renta_vehiculos.v_vehiculos_disponibles  TO 'app_admin'@'localhost';
GRANT SELECT ON renta_vehiculos.v_contratos_detalle      TO 'app_admin'@'localhost';
GRANT SELECT ON renta_vehiculos.v_saldo_contratos        TO 'app_admin'@'localhost';
GRANT SELECT ON renta_vehiculos.v_ingresos_por_categoria TO 'app_admin'@'localhost';

-- Procedimientos almacenados y funciones
GRANT EXECUTE ON renta_vehiculos.* TO 'app_admin'@'localhost';


-- =====================================================================
--  app_reader: solo lectura, y solo de lo que necesita para reportes.
--  Ve las vistas y los catálogos de categorías y sucursales.
--  NO ve la tabla de clientes (tiene correos y domicilios), no puede
--  modificar nada y no puede ejecutar procedimientos.
-- =====================================================================
GRANT SELECT ON renta_vehiculos.v_vehiculos_disponibles  TO 'app_reader'@'localhost';
GRANT SELECT ON renta_vehiculos.v_contratos_detalle      TO 'app_reader'@'localhost';
GRANT SELECT ON renta_vehiculos.v_saldo_contratos        TO 'app_reader'@'localhost';
GRANT SELECT ON renta_vehiculos.v_ingresos_por_categoria TO 'app_reader'@'localhost';
GRANT SELECT ON renta_vehiculos.categoria                TO 'app_reader'@'localhost';
GRANT SELECT ON renta_vehiculos.sucursal                 TO 'app_reader'@'localhost';


-- Revisar lo que quedó otorgado
SHOW GRANTS FOR 'app_admin'@'localhost';
SHOW GRANTS FOR 'app_reader'@'localhost';


-- =====================================================================
--  PRUEBA DE REVOKE (documentada)
--  Se le quita el permiso de borrar clientes a app_admin, se comprueba
--  que ya no puede, y se le devuelve.
--
--  Pasos (los comandos de root se corren en la conexión normal y los de
--  app_admin en la conexión que vas a crear, ver instrucciones):
-- =====================================================================

-- Paso 1 (como root): quitar el permiso
REVOKE DELETE ON renta_vehiculos.cliente FROM 'app_admin'@'localhost';
SHOW GRANTS FOR 'app_admin'@'localhost';

-- Paso 2 (como app_admin): intentar borrar. Debe dar el error 1142
--   "DELETE command denied to user 'app_admin'@'localhost' for table 'cliente'"
--   DELETE FROM cliente WHERE email = 'no.existe@correo.com';

-- Paso 3 (como root): devolver el permiso
GRANT DELETE ON renta_vehiculos.cliente TO 'app_admin'@'localhost';
SHOW GRANTS FOR 'app_admin'@'localhost';


-- =====================================================================
--  PRUEBAS DE ACCESO
--  Hay que correrlas conectado como cada usuario (ver instrucciones).
-- =====================================================================

-- ----- Conectado como app_reader ------------------------------------
-- Esto SÍ debe funcionar:
--   SELECT * FROM v_vehiculos_disponibles;
--   SELECT * FROM v_ingresos_por_categoria;
--   SELECT * FROM categoria;
-- Esto debe FALLAR (error 1142, comando denegado):
--   SELECT * FROM cliente;
--   INSERT INTO categoria (nombre, tarifa_diaria) VALUES ('Prueba', 100);
--   UPDATE categoria SET tarifa_diaria = 1 WHERE id_categoria = 1;
-- Esto debe FALLAR (error 1370, ejecución denegada):
--   CALL sp_reporte_ingresos('2026-01-01', '2026-12-31', @t);

-- ----- Conectado como app_admin -------------------------------------
-- Esto SÍ debe funcionar:
--   SELECT * FROM cliente;
--   CALL sp_reporte_ingresos('2026-01-01', '2026-12-31', @t);
--   SELECT * FROM bitacora_auditoria;
-- Esto debe FALLAR:
--   DELETE FROM bitacora_auditoria;          -- 1142: la bitácora solo se lee
--   DROP TABLE pago;                         -- 1142: no puede tocar la estructura
--   CREATE USER 'otro'@'localhost';          -- 1227: no puede crear usuarios

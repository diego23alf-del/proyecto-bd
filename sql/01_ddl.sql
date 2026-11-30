-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 01_ddl.sql  (estructura de la base de datos)
--  Motor: MySQL 8.0
--
--  Cómo usarlo: se ejecuta completo sobre un MySQL limpio y deja toda
--  la estructura lista. Los datos de ejemplo van en el archivo 02.
-- =====================================================================

-- Si la base ya existía la borramos para poder volver a correr el script
-- las veces que haga falta mientras desarrollamos.
DROP DATABASE IF EXISTS renta_vehiculos;

CREATE DATABASE renta_vehiculos
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE renta_vehiculos;


-- =====================================================================
--  1. SUCURSAL
--  Los lugares donde se entregan y reciben los autos.
-- =====================================================================
CREATE TABLE sucursal (
    id_sucursal    INT          NOT NULL AUTO_INCREMENT,
    nombre         VARCHAR(80)  NOT NULL,
    telefono       VARCHAR(20)  NOT NULL,
    calle          VARCHAR(80)  NOT NULL,
    numero         VARCHAR(10)  NOT NULL,
    colonia        VARCHAR(80)  NOT NULL,
    ciudad         VARCHAR(60)  NOT NULL,
    codigo_postal  CHAR(5)      NOT NULL,
    CONSTRAINT pk_sucursal        PRIMARY KEY (id_sucursal),
    CONSTRAINT uq_sucursal_nombre UNIQUE (nombre),
    CONSTRAINT ck_sucursal_cp     CHECK (codigo_postal REGEXP '^[0-9]{5}$')
) ENGINE=InnoDB;


-- =====================================================================
--  2. CATEGORIA
--  Tipo de vehículo (compacto, SUV, etc.) con su tarifa de lista.
-- =====================================================================
CREATE TABLE categoria (
    id_categoria   INT            NOT NULL AUTO_INCREMENT,
    nombre         VARCHAR(50)    NOT NULL,
    descripcion    VARCHAR(200)   NULL,
    tarifa_diaria  DECIMAL(10,2)  NOT NULL,
    CONSTRAINT pk_categoria        PRIMARY KEY (id_categoria),
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre),
    CONSTRAINT ck_categoria_tarifa CHECK (tarifa_diaria > 0)
) ENGINE=InnoDB;


-- =====================================================================
--  3. SEGURO
--  Coberturas opcionales que se le pueden agregar a un contrato.
-- =====================================================================
CREATE TABLE seguro (
    id_seguro    INT            NOT NULL AUTO_INCREMENT,
    nombre       VARCHAR(60)    NOT NULL,
    descripcion  VARCHAR(200)   NULL,
    costo_diario DECIMAL(10,2)  NOT NULL,
    deducible    DECIMAL(10,2)  NOT NULL DEFAULT 0,
    CONSTRAINT pk_seguro        PRIMARY KEY (id_seguro),
    CONSTRAINT uq_seguro_nombre UNIQUE (nombre),
    CONSTRAINT ck_seguro_costo  CHECK (costo_diario >= 0),
    CONSTRAINT ck_seguro_deduc  CHECK (deducible >= 0)
) ENGINE=InnoDB;


-- =====================================================================
--  4. CLIENTE
--  La persona que renta. Nombre y dirección vienen divididos en partes
--  (atributos compuestos del DER).
-- =====================================================================
CREATE TABLE cliente (
    id_cliente        INT          NOT NULL AUTO_INCREMENT,
    nombre            VARCHAR(60)  NOT NULL,
    apellido_paterno  VARCHAR(60)  NOT NULL,
    apellido_materno  VARCHAR(60)  NULL,
    fecha_nacimiento  DATE         NOT NULL,
    email             VARCHAR(100) NOT NULL,
    calle             VARCHAR(80)  NOT NULL,
    numero            VARCHAR(10)  NOT NULL,
    colonia           VARCHAR(80)  NOT NULL,
    ciudad            VARCHAR(60)  NOT NULL,
    codigo_postal     CHAR(5)      NOT NULL,
    fecha_registro    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_cliente        PRIMARY KEY (id_cliente),
    CONSTRAINT uq_cliente_email  UNIQUE (email),
    CONSTRAINT ck_cliente_nac    CHECK (fecha_nacimiento >= '1900-01-01'),
    CONSTRAINT ck_cliente_cp     CHECK (codigo_postal REGEXP '^[0-9]{5}$')
) ENGINE=InnoDB;


-- =====================================================================
--  5. EMPLEADO
--  Quien atiende al cliente y firma el contrato. Cada empleado trabaja
--  en una sola sucursal.
-- =====================================================================
CREATE TABLE empleado (
    id_empleado       INT          NOT NULL AUTO_INCREMENT,
    nombre            VARCHAR(60)  NOT NULL,
    apellido_paterno  VARCHAR(60)  NOT NULL,
    apellido_materno  VARCHAR(60)  NULL,
    puesto            VARCHAR(50)  NOT NULL,
    email             VARCHAR(100) NOT NULL,
    id_sucursal       INT          NOT NULL,
    CONSTRAINT pk_empleado        PRIMARY KEY (id_empleado),
    CONSTRAINT uq_empleado_email  UNIQUE (email),
    -- No se puede borrar una sucursal si todavía tiene empleados
    CONSTRAINT fk_empleado_sucursal FOREIGN KEY (id_sucursal)
        REFERENCES sucursal (id_sucursal)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  6. VEHICULO
--  Cada auto de la flotilla.
-- =====================================================================
CREATE TABLE vehiculo (
    id_vehiculo   INT          NOT NULL AUTO_INCREMENT,
    placas        VARCHAR(10)  NOT NULL,
    marca         VARCHAR(40)  NOT NULL,
    modelo        VARCHAR(40)  NOT NULL,
    anio          SMALLINT     NOT NULL,
    color         VARCHAR(30)  NOT NULL,
    kilometraje   INT          NOT NULL DEFAULT 0,
    estado        VARCHAR(15)  NOT NULL DEFAULT 'disponible',
    id_categoria  INT          NOT NULL,
    id_sucursal   INT          NOT NULL,
    CONSTRAINT pk_vehiculo         PRIMARY KEY (id_vehiculo),
    CONSTRAINT uq_vehiculo_placas  UNIQUE (placas),
    CONSTRAINT ck_vehiculo_anio    CHECK (anio BETWEEN 2000 AND 2100),
    CONSTRAINT ck_vehiculo_km      CHECK (kilometraje >= 0),
    CONSTRAINT ck_vehiculo_estado  CHECK (estado IN ('disponible', 'rentado', 'mantenimiento')),
    -- No se puede borrar una categoría ni una sucursal que tenga vehículos
    CONSTRAINT fk_vehiculo_categoria FOREIGN KEY (id_categoria)
        REFERENCES categoria (id_categoria)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_vehiculo_sucursal FOREIGN KEY (id_sucursal)
        REFERENCES sucursal (id_sucursal)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  7. CLIENTE_TELEFONO
--  Un cliente puede tener varios teléfonos (atributo multivaluado).
-- =====================================================================
CREATE TABLE cliente_telefono (
    id_telefono  INT          NOT NULL AUTO_INCREMENT,
    telefono     VARCHAR(20)  NOT NULL,
    tipo         VARCHAR(10)  NOT NULL DEFAULT 'celular',
    id_cliente   INT          NOT NULL,
    CONSTRAINT pk_cliente_telefono   PRIMARY KEY (id_telefono),
    CONSTRAINT uq_cliente_telefono   UNIQUE (id_cliente, telefono),
    CONSTRAINT ck_telefono_tipo      CHECK (tipo IN ('celular', 'casa', 'trabajo')),
    -- Si se borra el cliente, sus teléfonos se borran solos
    CONSTRAINT fk_telefono_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  8. LICENCIA
--  Relación 1:1 con cliente: el UNIQUE sobre id_cliente es lo que
--  impide que un mismo cliente tenga dos licencias.
-- =====================================================================
CREATE TABLE licencia (
    id_licencia        INT          NOT NULL AUTO_INCREMENT,
    numero             VARCHAR(20)  NOT NULL,
    estado_emision     VARCHAR(40)  NOT NULL,
    fecha_vencimiento  DATE         NOT NULL,
    id_cliente         INT          NOT NULL,
    CONSTRAINT pk_licencia          PRIMARY KEY (id_licencia),
    CONSTRAINT uq_licencia_numero   UNIQUE (numero),
    CONSTRAINT uq_licencia_cliente  UNIQUE (id_cliente),
    -- Si se borra el cliente, su licencia también
    CONSTRAINT fk_licencia_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  9. CONTRATO
--  La renta en sí. Guarda la tarifa del día en que se firmó para que
--  un cambio de precio posterior no modifique contratos viejos.
-- =====================================================================
CREATE TABLE contrato (
    id_contrato         INT            NOT NULL AUTO_INCREMENT,
    fecha_inicio        DATE           NOT NULL,
    fecha_fin_prevista  DATE           NOT NULL,
    fecha_devolucion    DATE           NULL,
    km_salida           INT            NOT NULL,
    km_regreso          INT            NULL,
    tarifa_diaria       DECIMAL(10,2)  NOT NULL,
    total               DECIMAL(12,2)  NOT NULL DEFAULT 0,
    estado              VARCHAR(10)    NOT NULL DEFAULT 'activo',
    id_cliente          INT            NOT NULL,
    id_vehiculo         INT            NOT NULL,
    id_empleado         INT            NOT NULL,
    CONSTRAINT pk_contrato          PRIMARY KEY (id_contrato),
    CONSTRAINT ck_contrato_fin      CHECK (fecha_fin_prevista >= fecha_inicio),
    CONSTRAINT ck_contrato_devol    CHECK (fecha_devolucion IS NULL OR fecha_devolucion >= fecha_inicio),
    CONSTRAINT ck_contrato_km       CHECK (km_salida >= 0 AND (km_regreso IS NULL OR km_regreso >= km_salida)),
    CONSTRAINT ck_contrato_tarifa   CHECK (tarifa_diaria > 0),
    CONSTRAINT ck_contrato_total    CHECK (total >= 0),
    CONSTRAINT ck_contrato_estado   CHECK (estado IN ('activo', 'cerrado', 'cancelado')),
    -- No se puede borrar un cliente, vehículo o empleado que ya tenga contratos
    CONSTRAINT fk_contrato_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_contrato_vehiculo FOREIGN KEY (id_vehiculo)
        REFERENCES vehiculo (id_vehiculo)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_contrato_empleado FOREIGN KEY (id_empleado)
        REFERENCES empleado (id_empleado)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  10. CONTRATO_SEGURO  (tabla pivote de la relación N:M)
--  Un contrato puede llevar varios seguros y un seguro puede estar en
--  varios contratos. La llave compuesta evita repetir el mismo seguro
--  dos veces en un mismo contrato.
-- =====================================================================
CREATE TABLE contrato_seguro (
    id_contrato            INT            NOT NULL,
    id_seguro              INT            NOT NULL,
    costo_diario_aplicado  DECIMAL(10,2)  NOT NULL,
    CONSTRAINT pk_contrato_seguro PRIMARY KEY (id_contrato, id_seguro),
    CONSTRAINT ck_cs_costo        CHECK (costo_diario_aplicado >= 0),
    -- Si se borra el contrato, se borran sus seguros asociados
    CONSTRAINT fk_cs_contrato FOREIGN KEY (id_contrato)
        REFERENCES contrato (id_contrato)
        ON DELETE CASCADE ON UPDATE CASCADE,
    -- Pero no se puede borrar un seguro que esté siendo usado
    CONSTRAINT fk_cs_seguro FOREIGN KEY (id_seguro)
        REFERENCES seguro (id_seguro)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  11. PAGO
--  Cada pago que se le hace a un contrato (puede haber varios).
-- =====================================================================
CREATE TABLE pago (
    id_pago      INT            NOT NULL AUTO_INCREMENT,
    fecha        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    monto        DECIMAL(12,2)  NOT NULL,
    metodo       VARCHAR(15)    NOT NULL DEFAULT 'efectivo',
    id_contrato  INT            NOT NULL,
    CONSTRAINT pk_pago         PRIMARY KEY (id_pago),
    CONSTRAINT ck_pago_monto   CHECK (monto > 0),
    CONSTRAINT ck_pago_metodo  CHECK (metodo IN ('efectivo', 'tarjeta', 'transferencia')),
    -- Un contrato con pagos registrados no se puede borrar
    CONSTRAINT fk_pago_contrato FOREIGN KEY (id_contrato)
        REFERENCES contrato (id_contrato)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;


-- =====================================================================
--  12. BITACORA_AUDITORIA
--  Aquí van a escribir los triggers: quién cambió qué, cuándo, y qué
--  valor tenía antes y después.
-- =====================================================================
CREATE TABLE bitacora_auditoria (
    id_bitacora       BIGINT        NOT NULL AUTO_INCREMENT,
    tabla_afectada    VARCHAR(50)   NOT NULL,
    id_registro       INT           NOT NULL,
    accion            VARCHAR(10)   NOT NULL,
    campo_modificado  VARCHAR(50)   NULL,
    valor_anterior    TEXT          NULL,
    valor_nuevo       TEXT          NULL,
    usuario           VARCHAR(100)  NOT NULL,
    fecha_hora        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_bitacora        PRIMARY KEY (id_bitacora),
    CONSTRAINT ck_bitacora_accion CHECK (accion IN ('INSERT', 'UPDATE', 'DELETE'))
) ENGINE=InnoDB;


-- =====================================================================
--  ÍNDICES ADICIONALES
--  (los de PRIMARY KEY, UNIQUE y llaves foráneas ya los crea MySQL solo;
--   estos son los que agregamos a propósito para las consultas de la app)
-- =====================================================================

-- Para buscar vehículos disponibles de cierta categoría (pantalla de nueva renta)
CREATE INDEX idx_vehiculo_estado_categoria
    ON vehiculo (estado, id_categoria);

-- Para reportes de rentas por rango de fechas
CREATE INDEX idx_contrato_fechas
    ON contrato (fecha_inicio, fecha_fin_prevista);

-- Para buscar clientes por apellido
CREATE INDEX idx_cliente_apellidos
    ON cliente (apellido_paterno, apellido_materno);

-- Para reportes de ingresos por fecha de pago
CREATE INDEX idx_pago_fecha
    ON pago (fecha);

-- Para consultar la historia de cambios de un registro en la bitácora
CREATE INDEX idx_bitacora_tabla_registro
    ON bitacora_auditoria (tabla_afectada, id_registro);

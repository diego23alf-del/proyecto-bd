-- =====================================================================
--  PROYECTO FINAL - Taller de Bases de Datos
--  Sistema de renta de vehículos
--  Archivo: 02_seed.sql  (datos de ejemplo)
--
--  Correr DESPUÉS de 01_ddl.sql y ANTES de crear los triggers, para que
--  la bitácora no se llene con estos inserts iniciales.
--
--  Los datos están armados para que haya de todo: autos rentados, en
--  mantenimiento y disponibles; contratos cerrados, activos y cancelados;
--  clientes con licencia vencida, por vencer y sin licencia; sucursales
--  sin empleados; seguros que nadie ha contratado, etc. Así los filtros,
--  los JOIN y los reportes tienen algo interesante que mostrar.
-- =====================================================================

USE renta_vehiculos;
SET NAMES utf8mb4;


-- ---------------------------------------------------------------------
--  SUCURSAL (10)
--  La 10 (Sahuayo) se deja sin empleados ni vehículos a propósito.
-- ---------------------------------------------------------------------
INSERT INTO sucursal (id_sucursal, nombre, telefono, calle, numero, colonia, ciudad, codigo_postal) VALUES
(1,  'Centro',          '443-312-0001', 'Av. Madero Poniente',        '1120', 'Centro',       'Morelia',          '58000'),
(2,  'Aeropuerto',      '443-317-0002', 'Carretera Morelia-Zinapécuaro', 'km 27', 'Aeropuerto', 'Álvaro Obregón',   '58930'),
(3,  'Camelinas',       '443-324-0003', 'Av. Camelinas',              '3233', 'Las Américas', 'Morelia',          '58270'),
(4,  'Altozano',        '443-340-0004', 'Av. Montaña Monarca',        '1000', 'Altozano',     'Morelia',          '58350'),
(5,  'Uruapan',         '452-523-0005', 'Av. Latinoamericana',        '1500', 'Centro',       'Uruapan',          '60000'),
(6,  'Zamora',          '351-512-0006', 'Av. Juárez',                 '250',  'Centro',       'Zamora',           '59600'),
(7,  'Pátzcuaro',       '434-342-0007', 'Calle Ibarra',               '45',   'Centro',       'Pátzcuaro',        '61600'),
(8,  'Lázaro Cárdenas', '753-532-0008', 'Av. Lázaro Cárdenas',        '800',  'Centro',       'Lázaro Cárdenas',  '60950'),
(9,  'Zitácuaro',       '715-153-0009', 'Av. Revolución Sur',         '120',  'Centro',       'Zitácuaro',        '61500'),
(10, 'Sahuayo',         '353-532-0010', 'Calle Hidalgo',              '310',  'Centro',       'Sahuayo',          '59000');


-- ---------------------------------------------------------------------
--  CATEGORIA (10)
-- ---------------------------------------------------------------------
INSERT INTO categoria (id_categoria, nombre, descripcion, tarifa_diaria) VALUES
(1,  'Económico',     'Autos pequeños y de bajo consumo para moverse en la ciudad', 450.00),
(2,  'Compacto',      'Cómodos para 4 personas, ideales para viajes cortos',        650.00),
(3,  'Sedán',         'Más espacio para pasajeros y una cajuela grande',            750.00),
(4,  'SUV compacta',  'Altura y comodidad para carretera y ciudad',                 980.00),
(5,  'SUV grande',    'Para grupos grandes o viajes con mucho equipaje',            1400.00),
(6,  'Minivan',       'Capacidad para 7 pasajeros, pensada para familias',          1300.00),
(7,  'Pickup',        'Camioneta de carga para trabajo o terracería',               1100.00),
(8,  'Lujo',          'Autos de gama alta para eventos o viajes de negocios',       2200.00),
(9,  'Deportivo',     'Para quien busca algo más emocionante al volante',           2500.00),
(10, 'Híbrido',       'Bajo consumo y menos emisiones',                             950.00);


-- ---------------------------------------------------------------------
--  SEGURO (10)
--  El 4 (robo) y el 10 (auto sustituto) nadie los ha contratado todavía.
-- ---------------------------------------------------------------------
INSERT INTO seguro (id_seguro, nombre, descripcion, costo_diario, deducible) VALUES
(1,  'Cobertura amplia',            'Daños al vehículo rentado por choque o volcadura',  120.00, 5000.00),
(2,  'Asistencia vial',             'Grúa, paso de corriente y cambio de llanta',         40.00,    0.00),
(3,  'Responsabilidad civil',       'Daños a terceros en sus bienes y personas',          90.00, 3000.00),
(4,  'Protección contra robo',      'Cubre el robo total del vehículo',                  100.00, 8000.00),
(5,  'Cristales y llantas',         'Reparación de cristales y llantas dañadas',          55.00,  500.00),
(6,  'Gastos médicos a ocupantes',  'Atención médica para quienes viajan en el auto',     70.00,    0.00),
(7,  'Cero deducible',              'Elimina el deducible en caso de siniestro',         150.00,    0.00),
(8,  'Asistencia legal',            'Apoyo de un abogado en caso de accidente',           60.00,    0.00),
(9,  'Protección de equipaje',      'Cubre pérdida o robo de equipaje dentro del auto',   45.00, 1000.00),
(10, 'Auto sustituto',              'Te damos otro auto si el tuyo ya no puede seguir',   85.00,    0.00);


-- ---------------------------------------------------------------------
--  CLIENTE (13)
--  La 13 (Isabel) todavía no ha rentado nada ni tiene licencia.
-- ---------------------------------------------------------------------
INSERT INTO cliente (id_cliente, nombre, apellido_paterno, apellido_materno, fecha_nacimiento, email, calle, numero, colonia, ciudad, codigo_postal, fecha_registro) VALUES
(1,  'Laura',        'Méndez',     'Ríos',      '1990-04-12', 'laura.mendez@correo.com',      'Calle Hidalgo',          '245',  'Centro',            'Morelia',         '58000', '2025-11-20 10:15:00'),
(2,  'Jorge',        'Hernández',  'Pérez',     '1985-09-03', 'jorge.hernandez@correo.com',   'Av. Acueducto',          '880',  'Chapultepec Norte', 'Morelia',         '58260', '2025-12-02 12:40:00'),
(3,  'Ana Sofía',    'Torres',     'Gómez',     '1998-01-27', 'ana.torres@correo.com',        'Calle Morelos',          '112',  'Centro',            'Uruapan',         '60000', '2026-01-15 09:05:00'),
(4,  'Miguel Ángel', 'Cruz',       'Vargas',    '1979-11-15', 'miguel.cruz@correo.com',       'Av. Camelinas',          '2040', 'Las Américas',      'Morelia',         '58270', '2026-01-28 17:30:00'),
(5,  'Daniela',      'Ortiz',      NULL,        '2001-06-30', 'daniela.ortiz@correo.com',     'Calle Allende',          '78',   'Centro',            'Zamora',          '59600', '2026-02-10 11:20:00'),
(6,  'Roberto',      'Castillo',   'Mendoza',   '1972-03-08', 'roberto.castillo@correo.com',  'Blvd. García de León',   '1500', 'Chapultepec Sur',   'Morelia',         '58260', '2026-03-01 14:00:00'),
(7,  'Fernanda',     'Reyes',      'Aguilar',   '1994-12-21', 'fernanda.reyes@correo.com',    'Calle Juárez',           '33',   'Centro',            'Pátzcuaro',       '61600', '2026-03-20 16:45:00'),
(8,  'Luis Fernando','Alvarado',   'Chávez',    '1988-07-19', 'luis.alvarado@correo.com',     'Calle Corregidora',      '410',  'Centro',            'Zitácuaro',       '61500', '2026-04-25 10:10:00'),
(9,  'Paola',        'Jiménez',    'Barrera',   '1996-02-14', 'paola.jimenez@correo.com',     'Av. Solidaridad',        '905',  'Misión del Valle',  'Morelia',         '58190', '2026-05-10 13:25:00'),
(10, 'Carlos Eduardo','Ramírez',   'Soto',      '1983-10-05', 'carlos.ramirez@correo.com',    'Calle Reforma',          '67',   'Centro',            'Sahuayo',         '59000', '2026-05-30 18:00:00'),
(11, 'Mariana',      'Domínguez',  'Lara',      '2003-08-09', 'mariana.dominguez@correo.com', 'Av. Lázaro Cárdenas',    '1220', 'Centro',            'Lázaro Cárdenas', '60950', '2026-06-28 15:35:00'),
(12, 'Héctor',       'Guzmán',     'Palacios',  '1968-05-23', 'hector.guzman@correo.com',     'Calle Nicolás Bravo',    '190',  'Centro',            'Uruapan',         '60000', '2026-08-01 09:50:00'),
(13, 'Isabel',       'Fuentes',    'Ramos',     '1992-09-17', 'isabel.fuentes@correo.com',    'Calle Vasco de Quiroga', '55',   'Centro',            'Morelia',         '58000', '2026-11-20 12:00:00');


-- ---------------------------------------------------------------------
--  EMPLEADO (12)
--  Los empleados 7, 10, 11 y 12 todavía no han atendido ningún contrato.
-- ---------------------------------------------------------------------
INSERT INTO empleado (id_empleado, nombre, apellido_paterno, apellido_materno, puesto, email, id_sucursal) VALUES
(1,  'Ricardo',  'Salgado',     'Mora',    'Gerente',         'ricardo.salgado@rentamich.mx',    1),
(2,  'Carlos',   'Ortega',      'Ruiz',    'Asesor de renta', 'carlos.ortega@rentamich.mx',      2),
(3,  'Patricia', 'Valdés',      'Núñez',   'Asesora de renta','patricia.valdes@rentamich.mx',    1),
(4,  'Andrés',   'Villalobos',  'Cano',    'Gerente',         'andres.villalobos@rentamich.mx',  3),
(5,  'Marta',    'Solís',       'Ibarra',  'Asesora de renta','marta.solis@rentamich.mx',        3),
(6,  'Jesús',    'Contreras',   'Peña',    'Asesor de renta', 'jesus.contreras@rentamich.mx',    4),
(7,  'Verónica', 'Lozano',      'Ávila',   'Gerente',         'veronica.lozano@rentamich.mx',    5),
(8,  'Emilio',   'Navarro',     'Duarte',  'Asesor de renta', 'emilio.navarro@rentamich.mx',     5),
(9,  'Sandra',   'Pacheco',     'Rojas',   'Asesora de renta','sandra.pacheco@rentamich.mx',     6),
(10, 'Tomás',    'Escobedo',    'Leyva',   'Asesor de renta', 'tomas.escobedo@rentamich.mx',     7),
(11, 'Gabriela', 'Montes',      'Ochoa',   'Asesora de renta','gabriela.montes@rentamich.mx',    8),
(12, 'Raúl',     'Cervantes',   'Tapia',   'Asesor de renta', 'raul.cervantes@rentamich.mx',     9);


-- ---------------------------------------------------------------------
--  VEHICULO (20)
--  Rentados ahorita: 6, 8 y 15 (tienen contrato activo).
--  En mantenimiento: 12.
--  Nunca rentados: 14, 17, 19 y 20.
-- ---------------------------------------------------------------------
INSERT INTO vehiculo (id_vehiculo, placas, marca, modelo, anio, color, kilometraje, estado, id_categoria, id_sucursal) VALUES
(1,  'NHA-101-A', 'Nissan',        'March',        2023, 'Blanco',   37600, 'disponible',    1, 1),
(2,  'CHV-205-B', 'Chevrolet',     'Aveo',         2022, 'Gris',     51200, 'disponible',    1, 2),
(3,  'ABC-123-A', 'Mazda',         '2',            2023, 'Rojo',     26500, 'disponible',    2, 2),
(4,  'KIA-330-C', 'Kia',           'Rio',          2024, 'Azul',     12900, 'disponible',    2, 3),
(5,  'VWV-410-D', 'Volkswagen',    'Jetta',        2023, 'Negro',    29640, 'disponible',    3, 1),
(6,  'TYC-518-E', 'Toyota',        'Corolla',      2024, 'Plata',    12300, 'rentado',       3, 4),
(7,  'XYZ-987-B', 'Honda',         'HR-V',         2023, 'Gris',     31300, 'disponible',    4, 1),
(8,  'MZC-640-F', 'Mazda',         'CX-30',        2024, 'Blanco',   16300, 'rentado',       4, 5),
(9,  'CHT-772-G', 'Chevrolet',     'Tahoe',        2022, 'Negro',    58950, 'disponible',    5, 3),
(10, 'FRX-815-H', 'Ford',          'Explorer',     2023, 'Azul',     28400, 'disponible',    5, 4),
(11, 'TYS-903-J', 'Toyota',        'Sienna',       2023, 'Blanco',   42300, 'disponible',    6, 2),
(12, 'HDO-014-K', 'Honda',         'Odyssey',      2022, 'Plata',    56700, 'mantenimiento', 6, 5),
(13, 'NSF-127-L', 'Nissan',        'Frontier',     2023, 'Rojo',     40100, 'disponible',    7, 6),
(14, 'FRG-239-M', 'Ford',          'Ranger',       2024, 'Gris',     22600, 'disponible',    7, 7),
(15, 'BMW-346-N', 'BMW',           'Serie 5',      2024, 'Negro',     8500, 'rentado',       8, 1),
(16, 'MBZ-458-P', 'Mercedes-Benz', 'Clase C',      2023, 'Blanco',   20000, 'disponible',    8, 4),
(17, 'FMS-561-R', 'Ford',          'Mustang',      2023, 'Amarillo', 16400, 'disponible',    9, 4),
(18, 'TYP-672-S', 'Toyota',        'Prius',        2024, 'Gris',     13100, 'disponible',   10, 3),
(19, 'BYD-784-T', 'BYD',           'Dolphin',      2024, 'Azul',      8900, 'disponible',   10, 8),
(20, 'KNR-896-U', 'Kia',           'Niro Híbrido', 2023, 'Blanco',   26700, 'disponible',   10, 9);


-- ---------------------------------------------------------------------
--  CLIENTE_TELEFONO (17)
-- ---------------------------------------------------------------------
INSERT INTO cliente_telefono (telefono, tipo, id_cliente) VALUES
('443-111-2233', 'celular', 1),
('443-555-9087', 'casa',    1),
('443-777-4410', 'celular', 2),
('452-118-3045', 'celular', 3),
('452-524-7761', 'casa',    3),
('443-209-6612', 'celular', 4),
('351-402-9983', 'celular', 5),
('443-360-1157', 'celular', 6),
('443-312-8840', 'trabajo', 6),
('434-107-2294', 'celular', 7),
('715-166-5530', 'celular', 8),
('443-291-7708', 'celular', 9),
('353-118-4426', 'celular', 10),
('353-532-9017', 'casa',    10),
('753-104-3381', 'celular', 11),
('452-199-6075', 'celular', 12),
('443-148-2290', 'celular', 13);


-- ---------------------------------------------------------------------
--  LICENCIA (12)
--  La del cliente 12 (Héctor) ya venció y la del 5 (Daniela) vence en
--  diciembre. La cliente 13 no tiene licencia registrada.
-- ---------------------------------------------------------------------
INSERT INTO licencia (id_licencia, numero, estado_emision, fecha_vencimiento, id_cliente) VALUES
(1,  'MICH-0001-26', 'Michoacán',         '2028-04-15', 1),
(2,  'MICH-0002-24', 'Michoacán',         '2027-09-03', 2),
(3,  'MICH-0003-25', 'Michoacán',         '2029-01-20', 3),
(4,  'JAL-4471-23',  'Jalisco',           '2027-11-15', 4),
(5,  'MICH-0005-22', 'Michoacán',         '2026-12-15', 5),
(6,  'MICH-0006-23', 'Michoacán',         '2028-03-08', 6),
(7,  'MICH-0007-25', 'Michoacán',         '2030-06-30', 7),
(8,  'MICH-0008-24', 'Michoacán',         '2027-07-19', 8),
(9,  'CDMX-8812-25', 'Ciudad de México',  '2029-02-14', 9),
(10, 'MICH-0010-23', 'Michoacán',         '2028-10-05', 10),
(11, 'MICH-0011-26', 'Michoacán',         '2031-08-09', 11),
(12, 'MICH-0012-21', 'Michoacán',         '2026-09-30', 12);


-- ---------------------------------------------------------------------
--  CONTRATO (21)
--  Cerrados: 1 al 8 y 10 al 18.  Cancelado: 9.  Activos: 19, 20 y 21.
--  El total de cada contrato = días * (tarifa + seguros contratados).
--  Los contratos 4 y 15 se devolvieron un día tarde, así que además
--  llevan una multa: 50% de la tarifa diaria por cada día de retraso
--  (375 pesos el contrato 4 y 650 el contrato 15).
-- ---------------------------------------------------------------------
INSERT INTO contrato (id_contrato, fecha_inicio, fecha_fin_prevista, fecha_devolucion, km_salida, km_regreso, tarifa_diaria, total, estado, id_cliente, id_vehiculo, id_empleado) VALUES
(1,  '2026-01-10', '2026-01-13', '2026-01-13', 24100, 24650,  650.00,  2430.00, 'cerrado',   1,  3, 2),
(2,  '2026-01-20', '2026-01-25', '2026-01-25', 28000, 28900,  980.00,  5500.00, 'cerrado',   2,  7, 3),
(3,  '2026-02-05', '2026-02-07', '2026-02-07', 35000, 35420,  450.00,   900.00, 'cerrado',   4,  1, 3),
(4,  '2026-02-14', '2026-02-17', '2026-02-18', 29000, 29640,  750.00,  3895.00, 'cerrado',   5,  5, 1),
(5,  '2026-03-08', '2026-03-15', '2026-03-15', 58000, 58950, 1400.00, 11690.00, 'cerrado',   6,  9, 4),
(6,  '2026-03-28', '2026-04-02', '2026-04-02', 12000, 12900,  650.00,  3725.00, 'cerrado',   7,  4, 5),
(7,  '2026-04-12', '2026-04-14', '2026-04-14', 50900, 51200,  450.00,   980.00, 'cerrado',   3,  2, 2),
(8,  '2026-05-01', '2026-05-06', '2026-05-06', 41500, 42300, 1300.00,  7450.00, 'cerrado',   8, 11, 2),
(9,  '2026-05-16', '2026-05-18', NULL,         20000, NULL,  2200.00,     0.00, 'cancelado', 9, 16, 6),
(10, '2026-06-05', '2026-06-10', '2026-06-10', 27500, 28400, 1400.00,  8050.00, 'cerrado',  10, 10, 6),
(11, '2026-06-20', '2026-06-23', '2026-06-23', 12500, 13100,  950.00,  3105.00, 'cerrado',   1, 18, 5),
(12, '2026-07-04', '2026-07-11', '2026-07-11', 39200, 40100, 1100.00,  8365.00, 'cerrado',  11, 13, 9),
(13, '2026-07-18', '2026-07-21', '2026-07-21', 30500, 31300,  980.00,  3420.00, 'cerrado',   2,  7, 3),
(14, '2026-08-09', '2026-08-12', '2026-08-12',  8000,  8500, 2200.00,  7410.00, 'cerrado',  12, 15, 1),
(15, '2026-08-22', '2026-08-29', '2026-08-30', 55400, 56700, 1300.00, 12090.00, 'cerrado',   4, 12, 8),
(16, '2026-09-10', '2026-09-14', '2026-09-14', 25800, 26500,  650.00,  2760.00, 'cerrado',   6,  3, 2),
(17, '2026-10-03', '2026-10-06', '2026-10-06', 37000, 37600,  450.00,  1620.00, 'cerrado',   5,  1, 1),
(18, '2026-10-24', '2026-10-31', '2026-10-31', 15200, 16300,  980.00,  7980.00, 'cerrado',   7,  8, 8),
(19, '2026-11-24', '2026-12-03', NULL,         12300, NULL,   750.00,  8190.00, 'activo',    3,  6, 6),
(20, '2026-11-26', '2026-12-06', NULL,          8500, NULL,  2200.00, 24700.00, 'activo',   10, 15, 1),
(21, '2026-11-27', '2026-12-02', NULL,         16300, NULL,   980.00,  5100.00, 'activo',    8,  8, 8);


-- ---------------------------------------------------------------------
--  CONTRATO_SEGURO (33)  - tabla pivote
--  El costo_diario_aplicado es lo que costaba el seguro ese día.
-- ---------------------------------------------------------------------
INSERT INTO contrato_seguro (id_contrato, id_seguro, costo_diario_aplicado) VALUES
(1, 1, 120.00), (1, 2,  40.00),
(2, 1, 120.00),
(4, 3,  90.00), (4, 2,  40.00),
(5, 1, 120.00), (5, 7, 150.00),
(6, 2,  40.00), (6, 5,  55.00),
(7, 2,  40.00),
(8, 1, 120.00), (8, 6,  70.00),
(10, 1, 120.00), (10, 3, 90.00),
(11, 2,  40.00), (11, 9, 45.00),
(12, 5,  55.00), (12, 2, 40.00),
(13, 1, 120.00), (13, 2, 40.00),
(14, 1, 120.00), (14, 7, 150.00),
(15, 6,  70.00), (15, 8, 60.00),
(16, 2,  40.00),
(17, 3,  90.00),
(18, 1, 120.00), (18, 2, 40.00),
(19, 1, 120.00), (19, 2, 40.00),
(20, 1, 120.00), (20, 7, 150.00),
(21, 2,  40.00);


-- ---------------------------------------------------------------------
--  PAGO (26)
--  Los contratos cerrados quedaron pagados completos. Los activos solo
--  traen anticipo. El contrato cancelado (9) no tiene pagos.
-- ---------------------------------------------------------------------
INSERT INTO pago (fecha, monto, metodo, id_contrato) VALUES
('2026-01-10 10:30:00',  1000.00, 'tarjeta',       1),
('2026-01-13 12:15:00',  1430.00, 'tarjeta',       1),
('2026-01-25 18:00:00',  5500.00, 'transferencia', 2),
('2026-02-07 11:20:00',   900.00, 'efectivo',      3),
('2026-02-14 09:45:00',  1500.00, 'tarjeta',       4),
('2026-02-18 13:10:00',  2395.00, 'tarjeta',       4),
('2026-03-08 10:00:00',  6000.00, 'transferencia', 5),
('2026-03-15 17:30:00',  5690.00, 'transferencia', 5),
('2026-04-02 12:00:00',  3725.00, 'efectivo',      6),
('2026-04-14 16:40:00',   980.00, 'efectivo',      7),
('2026-05-01 09:30:00',  7450.00, 'tarjeta',       8),
('2026-06-05 11:00:00',  4000.00, 'tarjeta',      10),
('2026-06-10 15:20:00',  4050.00, 'tarjeta',      10),
('2026-06-23 10:10:00',  3105.00, 'tarjeta',      11),
('2026-07-04 08:50:00',  8365.00, 'transferencia',12),
('2026-07-21 14:05:00',  3420.00, 'efectivo',     13),
('2026-08-09 12:30:00',  7410.00, 'tarjeta',      14),
('2026-08-22 10:15:00',  5000.00, 'tarjeta',      15),
('2026-08-30 19:00:00',  7090.00, 'tarjeta',      15),
('2026-09-14 13:45:00',  2760.00, 'efectivo',     16),
('2026-10-06 11:25:00',  1620.00, 'tarjeta',      17),
('2026-10-24 10:40:00',  3000.00, 'tarjeta',      18),
('2026-10-31 16:10:00',  4980.00, 'tarjeta',      18),
('2026-11-24 09:20:00',  4000.00, 'tarjeta',      19),
('2026-11-26 10:05:00', 12000.00, 'transferencia',20),
('2026-11-27 11:30:00',  2000.00, 'efectivo',     21);


-- ---------------------------------------------------------------------
--  Revisión rápida: cuántos registros quedaron en cada tabla
--  Esperado: 10, 10, 10, 13, 12, 20, 17, 12, 21, 33, 26
-- ---------------------------------------------------------------------
SELECT 'sucursal'         AS tabla, COUNT(*) AS registros FROM sucursal
UNION ALL SELECT 'categoria',        COUNT(*) FROM categoria
UNION ALL SELECT 'seguro',           COUNT(*) FROM seguro
UNION ALL SELECT 'cliente',          COUNT(*) FROM cliente
UNION ALL SELECT 'empleado',         COUNT(*) FROM empleado
UNION ALL SELECT 'vehiculo',         COUNT(*) FROM vehiculo
UNION ALL SELECT 'cliente_telefono', COUNT(*) FROM cliente_telefono
UNION ALL SELECT 'licencia',         COUNT(*) FROM licencia
UNION ALL SELECT 'contrato',         COUNT(*) FROM contrato
UNION ALL SELECT 'contrato_seguro',  COUNT(*) FROM contrato_seguro
UNION ALL SELECT 'pago',             COUNT(*) FROM pago;

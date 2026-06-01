-- =============================================
-- Script SQL Completo - Proyecto Femy
-- GA7-220501096-AA2-EV02
-- Autor: Jhon Eider Andrés García Botero
-- =============================================

CREATE DATABASE IF NOT EXISTS femy
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE femy;

-- Tabla cuenta
CREATE TABLE IF NOT EXISTS `cuenta` (
  `IDCuenta`          INT          NOT NULL AUTO_INCREMENT,
  `CorreoElectronico` VARCHAR(100) NOT NULL,
  `Contrasena`        VARCHAR(255) NOT NULL,
  `Estado`            ENUM('ACTIVA','INACTIVA') NOT NULL DEFAULT 'ACTIVA',
  PRIMARY KEY (`IDCuenta`),
  UNIQUE KEY `uq_correo` (`CorreoElectronico`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla usuaria
CREATE TABLE IF NOT EXISTS `usuaria` (
  `IDUsuaria`        INT         NOT NULL AUTO_INCREMENT,
  `IDCuenta`         INT         NOT NULL,
  `Nombre`           VARCHAR(50) NOT NULL,
  `Apellido`         VARCHAR(50) NOT NULL,
  `FechaNacimiento`  DATE        DEFAULT NULL,
  `Sexo`             CHAR(1)     DEFAULT 'F',
  PRIMARY KEY (`IDUsuaria`),
  CONSTRAINT `fk_usuaria_cuenta`
    FOREIGN KEY (`IDCuenta`) REFERENCES `cuenta`(`IDCuenta`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla ciclo_menstrual
CREATE TABLE IF NOT EXISTS `ciclo_menstrual` (
  `IDCiclo`          INT  NOT NULL AUTO_INCREMENT,
  `IDUsuaria`        INT  NOT NULL,
  `FechaInicio`      DATE NOT NULL,
  `FechaFin`         DATE DEFAULT NULL,
  `DuracionCiclo`    INT  DEFAULT 28,
  `DuracionPeriodo`  INT  DEFAULT 5,
  `Notas`            TEXT DEFAULT NULL,
  PRIMARY KEY (`IDCiclo`),
  CONSTRAINT `fk_ciclo_usuaria`
    FOREIGN KEY (`IDUsuaria`) REFERENCES `usuaria`(`IDUsuaria`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla sintoma (catálogo)
CREATE TABLE IF NOT EXISTS `sintoma` (
  `IDSintoma`   INT         NOT NULL AUTO_INCREMENT,
  `Nombre`      VARCHAR(80) NOT NULL,
  `Categoria`   VARCHAR(40) DEFAULT 'General',
  `Icono`       VARCHAR(10) DEFAULT '💊',
  PRIMARY KEY (`IDSintoma`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla registro_sintoma (usuaria-sintoma por día)
CREATE TABLE IF NOT EXISTS `registro_sintoma` (
  `IDRegistro`  INT  NOT NULL AUTO_INCREMENT,
  `IDUsuaria`   INT  NOT NULL,
  `IDSintoma`   INT  NOT NULL,
  `Fecha`       DATE NOT NULL,
  `Intensidad`  TINYINT DEFAULT 1 COMMENT '1=Leve 2=Moderado 3=Intenso',
  PRIMARY KEY (`IDRegistro`),
  CONSTRAINT `fk_reg_sint_usuaria`
    FOREIGN KEY (`IDUsuaria`) REFERENCES `usuaria`(`IDUsuaria`)
    ON DELETE CASCADE,
  CONSTRAINT `fk_reg_sint_sintoma`
    FOREIGN KEY (`IDSintoma`) REFERENCES `sintoma`(`IDSintoma`)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla recordatorio
CREATE TABLE IF NOT EXISTS `recordatorio` (
  `IDRecordatorio`  INT      NOT NULL AUTO_INCREMENT,
  `IDUsuaria`       INT      NOT NULL,
  `Tipo`            ENUM('INICIO_PERIODO','FIN_PERIODO','OVULACION','MEDICAMENTO','OTRO') NOT NULL,
  `Activo`          TINYINT(1) DEFAULT 1,
  `HoraNotificacion` TIME   DEFAULT '08:00:00',
  PRIMARY KEY (`IDRecordatorio`),
  CONSTRAINT `fk_recor_usuaria`
    FOREIGN KEY (`IDUsuaria`) REFERENCES `usuaria`(`IDUsuaria`)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Datos de prueba - síntomas
INSERT IGNORE INTO `sintoma` (IDSintoma, Nombre, Categoria, Icono) VALUES
(1,  'Cólicos / Dolor abdominal', 'Físico',    '🫁'),
(2,  'Dolor de cabeza / Migraña', 'Físico',    '🤕'),
(3,  'Fatiga o cansancio',        'Físico',    '😴'),
(4,  'Acné',                      'Físico',    '💢'),
(5,  'Sensibilidad en los senos', 'Físico',    '💜'),
(6,  'Dolor lumbar',              'Físico',    '🦴'),
(7,  'Problemas digestivos',      'Físico',    '🫄'),
(8,  'Cambios de humor',          'Emocional', '🌊'),
(9,  'Ansiedad',                  'Emocional', '😰'),
(10, 'Irritabilidad',             'Emocional', '😤'),
(11, 'Tristeza',                  'Emocional', '😢'),
(12, 'Flujo abundante',           'Menstrual', '💧'),
(13, 'Sangrado abundante',        'Menstrual', '🩸'),
(14, 'Insomnio',                  'Sueño',     '🌙'),
(15, 'Retención de líquidos',     'Físico',    '🔵');

-- Datos de prueba - cuenta y usuaria demo
INSERT IGNORE INTO `cuenta` (IDCuenta, CorreoElectronico, Contrasena, Estado)
VALUES (1, 'demo@femy.com', 'Demo1234', 'ACTIVA');

INSERT IGNORE INTO `usuaria` (IDUsuaria, IDCuenta, Nombre, Apellido, FechaNacimiento, Sexo)
VALUES (1, 1, 'Adriana', 'García', '1996-10-13', 'F');

-- Ciclo de prueba (inicio hace 10 días)
INSERT IGNORE INTO `ciclo_menstrual` (IDCiclo, IDUsuaria, FechaInicio, DuracionCiclo, DuracionPeriodo)
VALUES (1, 1, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 28, 5);

-- Recordatorios de prueba
INSERT IGNORE INTO `recordatorio` (IDUsuaria, Tipo, Activo)
VALUES (1, 'INICIO_PERIODO', 1),
       (1, 'FIN_PERIODO',    1),
       (1, 'OVULACION',      0);

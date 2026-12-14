-- =====================================================================
-- Actividad 1: DDL, DML y DQL - Biblioteca Campus (MySQL 8)
-- =====================================================================

-- =====================================================================
-- PARTE 1. DDL
-- =====================================================================

-- 1.1 Crear la base de datos y seleccionarla
DROP DATABASE IF EXISTS biblioteca_campus;   -- permite re-ejecutar el script
CREATE DATABASE biblioteca_campus;
USE biblioteca_campus;

-- 1.2 Tablas autor y libro (autor primero, porque libro depende de ella)
CREATE TABLE autor (
    id INT NOT NULL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    nacionalidad VARCHAR(50) NOT NULL
);

CREATE TABLE libro (
    id INT NOT NULL PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    genero VARCHAR(50) NOT NULL,
    anio INT NOT NULL,
    id_autor INT NOT NULL,
    FOREIGN KEY (id_autor) REFERENCES autor (id)
);

-- 1.3 Tabla socio SIN llave primaria; luego se agrega con ALTER TABLE
CREATE TABLE socio (
    id INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    programa VARCHAR(100) NOT NULL,
    telefono VARCHAR(10)
);

ALTER TABLE socio ADD PRIMARY KEY (id);

-- 1.4 Ampliar telefono a VARCHAR(15) para admitir el indicativo +57
ALTER TABLE socio MODIFY telefono VARCHAR(15);

-- 1.5 Agregar la columna ejemplares a libro (por defecto 1)
ALTER TABLE libro ADD COLUMN ejemplares INT NOT NULL DEFAULT 1;

-- 1.6 Tabla prestamo: AUTO_INCREMENT, fecha_devolucion admite NULL, dos FK
CREATE TABLE prestamo (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_libro INT NOT NULL,
    id_socio INT NOT NULL,
    fecha_prestamo  DATE NOT NULL,
    fecha_devolucion DATE NULL,
    FOREIGN KEY (id_libro) REFERENCES libro (id),
    FOREIGN KEY (id_socio) REFERENCES socio (id)
);

-- Verificación de la estructura
SHOW TABLES;
DESCRIBE autor;
DESCRIBE libro;
DESCRIBE socio;
DESCRIBE prestamo;

-- =====================================================================
-- PARTE 2. DML
-- =====================================================================

-- 2.1 INSERT (orden: autor -> libro -> socio -> prestamo)
INSERT INTO autor (id, nombre, nacionalidad) VALUES
    (1, 'Gabriel García Márquez', 'Colombiana'),
    (2, 'Julio Cortázar', 'Argentina'),
    (3, 'Carlos Fuentes', 'Mexicana'),
    (4, 'Isabel Allende', 'Chilena'),
    (5, 'Robert C. Martin', 'Estadounidense');

INSERT INTO libro (id, titulo, genero, anio, id_autor, ejemplares) VALUES
    (101, 'Cien años de soledad', 'Novela', 1967, 1, 3),
    (102, 'Rayuela',  'Novela', 1963, 2, 1),
    (103, 'La muerte de Artemio Cruz', 'Novela', 1962, 3, 1),
    (104, 'La casa de los espíritus', 'Novela', 1982, 4, 3),
    (105, 'El amor en los tiempos del cólera','Novela', 1985, 1, 1),
    (106, 'Crónica de una muerte anunciada', 'Novela', 1981, 1, 1),
    (107, 'Eva Luna', 'Novela', 1987, 4, 2),
    (108, 'Clean Code', 'Tecnología',  2008, 5, 4),
    (109, 'Clean Architecture', 'Tecnología',  2017, 5, 2);

INSERT INTO socio (id, nombre, programa, telefono) VALUES
    (1, 'Laura',  'Ingeniería de Sistemas', '3001112233'),
    (2, 'Carlos', 'Derecho', '3012223344'),
    (3, 'María',  'Medicina', '3023334455'),
    (4, 'Jorge',  'Administración', '3186665544'),
    (5, 'Sofía',  'Psicología', '3045556677'),
    (6, 'Andrés', 'Diseño Gráfico', '3056667788');

INSERT INTO prestamo (id, id_libro, id_socio, fecha_prestamo, fecha_devolucion) VALUES
    (1,  101, 1, '2026-09-01', '2026-09-10'),
    (2,  104, 3, '2026-09-05', '2026-09-15'),
    (3,  108, 1, '2026-10-01', NULL),
    (4,  103, 4, '2026-10-03', '2026-10-12'),
    (5,  102, 2, '2026-10-20', NULL),
    (6,  105, 5, '2026-10-22', '2026-11-02'),
    (7,  109, 3, '2026-10-28', '2026-11-08'),
    (8,  106, 4, '2026-11-02', NULL),
    (9,  101, 5, '2026-11-10', NULL),
    (10, 107, 6, '2026-09-20', '2026-09-30'),
    (11, 108, 2, '2026-11-18', NULL),
    (12, 104, 6, '2026-10-10', '2026-10-20');

-- 2.2 Carlos devolvió "Rayuela" (préstamo 5) el 2026-11-16
UPDATE prestamo
SET fecha_devolucion = '2026-11-16'
WHERE id = 5;

-- 2.3 Jorge (socio 4) registró su teléfono con indicativo
UPDATE socio
SET telefono = '+573186665544'
WHERE id = 4;

-- 2.4 Un ejemplar más de cada libro de Tecnología (una sola sentencia)
-- MySQL Workbench trae el "safe update mode" activado: bloquea UPDATE/DELETE
-- así que se desactiva solo para esta sentencia y se vuelve a activar.
SET SQL_SAFE_UPDATES = 0;

UPDATE libro
SET ejemplares = ejemplares + 1
WHERE genero = 'Tecnología';

SET SQL_SAFE_UPDATES = 1;

-- 2.5 Andrés (socio 6) se retira: primero sus préstamos, luego el socio
DELETE FROM prestamo WHERE id_socio = 6;
DELETE FROM socio WHERE id = 6;

-- Verificación del DML
SELECT * FROM autor;
SELECT * FROM libro;
SELECT * FROM socio;
SELECT * FROM prestamo;

-- =====================================================================
-- PARTE 3. DQL
-- =====================================================================

-- Q1. Libros publicados antes de 1980, del más antiguo al más reciente
--     Resultado esperado: 3 filas (1962, 1963, 1967)
SELECT *
FROM  libro
WHERE anio < 1980
ORDER BY anio ASC;

-- Q2. Novelas publicadas en 1980 o después
-- Resultado esperado: 4 filas
SELECT *
FROM libro
WHERE genero = 'Novela' AND anio >= 1980;

-- Q3. Libros que no son novelas o que tienen 3 ejemplares o más
--     Resultado esperado: 4 filas
SELECT *
FROM libro
WHERE NOT genero = 'Novela' OR ejemplares >= 3;

-- Q4. Préstamos pendientes por devolver
--     Resultado esperado: 4 filas (préstamos 3, 8, 9 y 11)
SELECT *
FROM prestamo
WHERE fecha_devolucion IS NULL;
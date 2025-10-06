-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 06-10-2025 a las 05:45:10
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `tarea2_laboratorio_sgi`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `GenerarVentasDePrueba` (IN `numero_de_ventas` INT)   BEGIN
    -- Declaramos las variables que usaremos.
    DECLARE i INT DEFAULT 0;                -- Contador para el bucle de ventas
    DECLARE j INT DEFAULT 0;                -- Contador para el bucle de detalles por venta
    DECLARE nueva_venta_id INT;             -- ID de la nueva venta creada
    DECLARE items_en_esta_venta INT;        -- Cuántos productos distintos tendrá esta venta (ej: 1 a 4)
    DECLARE producto_id_aleatorio VARCHAR(6); -- El ID del producto que vamos a vender
    DECLARE producto_precio DECIMAL(10, 2); -- El precio del producto seleccionado
    DECLARE producto_cantidad INT;          -- La cantidad que se venderá de ese producto
    DECLARE total_de_la_venta DECIMAL(10, 2);-- El total acumulado de la venta
    DECLARE fecha_aleatoria DATE;           -- Una fecha aleatoria para la venta

    -- Bucle principal: se repetirá para cada venta que queramos crear.
    WHILE i < numero_de_ventas DO
        
        -- 1. CREAR LA VENTA PRINCIPAL
        -- Generamos una fecha aleatoria dentro de los últimos 365 días.
        SET fecha_aleatoria = NOW() - INTERVAL FLOOR(RAND() * 365) DAY;
        
        -- Insertamos el registro en la tabla 'venta' con un total inicial de 0.
        INSERT INTO venta (Total_venta, fecha) VALUES (0, fecha_aleatoria);
        
        -- Obtenemos el ID de la venta que acabamos de crear.
        SET nueva_venta_id = LAST_INSERT_ID();
        SET total_de_la_venta = 0;

        -- 2. AÑADIR DETALLES A ESA VENTA
        -- Decidimos aleatoriamente cuántos productos distintos tendrá esta venta (entre 1 y 4).
        SET items_en_esta_venta = FLOOR(1 + RAND() * 4);
        SET j = 0;
        
        -- Bucle secundario: se repetirá para cada producto dentro de la misma venta.
        WHILE j < items_en_esta_venta DO
        
            -- Seleccionamos un producto al azar del inventario que tenga stock.
            -- Excluimos las plumillas (ID 000010) para que las ventas no sean de $1.
            SELECT Id_inventario, Costo INTO producto_id_aleatorio, producto_precio
            FROM inventario 
            WHERE stock > 0 AND Id_inventario != '000010'
            ORDER BY RAND() 
            LIMIT 1;

            -- Decidimos aleatoriamente si se vende 1 o 2 unidades de ese producto.
            SET producto_cantidad = FLOOR(1 + RAND() * 2);

            -- Insertamos el registro en la tabla 'detalle_venta'.
            INSERT INTO detalle_venta (Id_venta, Id_inventario, cantidad, precio_unitario)
            VALUES (nueva_venta_id, producto_id_aleatorio, producto_cantidad, producto_precio);

            -- Actualizamos el stock en el inventario.
            UPDATE inventario SET stock = stock - producto_cantidad WHERE Id_inventario = producto_id_aleatorio;

            -- Acumulamos el subtotal en nuestra variable de total.
            SET total_de_la_venta = total_de_la_venta + (producto_cantidad * producto_precio);

            SET j = j + 1;
        END WHILE;

        -- 3. ACTUALIZAR EL TOTAL FINAL DE LA VENTA
        -- Una vez añadidos todos los productos, actualizamos el total en la tabla 'venta'.
        UPDATE venta SET Total_venta = total_de_la_venta WHERE Id_venta = nueva_venta_id;

        SET i = i + 1;
    END WHILE;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_venta`
--

CREATE TABLE `detalle_venta` (
  `id` int(6) NOT NULL,
  `Id_venta` int(11) NOT NULL,
  `Id_inventario` varchar(6) NOT NULL,
  `cantidad` int(6) NOT NULL,
  `precio_unitario` int(15) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `detalle_venta`
--

INSERT INTO `detalle_venta` (`id`, `Id_venta`, `Id_inventario`, `cantidad`, `precio_unitario`) VALUES
(2, 2, '000001', 1, 600),
(3, 3, '000005', 2, 1200),
(6, 4, '000005', 3, 1200),
(11, 5, '000009', 2, 22),
(12, 6, '000005', 2, 1200),
(14, 7, '000001', 2, 600),
(16, 8, '000005', 1, 1200),
(18, 9, '000009', 3, 22),
(19, 10, '000001', 5, 600),
(21, 11, '000002', 1, 900);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `inventario`
--

CREATE TABLE `inventario` (
  `Id_inventario` varchar(6) NOT NULL,
  `Item` text NOT NULL,
  `stock` int(10) NOT NULL,
  `Costo` int(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `inventario`
--

INSERT INTO `inventario` (`Id_inventario`, `Item`, `stock`, `Costo`) VALUES
('000001', 'Fender Stratocaster', 9, 600),
('000002', 'Fender Jaguar', 8, 900),
('000003', 'Fender Jazzmaster', 7, 900),
('000004', 'Fender Jazzmaster Baritone', 8, 950),
('000005', 'Gibson Les Paul', 6, 1200),
('000006', 'Gibson SG', 2, 1500),
('000007', 'Jackson Kelly', 7, 500),
('000008', 'Ibanez RG 7 Strings', 1, 400),
('000009', 'D\'Addario Pro Arté High Tension Carbon Strings EJ46FF', 32, 22),
('000010', 'Plumilla Dunlop Jazz III', 999999, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta`
--

CREATE TABLE `venta` (
  `Id_venta` int(11) NOT NULL,
  `Total_venta` int(50) NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `venta`
--

INSERT INTO `venta` (`Id_venta`, `Total_venta`, `fecha`) VALUES
(2, 1200, '2024-11-12 21:56:48'),
(3, 3222, '2025-06-13 20:55:11'),
(4, 2850, '2025-09-20 22:35:20'),
(5, 4794, '2024-12-02 01:02:02'),
(6, 2700, '2024-12-08 15:52:17'),
(7, 1400, '2025-03-03 13:36:43'),
(8, 1000, '2025-08-19 12:10:03'),
(9, 66, '2024-11-30 16:22:09'),
(10, 3000, '2025-08-03 12:13:05'),
(11, 1900, '2024-12-14 18:59:57');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `detalle_venta`
--
ALTER TABLE `detalle_venta`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `inventario`
--
ALTER TABLE `inventario`
  ADD PRIMARY KEY (`Id_inventario`);

--
-- Indices de la tabla `venta`
--
ALTER TABLE `venta`
  ADD PRIMARY KEY (`Id_venta`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `detalle_venta`
--
ALTER TABLE `detalle_venta`
  MODIFY `id` int(6) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

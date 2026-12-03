CREATE DATABASE BD_FinanCore;
GO
USE BD_FinanCore;
GO

-- 1. Tabla de Usuarios del Sistema (Ejecutivos y Clientes)
CREATE TABLE tb_usuarios (
    id_usuario INT IDENTITY(1,1) PRIMARY KEY,
    username NVARCHAR(50) NOT NULL UNIQUE,
    password_hash NVARCHAR(255) NOT NULL,
    nombre_completo NVARCHAR(120) NOT NULL,
    rol VARCHAR(20) NOT NULL CHECK (rol IN ('EJECUTIVO', 'CLIENTE')),
    id_cliente INT NULL , -- Nulo si es empleado del banco
    estado BIT NOT NULL DEFAULT 1
);
-- 2. Tabla de Clientes del Banco
CREATE TABLE tb_clientes (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    dni CHAR(8) NOT NULL UNIQUE,
    nombres NVARCHAR(80) NOT NULL,
    apellidos NVARCHAR(80) NOT NULL,
    email NVARCHAR(100) NOT NULL UNIQUE,
    telefono VARCHAR(15) NULL,
    score_crediticio INT NOT NULL DEFAULT 700 CHECK (score_crediticio BETWEEN 0 AND 1000),
    fecha_registro DATETIME NOT NULL DEFAULT GETDATE(),
    estado BIT NOT NULL DEFAULT 1
);
ALTER TABLE tb_usuarios
ADD CONSTRAINT FK_Usuarios_Clientes FOREIGN KEY (id_cliente) REFERENCES tb_clientes(id_cliente);

-- 3. Tabla de Cuentas Bancarias
CREATE TABLE tb_cuentas (
    id_cuenta INT IDENTITY(1,1) PRIMARY KEY,
    numero_cuenta VARCHAR(20) NOT NULL UNIQUE,
    id_cliente INT NOT NULL,
    tipo_cuenta VARCHAR(20) NOT NULL CHECK (tipo_cuenta IN ('AHORROS', 'CORRIENTE')),
    moneda CHAR(3) NOT NULL CHECK (moneda IN ('PEN', 'USD')),
    saldo_actual DECIMAL(18,2) NOT NULL DEFAULT 0.00 CHECK (saldo_actual >= 0),
    fecha_apertura DATETIME NOT NULL DEFAULT GETDATE(),
    estado VARCHAR(15) NOT NULL DEFAULT 'ACTIVA' CHECK (estado IN ('ACTIVA', 'BLOQUEADA', 'CERRADA')),
    CONSTRAINT FK_Cuentas_Clientes FOREIGN KEY (id_cliente) REFERENCES tb_clientes(id_cliente)
);

-- 4. Tabla de Movimientos (Auditoría y Trazabilidad)
CREATE TABLE tb_movimientos (
    id_movimiento INT IDENTITY(1,1) PRIMARY KEY,
    codigo_operacion VARCHAR(20) NOT NULL UNIQUE,
    id_cuenta_origen INT NULL,  -- NULL en depósitos en efectivo
    id_cuenta_destino INT NULL, -- NULL en retiros en efectivo
    tipo_operacion VARCHAR(20) NOT NULL CHECK (tipo_operacion IN ('DEPOSITO', 'RETIRO', 'TRANSFERENCIA', 'DESEMBOLSO', 'PAGO_CUOTA')),
    monto DECIMAL(18,2) NOT NULL CHECK (monto > 0),
    glosa VARCHAR(200) NULL,
    fecha_hora DATETIME NOT NULL DEFAULT GETDATE(),
    id_usuario_registro INT NOT NULL,
    CONSTRAINT FK_Mov_CuentaOrigen FOREIGN KEY (id_cuenta_origen) REFERENCES tb_cuentas(id_cuenta),
    CONSTRAINT FK_Mov_CuentaDestino FOREIGN KEY (id_cuenta_destino) REFERENCES tb_cuentas(id_cuenta),
    CONSTRAINT FK_Mov_Usuario FOREIGN KEY (id_usuario_registro) REFERENCES tb_usuarios(id_usuario)
);

-- 5. Tabla de Préstamos
CREATE TABLE tb_prestamos (
    id_prestamo INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_cuenta_desembolso INT NOT NULL,
    monto_capital DECIMAL(18,2) NOT NULL CHECK (monto_capital >= 500),
    tasa_interes_mensual DECIMAL(5,2) NOT NULL, -- Ejemplo: 2.50 (%)
    plazo_meses INT NOT NULL CHECK (plazo_meses BETWEEN 1 AND 60),
    monto_total_pagar DECIMAL(18,2) NOT NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'PENDIENTE' CHECK (estado IN ('PENDIENTE', 'APROBADO', 'RECHAZADO', 'CANCELADO')),
    fecha_solicitud DATETIME NOT NULL DEFAULT GETDATE(),
    fecha_aprobacion DATETIME NULL,
    CONSTRAINT FK_Prestamos_Clientes FOREIGN KEY (id_cliente) REFERENCES tb_clientes(id_cliente),
    CONSTRAINT FK_Prestamos_Cuentas FOREIGN KEY (id_cuenta_desembolso) REFERENCES tb_cuentas(id_cuenta)
);

-- 6. Tabla de Cronograma de Cuotas
CREATE TABLE tb_cuotas (
    id_cuota INT IDENTITY(1,1) PRIMARY KEY,
    id_prestamo INT NOT NULL,
    numero_cuota INT NOT NULL,
    monto_cuota DECIMAL(18,2) NOT NULL,
    fecha_vencimiento DATE NOT NULL,
    fecha_pago DATETIME NULL,
    estado VARCHAR(15) NOT NULL DEFAULT 'PENDIENTE' CHECK (estado IN ('PENDIENTE', 'PAGADA', 'VENCIDA')),
    CONSTRAINT FK_Cuotas_Prestamos FOREIGN KEY (id_prestamo) REFERENCES tb_prestamos(id_prestamo)
);
GO
--==========================--Datos de prueba--==============================--
USE BD_FinanCore;
GO

INSERT INTO tb_clientes (dni, nombres, apellidos, email, telefono, score_crediticio)
VALUES 
('71234567', 'Carlos Alberto', 'Mendoza Ríos', 'cmendoza@correo.com', '987654321', 820),
('72345678', 'Lucía Fernanda', 'Quispe Salazar', 'lquispe@correo.com', '912345678', 650);

INSERT INTO tb_usuarios (username, password_hash, nombre_completo, rol, id_cliente)
VALUES 
('admin', '123456', 'Kiliam Mbappe (Ejecutivo)', 'EJECUTIVO', NULL),
('cmendoza', '123456', 'Cristiano Ronaldo', 'CLIENTE', 1);

INSERT INTO tb_cuentas (numero_cuenta, id_cliente, tipo_cuenta, moneda, saldo_actual)
VALUES 
('191-00018420-0-01', 1, 'CORRIENTE', 'PEN', 14850.00),
('191-00013110-1-02', 1, 'AHORROS', 'USD', 3200.00),
('191-00029910-0-01', 2, 'AHORROS', 'PEN', 1500.00);
GO
--==============================-Procedimientos almacenado-==============================================--

CREATE PROCEDURE usp_RegistrarTransferencia
    @id_cuenta_origen INT,
    @numero_cuenta_destino VARCHAR(20),
    @monto DECIMAL(18,2),
    @glosa VARCHAR(200),
    @id_usuario INT,
    @mensaje VARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @id_cuenta_destino INT;
        DECLARE @moneda_origen CHAR(3);
        DECLARE @moneda_destino CHAR(3);
        DECLARE @saldo_origen DECIMAL(18,2);
        DECLARE @estado_origen VARCHAR(15);
        DECLARE @estado_destino VARCHAR(15);

        -- 1. Validar cuenta origen (con bloqueo de fila UPDLOCK para concurrencia)
        SELECT @saldo_origen = saldo_actual, @moneda_origen = moneda, @estado_origen = estado
        FROM tb_cuentas WITH (UPDLOCK)
        WHERE id_cuenta = @id_cuenta_origen;

        IF @estado_origen IS NULL OR @estado_origen <> 'ACTIVA'
        BEGIN
            RAISERROR('La cuenta de origen no existe o no está activa.', 16, 1);
        END

        -- 2. Validar cuenta destino
        SELECT @id_cuenta_destino = id_cuenta, @moneda_destino = moneda, @estado_destino = estado
        FROM tb_cuentas WITH (UPDLOCK)
        WHERE numero_cuenta = @numero_cuenta_destino;

        IF @id_cuenta_destino IS NULL OR @estado_destino <> 'ACTIVA'
        BEGIN
            RAISERROR('La cuenta de destino no existe o no está activa.', 16, 1);
        END

        IF @id_cuenta_origen = @id_cuenta_destino
        BEGIN
            RAISERROR('No se puede transferir a la misma cuenta de origen.', 16, 1);
        END

        IF @moneda_origen <> @moneda_destino
        BEGIN
            RAISERROR('Ambas cuentas deben tener la misma moneda para transferencias directas.', 16, 1);
        END

        IF @saldo_origen < @monto
        BEGIN
            RAISERROR('Saldo insuficiente para realizar la operación.', 16, 1);
        END

        -- 3. Ejecutar débito y crédito
        UPDATE tb_cuentas SET saldo_actual = saldo_actual - @monto WHERE id_cuenta = @id_cuenta_origen;
        UPDATE tb_cuentas SET saldo_actual = saldo_actual + @monto WHERE id_cuenta = @id_cuenta_destino;

        -- 4. Registrar asiento de movimiento
        DECLARE @cod_op VARCHAR(20) = 'TRF-' + RIGHT('000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000 AS VARCHAR(6)), 6);

        INSERT INTO tb_movimientos (codigo_operacion, id_cuenta_origen, id_cuenta_destino, tipo_operacion, monto, glosa, id_usuario_registro)
        VALUES (@cod_op, @id_cuenta_origen, @id_cuenta_destino, 'TRANSFERENCIA', @monto, @glosa, @id_usuario);

        COMMIT TRANSACTION;
        SET @mensaje = 'OK: Transferencia realizada con código ' + @cod_op;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @mensaje = 'ERROR: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

CREATE PROCEDURE usp_ListarMovimientosPaginado
    @tipo_operacion VARCHAR(20) = NULL,
    @pagina INT = 1,
    @tamano_pagina INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @offset INT = (@pagina - 1) * @tamano_pagina;

    SELECT 
        m.id_movimiento,
        m.codigo_operacion,
        m.tipo_operacion,
        m.monto,
        m.glosa,
        m.fecha_hora,
        ISNULL(co.numero_cuenta, 'VENTANILLA') AS cuenta_origen,
        ISNULL(cd.numero_cuenta, 'VENTANILLA') AS cuenta_destino,
        ISNULL(co.moneda, cd.moneda) AS moneda
    FROM tb_movimientos m
    LEFT JOIN tb_cuentas co ON m.id_cuenta_origen = co.id_cuenta
    LEFT JOIN tb_cuentas cd ON m.id_cuenta_destino = cd.id_cuenta
    WHERE (@tipo_operacion IS NULL OR @tipo_operacion = '' OR m.tipo_operacion = @tipo_operacion)
    ORDER BY m.fecha_hora DESC
    OFFSET @offset ROWS
    FETCH NEXT @tamano_pagina ROWS ONLY;
END;
GO


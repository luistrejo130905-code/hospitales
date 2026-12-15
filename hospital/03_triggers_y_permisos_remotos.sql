-- ============================================================================
-- 03_triggers_y_permisos_remotos.sql
-- Entorno de ejecución: Nodos remotos en Supabase
-- IMPORTANTE: Ejecutar ÚNICAMENTE la sección correspondiente en cada proyecto
--             de Supabase (no ejecutar todo junto en un solo servidor).
-- ============================================================================

-- ============================================================================
-- SECCIÓN A: SUPABASE - HOSPITAL IXTAPALUCA
-- ============================================================================

-- 1. Rol y permisos base para FDW
CREATE ROLE fdw_ixtapaluca WITH LOGIN PASSWORD '12345!';

GRANT CONNECT ON DATABASE postgres TO fdw_ixtapaluca;
GRANT USAGE ON SCHEMA public TO fdw_ixtapaluca;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO fdw_ixtapaluca;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fdw_ixtapaluca;

ALTER TABLE public.pacientes DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.especialidades DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicos DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.consultas DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicamentos DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.tratamientos DISABLE ROW LEVEL SECURITY;

-- 2. Tabla de auditoría de pacientes
CREATE TABLE IF NOT EXISTS public.auditoria_pacientes (
    id_auditoria BIGSERIAL PRIMARY KEY,
    id_paciente BIGINT NOT NULL,
    nombre_completo TEXT NOT NULL,
    accion TEXT DEFAULT 'INSERT',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_bd TEXT DEFAULT CURRENT_USER
);

ALTER TABLE public.auditoria_pacientes DISABLE ROW LEVEL SECURITY;

-- 3. Función y trigger de auditoría
CREATE OR REPLACE FUNCTION public.fn_auditar_nuevo_paciente()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.auditoria_pacientes (id_paciente, nombre_completo)
    VALUES (NEW.id_paciente, NEW.nombre || ' ' || NEW.apellidos);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_auditoria_pacientes ON public.pacientes;
CREATE TRIGGER trg_auditoria_pacientes
AFTER INSERT ON public.pacientes
FOR EACH ROW
EXECUTE FUNCTION public.fn_auditar_nuevo_paciente();

-- 4. Permisos sobre la tabla de auditoría y secuencias
GRANT ALL PRIVILEGES ON TABLE public.auditoria_pacientes TO fdw_ixtapaluca;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fdw_ixtapaluca;


-- ============================================================================
-- SECCIÓN B: SUPABASE - HOSPITAL VALLE DE CHALCO
-- ============================================================================

-- 1. Rol y permisos base para FDW
CREATE ROLE fdw_chalco WITH LOGIN PASSWORD '12345';

GRANT CONNECT ON DATABASE postgres TO fdw_chalco;
GRANT USAGE ON SCHEMA public TO fdw_chalco;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO fdw_chalco;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fdw_chalco;

ALTER TABLE public.pacientes DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.especialidades DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicos DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.consultas DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicamentos DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.tratamientos DISABLE ROW LEVEL SECURITY;

-- 2. Tabla de historial de cambios de estatus
CREATE TABLE IF NOT EXISTS public.historial_estatus_consultas (
    id_historial BIGSERIAL PRIMARY KEY,
    id_consulta BIGINT NOT NULL,
    estatus_anterior TEXT NOT NULL,
    estatus_nuevo TEXT NOT NULL,
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_bd TEXT DEFAULT CURRENT_USER
);

ALTER TABLE public.historial_estatus_consultas DISABLE ROW LEVEL SECURITY;

-- 3. Función y trigger de historial
CREATE OR REPLACE FUNCTION public.fn_historial_estatus_consulta()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.estatus IS DISTINCT FROM NEW.estatus THEN
        INSERT INTO public.historial_estatus_consultas (id_consulta, estatus_anterior, estatus_nuevo)
        VALUES (NEW.id_consulta, OLD.estatus, NEW.estatus);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_historial_estatus_consultas ON public.consultas;
CREATE TRIGGER trg_historial_estatus_consultas
AFTER UPDATE OF estatus ON public.consultas
FOR EACH ROW
EXECUTE FUNCTION public.fn_historial_estatus_consulta();

-- 4. Permisos sobre la tabla de historial y secuencias
GRANT ALL PRIVILEGES ON TABLE public.historial_estatus_consultas TO fdw_chalco;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fdw_chalco;


-- ============================================================================
-- SECCIÓN C: SUPABASE - HOSPITAL AMECAMECA
-- ============================================================================

-- 1. Rol y permisos base para FDW
CREATE ROLE fdw_amecameca WITH LOGIN PASSWORD '12345';

GRANT CONNECT ON DATABASE postgres TO fdw_amecameca;
GRANT USAGE ON SCHEMA public TO fdw_amecameca;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO fdw_amecameca;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fdw_amecameca;

ALTER TABLE public.pacientes DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.especialidades DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicos DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.consultas DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicamentos DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.tratamientos DISABLE ROW LEVEL SECURITY;

-- 2. Función y trigger para descuento automático de inventario
CREATE OR REPLACE FUNCTION public.fn_descontar_inventario()
RETURNS TRIGGER AS $$
DECLARE
    stock_actual INTEGER;
BEGIN
    SELECT existencia INTO stock_actual
    FROM public.medicamentos
    WHERE id_medicamento = NEW.id_medicamento;

    IF stock_actual IS NULL THEN
        RAISE EXCEPTION 'El medicamento ID % no existe.', NEW.id_medicamento;
    END IF;

    IF stock_actual < NEW.cantidad THEN
        RAISE EXCEPTION 'Existencia insuficiente para el medicamento ID %. Disponible: %, solicitado: %',
            NEW.id_medicamento, stock_actual, NEW.cantidad;
    END IF;

    UPDATE public.medicamentos
    SET existencia = existencia - NEW.cantidad
    WHERE id_medicamento = NEW.id_medicamento;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_descontar_medicamento ON public.tratamientos;
CREATE TRIGGER trg_descontar_medicamento
AFTER INSERT ON public.tratamientos
FOR EACH ROW
EXECUTE FUNCTION public.fn_descontar_inventario();

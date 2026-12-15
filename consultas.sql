--Vista 1 pacientes globales
CREATE OR REPLACE VIEW public.pacientes_global AS
SELECT 'Hospital Central Chalco'::text AS hospital,
    id_paciente, nombre, apellidos, fecha_nacimiento, sexo, telefono, direccion, tipo_sangre, fecha_registro
FROM public.pacientes
UNION ALL
SELECT 'Hospital Ixtapaluca'::text AS hospital,
    id_paciente, nombre, apellidos, fecha_nacimiento, sexo, telefono, direccion, tipo_sangre, fecha_registro
FROM esquema_ixtapaluca.pacientes
UNION ALL
SELECT 'Hospital Valle de Chalco'::text AS hospital,
    id_paciente, nombre, apellidos, fecha_nacimiento, sexo, telefono, direccion, tipo_sangre, fecha_registro
FROM esquema_valle_chalco.pacientes
UNION ALL
SELECT 'Hospital Amecameca'::text AS hospital,
    id_paciente, nombre, apellidos, fecha_nacimiento, sexo, telefono, direccion, tipo_sangre, fecha_registro
FROM esquema_amecameca.pacientes;

--Vista 2 medicos_global
CREATE OR REPLACE VIEW public.medicos_global AS
SELECT 'Hospital Central Chalco'::text AS hospital,
    id_medico, nombre, aprellidos AS apellidos, cedula_profesional, id_especialidad, telefono, correo, estatus
FROM public.medicos
UNION ALL
SELECT 'Hospital Ixtapaluca'::text AS hospital,
    id_medico, nombre, aprellidos AS apellidos, cedula_profesional, id_especialidad, telefono, correo, estatus
FROM esquema_ixtapaluca.medicos
UNION ALL
SELECT 'Hospital Valle de Chalco'::text AS hospital,
    id_medico, nombre, aprellidos AS apellidos, cedula_profesional, id_especialidad, telefono, correo, estatus
FROM esquema_valle_chalco.medicos
UNION ALL
SELECT 'Hospital Amecameca'::text AS hospital,
    id_medico, nombre, aprellidos AS apellidos, cedula_profesional, id_especialidad, telefono, correo, estatus
FROM esquema_amecameca.medicos;

--Vista 3 especialidades_global
CREATE OR REPLACE VIEW public.especialidades_global AS
SELECT 'Hospital Central Chalco'::text AS hospital,
    id_especialidad, nombre_especialidad, descripcion
FROM public.especialidades
UNION ALL
SELECT 'Hospital Ixtapaluca'::text AS hospital,
    id_especialidad, nombre_especialidad, descripcion
FROM esquema_ixtapaluca.especialidades
UNION ALL
SELECT 'Hospital Valle de Chalco'::text AS hospital,
    id_especialidad, nombre_especialidad, descripcion
FROM esquema_valle_chalco.especialidades
UNION ALL
SELECT 'Hospital Amecameca'::text AS hospital,
    id_especialidad, nombre_especialidad, descripcion
FROM esquema_amecameca.especialidades;

--vista 4 consultas_global
CREATE OR REPLACE VIEW public.consultas_global AS
SELECT 'Hospital Central Chalco'::text AS hospital,
    id_consulta, id_paciente, id_medico, fecha_consulta, hora_consulta, motivo_consulta, diagnostico, costo_consulta, estatus
FROM public.consultas
UNION ALL
SELECT 'Hospital Ixtapaluca'::text AS hospital,
    id_consulta, id_paciente, id_medico, fecha_consulta, hora_consulta, motivo_consulta, diagnostico, costo_consulta, estatus
FROM esquema_ixtapaluca.consultas
UNION ALL
SELECT 'Hospital Valle de Chalco'::text AS hospital,
    id_consulta, id_paciente, id_medico, fecha_consulta, hora_consulta, motivo_consulta, diagnostico, costo_consulta, estatus
FROM esquema_valle_chalco.consultas
UNION ALL
SELECT 'Hospital Amecameca'::text AS hospital,
    id_consulta, id_paciente, id_medico, fecha_consulta, hora_consulta, motivo_consulta, diagnostico, costo_consulta, estatus
FROM esquema_amecameca.consultas;

--vista 5 medicamentos_global
CREATE OR REPLACE VIEW public.medicamentos_global AS
SELECT 'Hospital Central Chalco'::text AS hospital,
    id_medicamento, nombre_medicamento, descripcion, presentacion, existencia, precio, fecha_caducidad
FROM public.medicamentos
UNION ALL
SELECT 'Hospital Ixtapaluca'::text AS hospital,
    id_medicamento, nombre_medicamento, descripcion, presentacion, existencia, precio, fecha_caducidad
FROM esquema_ixtapaluca.medicamentos
UNION ALL
SELECT 'Hospital Valle de Chalco'::text AS hospital,
    id_medicamento, nombre_medicamento, descripcion, presentacion, existencia, precio, fecha_caducidad
FROM esquema_valle_chalco.medicamentos
UNION ALL
SELECT 'Hospital Amecameca'::text AS hospital,
    id_medicamento, nombre_medicamento, descripcion, presentacion, existencia, precio, fecha_caducidad
FROM esquema_amecameca.medicamentos;

-- Vista 6 tratamientos_global
CREATE OR REPLACE VIEW public.tratamientos_global AS
SELECT 'Hospital Central Chalco'::text AS hospital,
    id_tratamiento, id_consulta, id_medicamento, dosis, frecuencia, duracion_dias, cantidad, indicaciones
FROM public.tratamientos
UNION ALL
SELECT 'Hospital Ixtapaluca'::text AS hospital,
    id_tratamiento, id_consulta, id_medicamento, dosis, frecuencia, duracion_dias, cantidad, indicaciones
FROM esquema_ixtapaluca.tratamientos
UNION ALL
SELECT 'Hospital Valle de Chalco'::text AS hospital,
    id_tratamiento, id_consulta, id_medicamento, dosis, frecuencia, duracion_dias, cantidad, indicaciones
FROM esquema_valle_chalco.tratamientos
UNION ALL
SELECT 'Hospital Amecameca'::text AS hospital,
    id_tratamiento, id_consulta, id_medicamento, dosis, frecuencia, duracion_dias, cantidad, indicaciones
FROM esquema_amecameca.tratamientos;

-- comprobacion de vistas
SELECT * FROM public.pacientes_global LIMIT 10;
SELECT * FROM public.medicos_global LIMIT 10;
SELECT * FROM public.especialidades_global LIMIT 10;
SELECT * FROM public.consultas_global LIMIT 10;
SELECT * FROM public.medicamentos_global LIMIT 10;
SELECT * FROM public.tratamientos_global LIMIT 10;


--consultas federadas

-- cantidad total de pacientes registrados en toda la red hospitalaria
SELECT COUNT(*) AS total_pacientes_red
FROM public.pacientes_global;

-- cantidad de pacientes registrados por hospital
SELECT hospital, COUNT(*) AS total_pacientes
FROM public.pacientes_global
GROUP BY hospital
ORDER BY hospital;

-- consulta de cantidad de medicos activos por hospital
SELECT hospital, COUNT(*) AS total_medicos_activos
FROM public.medicos_global
WHERE estatus = 'Activo'
GROUP BY hospital
ORDER BY hospital;

-- consulta costo promedio de consultas medicas por hospital
SELECT hospital, AVG(costo_consulta) AS costo_promedio_consulta
FROM public.consultas_global
GROUP BY hospital
ORDER BY hospital;

-- consulta para identificar el medicamento con el precio mas alto de toda la red hospitalaria
SELECT hospital, nombre_medicamento, precio
FROM public.medicamentos_global
ORDER BY precio DESC
LIMIT 1;

-- consulta para mostrar el nombre de cada medico junto con su especialidad y hospital al que pertenece
SELECT 
    m.hospital,
    m.nombre || ' ' || m.apellidos AS medico,
    e.nombre_especialidad AS especialidad
FROM public.medicos_global m
JOIN public.especialidades_global e
    ON m.id_especialidad = e.id_especialidad
    AND m.hospital = e.hospital
ORDER BY m.hospital, medico;

-- mostrar los medicamentos prescritos en cada consulta indicando el paciente, medicamento, dosis y hospital al que pertenece
SELECT 
    t.hospital,
    c.id_consulta,
    p.nombre || ' ' || p.apellidos AS paciente,
    med.nombre_medicamento AS medicamento,
    t.dosis
FROM public.tratamientos_global t
JOIN public.consultas_global c
  ON t.id_consulta = c.id_consulta
 AND t.hospital = c.hospital
JOIN public.pacientes_global p
  ON c.id_paciente = p.id_paciente
 AND c.hospital = p.hospital
JOIN public.medicamentos_global med
  ON t.id_medicamento = med.id_medicamento
 AND t.hospital = med.hospital
ORDER BY t.hospital, c.id_consulta;

-- comparar el precio de los medicamentos que se encuentren disponibles tanto en el hospital central chalco como en el hospital ixtapaluca
SELECT 
    c.nombre_medicamento AS medicamento_chalco,
    i.nombre_medicamento AS medicamento_ixtapaluca,
    c.precio AS precio_chalco,
    i.precio AS precio_ixtapaluca,
    (c.precio - i.precio) AS diferencia_precio
FROM public.medicamentos_global c
JOIN public.medicamentos_global i
  ON LOWER(SPLIT_PART(TRIM(c.nombre_medicamento), ' ', 1)) = LOWER(SPLIT_PART(TRIM(i.nombre_medicamento), ' ', 1))
WHERE c.hospital = 'Hospital Central Chalco'
  AND i.hospital = 'Hospital Ixtapaluca'
  AND c.existencia > 0
  AND i.existencia > 0
ORDER BY c.nombre_medicamento;
--comparar las existencias de medicamentos entre el hospital valle de chalco y el hospital amecameca
SELECT 
    v.nombre_medicamento AS medicamento,
    v.existencia AS existencia_valle_chalco,
    a.existencia AS existencia_amecameca,
    (v.existencia - a.existencia) AS diferencia_existencia
FROM public.medicamentos_global v
JOIN public.medicamentos_global a
  ON LOWER(SPLIT_PART(TRIM(v.nombre_medicamento), ' ', 1)) = LOWER(SPLIT_PART(TRIM(a.nombre_medicamento), ' ', 1))
WHERE v.hospital = 'Hospital Valle de Chalco'
  AND a.hospital = 'Hospital Amecameca'
ORDER BY v.nombre_medicamento;


-- TRIGERS

-- IXTAPALUCA
-- 1. Tabla de auditoría
CREATE TABLE IF NOT EXISTS public.auditoria_pacientes (
    id_auditoria BIGSERIAL PRIMARY KEY,
    id_paciente BIGINT NOT NULL,
    nombre_completo TEXT NOT NULL,
    accion TEXT DEFAULT 'INSERT',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_bd TEXT DEFAULT CURRENT_USER
);

-- 2. Función del trigger
CREATE OR REPLACE FUNCTION public.fn_auditar_nuevo_paciente()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.auditoria_pacientes (id_paciente, nombre_completo)
    VALUES (NEW.id_paciente, NEW.nombre || ' ' || NEW.apellidos);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 3. Trigger
DROP TRIGGER IF EXISTS trg_auditoria_pacientes ON public.pacientes;
CREATE TRIGGER trg_auditoria_pacientes
AFTER INSERT ON public.pacientes
FOR EACH ROW
EXECUTE FUNCTION public.fn_auditar_nuevo_paciente();    

--VALLE DE CHALCO
-- 1. Tabla de historial
CREATE TABLE IF NOT EXISTS public.historial_estatus_consultas (
    id_historial BIGSERIAL PRIMARY KEY,
    id_consulta BIGINT NOT NULL,
    estatus_anterior TEXT NOT NULL,
    estatus_nuevo TEXT NOT NULL,
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_bd TEXT DEFAULT CURRENT_USER
);

-- 2. Función del trigger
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

-- 3. Trigger
DROP TRIGGER IF EXISTS trg_historial_estatus_consultas ON public.consultas;
CREATE TRIGGER trg_historial_estatus_consultas
AFTER UPDATE OF estatus ON public.consultas
FOR EACH ROW
EXECUTE FUNCTION public.fn_historial_estatus_consulta();

--AMECAMECA
-- 1. Función del trigger
CREATE OR REPLACE FUNCTION public.fn_descontar_inventario()
RETURNS TRIGGER AS $$
DECLARE
    stock_actual INTEGER;
BEGIN
    SELECT existencia INTO stock_actual
    FROM public.medicamentos
    WHERE id_medicamento = NEW.id_medicamento;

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

-- 2. Trigger
DROP TRIGGER IF EXISTS trg_descontar_medicamento ON public.tratamientos;
CREATE TRIGGER trg_descontar_medicamento
AFTER INSERT ON public.tratamientos
FOR EACH ROW
EXECUTE FUNCTION public.fn_descontar_inventario();


--pruebas
-- Prueba 1 (Ixtapaluca): Insertar un paciente remoto
INSERT INTO esquema_ixtapaluca.pacientes 
(id_paciente, nombre, apellidos, fecha_nacimiento, sexo, telefono, direccion, tipo_sangre, fecha_registro)
VALUES (999, 'Prueba', 'Trigger FDW', '1995-05-10', 'M', '5500009999', 'Ixtapaluca Centro', 'O+', CURRENT_DATE);

--verificacion en Supabase (Ixtapaluca):
SELECT * FROM public.auditoria_pacientes;

-- Prueba 2 (Valle de Chalco): Cambiar estatus de una consulta remota
UPDATE esquema_valle_chalco.consultas
SET estatus = 'Completada'
WHERE id_consulta = 1; -- Usa un ID que esté en 'Pendiente'


UPDATE esquema_valle_chalco.consultas
SET estatus = 'Pendiente'
WHERE id_consulta = 2040; 
--verificacion en Supabase (Valle de Chalco):
SELECT * FROM public.historial_estatus_consultas;


-- Prueba 3 (Amecameca): Revisar existencia, insertar tratamiento y volver a revisar
SELECT id_medicamento, nombre_medicamento, existencia 
FROM esquema_amecameca.medicamentos WHERE id_medicamento = 1001;

INSERT INTO esquema_amecameca.tratamientos
(id_tratamiento, id_consulta, id_medicamento, dosis, frecuencia, duracion_dias, cantidad, indicaciones)
VALUES (1051, 1, 1, '500 mg', 'Cada 8 horas', 5, 2, 'Prueba descuento automático');

SELECT id_medicamento, nombre_medicamento, existencia 
FROM esquema_amecameca.medicamentos WHERE id_medicamento = 1001;


--verificacion supabase (Amecameca):
-- 1. Confirmar que el tratamiento insertado desde hospital_central se registró
SELECT * FROM public.tratamientos 
WHERE id_tratamiento = 1051;

-- 2. Confirmar que la existencia del medicamento bajó en 2 unidades
SELECT id_medicamento, nombre_medicamento, existencia 
FROM public.medicamentos 
WHERE id_medicamento = 1001;

GRANT INSERT, SELECT ON TABLE public.auditoria_pacientes TO tu_usuario_fdw;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO tu_usuario_fdw;

--permisos 

-- IXTAPALUCA --
GRANT ALL PRIVILEGES ON TABLE public.auditoria_pacientes TO fdw_ixtapaluca;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fdw_ixtapaluca;

--VALLE DE CHALCO --
GRANT ALL PRIVILEGES ON TABLE public.historial_estatus_consultas TO fdw_chalco;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fdw_chalco;

--AMECAMECA --
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO fdw_amecameca;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO fdw_amecameca;
-- ============================================================================
-- 02_vistas_y_consultas.sql
-- Entorno de ejecución: Nodo local (Hospital Central Chalco)
-- Descripción: Vistas globales de la red hospitalaria y consultas federadas.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. VISTAS GLOBALES
-- ----------------------------------------------------------------------------

-- Vista 1: pacientes_global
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

-- Vista 2: medicos_global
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

-- Vista 3: especialidades_global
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

-- Vista 4: consultas_global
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

-- Vista 5: medicamentos_global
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

-- Vista 6: tratamientos_global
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

-- Comprobación rápida de las vistas
SELECT * FROM public.pacientes_global LIMIT 10;
SELECT * FROM public.medicos_global LIMIT 10;
SELECT * FROM public.especialidades_global LIMIT 10;
SELECT * FROM public.consultas_global LIMIT 10;
SELECT * FROM public.medicamentos_global LIMIT 10;
SELECT * FROM public.tratamientos_global LIMIT 10;

-- ----------------------------------------------------------------------------
-- 2. CONSULTAS FEDERADAS
-- ----------------------------------------------------------------------------

-- 1. Cantidad total de pacientes registrados en toda la red hospitalaria
SELECT COUNT(*) AS total_pacientes_red
FROM public.pacientes_global;

-- 2. Cantidad de pacientes registrados por hospital
SELECT hospital, COUNT(*) AS total_pacientes
FROM public.pacientes_global
GROUP BY hospital
ORDER BY hospital;

-- 3. Cantidad de médicos activos por hospital
SELECT hospital, COUNT(*) AS total_medicos_activos
FROM public.medicos_global
WHERE estatus = 'Activo'
GROUP BY hospital
ORDER BY hospital;

-- 4. Costo promedio de consultas médicas por hospital
SELECT hospital, ROUND(AVG(costo_consulta), 2) AS costo_promedio_consulta
FROM public.consultas_global
GROUP BY hospital
ORDER BY hospital;

-- 5. Medicamento con el precio más alto de toda la red hospitalaria
SELECT hospital, nombre_medicamento, precio
FROM public.medicamentos_global
ORDER BY precio DESC
LIMIT 1;

-- 6. Nombre de cada médico junto con su especialidad y hospital al que pertenece
SELECT
    m.hospital,
    m.nombre || ' ' || m.apellidos AS medico,
    e.nombre_especialidad AS especialidad
FROM public.medicos_global m
JOIN public.especialidades_global e
  ON m.id_especialidad = e.id_especialidad
 AND m.hospital = e.hospital
ORDER BY m.hospital, medico;

-- 7. Medicamentos prescritos en cada consulta (paciente, medicamento, dosis y hospital)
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

-- 8. Comparar precio de medicamentos disponibles en Hospital Central Chalco e Ixtapaluca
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

-- 9. Comparar existencias de medicamentos entre Valle de Chalco y Amecameca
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

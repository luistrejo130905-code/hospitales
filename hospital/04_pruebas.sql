-- ============================================================================
-- 04_pruebas.sql
-- Descripción: Pruebas de escritura remota vía FDW desde el nodo local y
--              consultas de verificación en cada nodo de Supabase.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- PRUEBA 1: IXTAPALUCA (Auditoría de nuevos pacientes)
-- ----------------------------------------------------------------------------

-- [Ejecutar en NODO LOCAL] Insertar un paciente remoto
INSERT INTO esquema_ixtapaluca.pacientes
    (id_paciente, nombre, apellidos, fecha_nacimiento, sexo, telefono, direccion, tipo_sangre, fecha_registro)
VALUES
    (999, 'Prueba', 'Trigger FDW', '1995-05-10', 'M', '5500009999', 'Ixtapaluca Centro', 'O+', CURRENT_DATE);

-- [Ejecutar en SUPABASE - IXTAPALUCA] Verificar registro en auditoría
SELECT * FROM public.auditoria_pacientes;


-- ----------------------------------------------------------------------------
-- PRUEBA 2: VALLE DE CHALCO (Historial de estatus de consultas)
-- ----------------------------------------------------------------------------

-- [Ejecutar en NODO LOCAL] Cambiar el estatus de una consulta existente
-- (Ajusta id_consulta a un ID válido en Valle de Chalco)
UPDATE esquema_valle_chalco.consultas
SET estatus = 'Completada'
WHERE id_consulta = 2040;

-- [Ejecutar en SUPABASE - VALLE DE CHALCO] Verificar registro en historial
SELECT * FROM public.historial_estatus_consultas;


-- ----------------------------------------------------------------------------
-- PRUEBA 3: AMECAMECA (Descuento automático de inventario de medicamentos)
-- ----------------------------------------------------------------------------

-- [Ejecutar en NODO LOCAL] 1. Consultar existencia antes del tratamiento
SELECT id_medicamento, nombre_medicamento, existencia
FROM esquema_amecameca.medicamentos
WHERE id_medicamento = 1001;

-- [Ejecutar en NODO LOCAL] 2. Insertar tratamiento (id_medicamento corregido a 1001;
--                             verifica que id_consulta exista en Amecameca)
INSERT INTO esquema_amecameca.tratamientos
    (id_tratamiento, id_consulta, id_medicamento, dosis, frecuencia, duracion_dias, cantidad, indicaciones)
VALUES
    (1051, 1, 1001, '500 mg', 'Cada 8 horas', 5, 2, 'Prueba descuento automático');

-- [Ejecutar en NODO LOCAL] 3. Consultar existencia después del tratamiento
SELECT id_medicamento, nombre_medicamento, existencia
FROM esquema_amecameca.medicamentos
WHERE id_medicamento = 1001;

-- [Ejecutar en SUPABASE - AMECAMECA] Verificar tratamiento e inventario
SELECT * FROM public.tratamientos
WHERE id_tratamiento = 1051;

SELECT id_medicamento, nombre_medicamento, existencia
FROM public.medicamentos
WHERE id_medicamento = 1001;

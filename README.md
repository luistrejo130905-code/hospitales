# Red Hospitalaria Distribuida (PostgreSQL + `postgres_fdw`)

Este repositorio contiene los scripts SQL para implementar una arquitectura de base de datos distribuida que integra un nodo local (**Hospital Central Chalco**) con tres nodos remotos alojados en Supabase (**Hospital Ixtapaluca**, **Hospital Valle de Chalco** y **Hospital Amecameca**) mediante la extensión `postgres_fdw`.

---

## Estructura de archivos

| Archivo | Entorno de ejecución | Descripción |
| :--- | :--- | :--- |
| `01_esquema_y_fdw_local.sql` | Nodo local (`Hospital Central Chalco`) | Crea las 6 tablas base del modelo hospitalario, habilita `postgres_fdw`, configura los 3 servidores remotos, mapea los usuarios, crea los esquemas locales e importa las tablas foráneas. |
| `02_vistas_y_consultas.sql` | Nodo local (`Hospital Central Chalco`) | Define las 6 vistas globales (`*_global`) que unifican los datos de los cuatro hospitales con `UNION ALL` y contiene las 9 consultas federadas (conteos, promedios, cruces de médicos/especialidades, tratamientos y comparativas de medicamentos). |
| `03_triggers_y_permisos_remotos.sql` | Nodos remotos (Supabase) | Contiene 3 secciones independientes (una para cada hospital remoto) con la creación del rol FDW, desactivación de RLS, permisos (`GRANT`) y triggers específicos de cada sede. |
| `04_pruebas.sql` | Nodo local y Supabase | Incluye las pruebas de escritura remota (`INSERT` y `UPDATE` vía FDW) desde el nodo local y las consultas de verificación en cada proyecto de Supabase para confirmar que los triggers se ejecutaron correctamente. |

> **Nota sobre `actividad_inventario_productos.sql`:** Este archivo corresponde a una práctica independiente de inventario distribuido (sucursales Chalco y Centro). Se separó del proyecto hospitalario y puede moverse a otro repositorio o carpeta de prácticas.

---

## Detalle de cada documento

### 1. `01_esquema_y_fdw_local.sql`
* **Tablas locales:** `pacientes`, `especialidades`, `medicamentos`, `medicos`, `consultas` y `tratamientos` con sus llaves primarias, foráneas y restricciones `CHECK`.
* **Configuración FDW:** Registra `servidor_ixtapaluca`, `servidor_valle_chalco` y `servidor_amecameca`, crea los esquemas `esquema_ixtapaluca`, `esquema_valle_chalco` y `esquema_amecameca`, e importa las 6 tablas desde cada nodo remoto.

### 2. `02_vistas_y_consultas.sql`
* **Vistas globales:** `pacientes_global`, `medicos_global`, `especialidades_global`, `consultas_global`, `medicamentos_global` y `tratamientos_global`.
* **Consultas federadas:** Reportes consolidados de la red hospitalaria (total de pacientes, médicos activos, costo promedio de consulta, medicamento más caro, recetas por consulta y comparativas de precios y existencias entre hospitales).

### 3. `03_triggers_y_permisos_remotos.sql`
Debe ejecutarse **por secciones**, aplicando únicamente el bloque correspondiente en el proyecto de Supabase de cada hospital:
* **Sección A — Ixtapaluca:** Configura `fdw_ixtapaluca` y crea la tabla `auditoria_pacientes` junto con el trigger `trg_auditoria_pacientes` (`AFTER INSERT` en `pacientes`).
* **Sección B — Valle de Chalco:** Configura `fdw_chalco` y crea la tabla `historial_estatus_consultas` junto con el trigger `trg_historial_estatus_consultas` (`AFTER UPDATE OF estatus` en `consultas`).
* **Sección C — Amecameca:** Configura `fdw_amecameca` y crea el trigger `trg_descontar_medicamento` (`AFTER INSERT` en `tratamientos`) para validar stock y descontar automáticamente la existencia en `medicamentos`.

### 4. `04_pruebas.sql`
* **Prueba 1 (Ixtapaluca):** Inserta un paciente en `esquema_ixtapaluca.pacientes` y verifica el registro en `public.auditoria_pacientes`.
* **Prueba 2 (Valle de Chalco):** Actualiza el estatus de una consulta en `esquema_valle_chalco.consultas` y verifica el cambio en `public.historial_estatus_consultas`.
* **Prueba 3 (Amecameca):** Consulta la existencia de un medicamento, inserta un tratamiento en `esquema_amecameca.tratamientos` y confirma el descuento automático de inventario.

---

## Orden recomendado de ejecución

1. Crear las 6 tablas base en cada uno de los 3 proyectos de Supabase.
2. Ejecutar en cada proyecto de Supabase su sección correspondiente de `03_triggers_y_permisos_remotos.sql`.
3. Ejecutar `01_esquema_y_fdw_local.sql` en el nodo local.
4. Ejecutar `02_vistas_y_consultas.sql` en el nodo local.
5. Ejecutar las sentencias de `04_pruebas.sql` respetando los comentarios de qué bloque va en el nodo local y cuál en Supabase.

---

## Recomendación de seguridad

Antes de publicar este repositorio de forma pública, reemplaza las contraseñas en texto plano dentro de `01_esquema_y_fdw_local.sql` y `03_triggers_y_permisos_remotos.sql` por marcadores de posición (por ejemplo, `'TU_PASSWORD_AQUI'`).
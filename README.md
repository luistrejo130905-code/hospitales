# Prácticas de Bases de Datos Distribuidas (PostgreSQL + `postgres_fdw` + Supabase)

Este repositorio reúne las prácticas desarrolladas sobre bases de datos distribuidas utilizando **PostgreSQL**, la extensión **`postgres_fdw`** (Foreign Data Wrapper) y nodos remotos alojados en **Supabase**.

Los scripts están organizados por carpeta según cada práctica y separados por entorno de ejecución para facilitar su revisión y prueba.

## Estructura del repositorio

```text
hospitales/
├── README.md
├── 01_practica_inventario/
│   └── actividad_inventario_productos.sql
└── 02_proyecto_red_hospitalaria/
    ├── 01_esquema_y_fdw_local.sql
    ├── 02_vistas_y_consultas.sql
    ├── 03_triggers_y_permisos_remotos.sql
    └── 04_pruebas.sql
```

## Resumen de archivos

| Archivo | Práctica / Proyecto | Entorno de ejecución | Función principal |
| :--- | :--- | :--- | :--- |
| [`01_practica_inventario/actividad_inventario_productos.sql`](01_practica_inventario/actividad_inventario_productos.sql) | Práctica 1: Inventario Distribuido | Nodo local y Supabase | Implementa un inventario distribuido entre dos sucursales (Chalco y Centro), integrando tablas locales y remotas con vistas y consultas analíticas. |
| [`02_proyecto_red_hospitalaria/01_esquema_y_fdw_local.sql`](02_proyecto_red_hospitalaria/01_esquema_y_fdw_local.sql) | Práctica 2: Red Hospitalaria | Nodo local (`Hospital Central Chalco`) | Crea las 6 tablas base del modelo hospitalario y configura la conexión `postgres_fdw` hacia los 3 hospitales remotos en Supabase. |
| [`02_proyecto_red_hospitalaria/02_vistas_y_consultas.sql`](02_proyecto_red_hospitalaria/02_vistas_y_consultas.sql) | Práctica 2: Red Hospitalaria | Nodo local (`Hospital Central Chalco`) | Crea las 6 vistas globales que unifican los 4 hospitales y ejecuta las 9 consultas federadas de la red. |
| [`02_proyecto_red_hospitalaria/03_triggers_y_permisos_remotos.sql`](02_proyecto_red_hospitalaria/03_triggers_y_permisos_remotos.sql) | Práctica 2: Red Hospitalaria | Nodos remotos (Supabase) | Configura roles, permisos (`GRANT`), desactivación de RLS y triggers específicos en cada hospital remoto. |
| [`02_proyecto_red_hospitalaria/04_pruebas.sql`](02_proyecto_red_hospitalaria/04_pruebas.sql) | Práctica 2: Red Hospitalaria | Nodo local y Supabase | Contiene las pruebas de escritura remota (`INSERT` y `UPDATE` vía FDW) y las consultas de verificación en Supabase. |

---

## Descripción detallada de cada carpeta y archivo

### 📁 `01_practica_inventario/`

#### `actividad_inventario_productos.sql`

Contiene el desarrollo completo de las actividades de inventario distribuido (18 y 20 de noviembre):

* **Tabla y datos locales (Sucursal Chalco):** Crea `public.productos_locales` con restricciones de integridad (`CHECK`) e inserta el catálogo inicial local.
* **Configuración remota (Sucursal Centro en Supabase):** Incluye el bloque comentado para insertar datos en `public.productos_remotos` y crear el rol `lector_fdw` con permisos de conexión y manipulación.
* **Integración con `postgres_fdw`:** Habilita la extensión, crea el servidor remoto `supabase_inventario`, mapea el usuario local `postgres`, crea el esquema `nube` e importa la tabla remota `productos_remotos`.
* **Vistas y consultas analíticas:** Crea la vista `inventario_general` (uniendo ambas sucursales con `UNION ALL`) y ejecuta consultas de negocio: total y valor de inventario por sucursal, productos con bajo stock (`< 10`), precio máximo por sucursal, comparativa de precios entre sucursales, existencias por categoría, ranking de precios con `RANK() OVER (PARTITION BY ...)` y la vista resumen `dashboard_inventario`.

---

### 📁 `02_proyecto_red_hospitalaria/`

Integra un nodo central local (**Hospital Central Chalco**) con tres nodos remotos en Supabase (**Hospital Ixtapaluca**, **Hospital Valle de Chalco** y **Hospital Amecameca**).

#### 1. `01_esquema_y_fdw_local.sql`

* **Función:** Establece la estructura base y la conectividad distribuida en el nodo local.
* **Contenido:**
  * Crea las 6 tablas locales: `pacientes`, `especialidades`, `medicamentos`, `medicos`, `consultas` y `tratamientos`, con sus llaves primarias, foráneas y validaciones `CHECK`.
  * Habilita `postgres_fdw`, registra los servidores remotos (`servidor_ixtapaluca`, `servidor_valle_chalco`, `servidor_amecameca`) y crea sus mapeos de usuario.
  * Crea los esquemas locales `esquema_ixtapaluca`, `esquema_valle_chalco` y `esquema_amecameca` e importa las 6 tablas de cada nodo remoto.

#### 2. `02_vistas_y_consultas.sql`

* **Función:** Centraliza la consulta de información de toda la red hospitalaria desde el nodo local.
* **Contenido:**
  * Define las 6 vistas globales (`pacientes_global`, `medicos_global`, `especialidades_global`, `consultas_global`, `medicamentos_global` y `tratamientos_global`) uniendo los 4 hospitales mediante `UNION ALL`.
  * Incluye 9 consultas federadas: total de pacientes en la red y por hospital, médicos activos por hospital, costo promedio de consulta, medicamento más caro, relación médico-especialidad-hospital, medicamentos prescritos por consulta y comparativas de precios y existencias entre hospitales.

#### 3. `03_triggers_y_permisos_remotos.sql`

* **Función:** Configura la seguridad y la lógica automática (triggers) directamente en cada proyecto de Supabase. Debe ejecutarse **por secciones**, aplicando únicamente el bloque correspondiente a cada sede:
  * **Sección A (Hospital Ixtapaluca):** Crea el rol `fdw_ixtapaluca`, desactiva RLS, otorga permisos y crea la tabla `auditoria_pacientes` junto con el trigger `trg_auditoria_pacientes` (`AFTER INSERT` en `pacientes`) para registrar cada nuevo paciente.
  * **Sección B (Hospital Valle de Chalco):** Crea el rol `fdw_chalco`, desactiva RLS, otorga permisos y crea la tabla `historial_estatus_consultas` junto con el trigger `trg_historial_estatus_consultas` (`AFTER UPDATE OF estatus` en `consultas`) para guardar los cambios de estatus.
  * **Sección C (Hospital Amecameca):** Crea el rol `fdw_amecameca`, desactiva RLS, otorga permisos y crea el trigger `trg_descontar_medicamento` (`AFTER INSERT` en `tratamientos`) para validar existencias y descontar automáticamente el stock en `medicamentos`.

#### 4. `04_pruebas.sql`

* **Función:** Valida el funcionamiento de extremo a extremo de las operaciones remotas y los triggers.
* **Contenido:**
  * **Prueba 1 (Ixtapaluca):** Inserta un paciente desde el nodo local en `esquema_ixtapaluca.pacientes` y verifica su registro en `public.auditoria_pacientes` en Supabase.
  * **Prueba 2 (Valle de Chalco):** Actualiza el estatus de una consulta desde el nodo local en `esquema_valle_chalco.consultas` y verifica el cambio en `public.historial_estatus_consultas`.
  * **Prueba 3 (Amecameca):** Consulta el stock inicial de un medicamento, inserta un tratamiento en `esquema_amecameca.tratamientos` y confirma que la existencia se descontó automáticamente.

---

## Orden recomendado de ejecución (Proyecto Red Hospitalaria)

1. Crear las 6 tablas base en cada uno de los 3 proyectos de Supabase.
2. Ejecutar en cada proyecto de Supabase su sección correspondiente de `02_proyecto_red_hospitalaria/03_triggers_y_permisos_remotos.sql`.
3. Ejecutar `02_proyecto_red_hospitalaria/01_esquema_y_fdw_local.sql` en el nodo local.
4. Ejecutar `02_proyecto_red_hospitalaria/02_vistas_y_consultas.sql` en el nodo local.
5. Ejecutar las pruebas de `02_proyecto_red_hospitalaria/04_pruebas.sql` respetando los comentarios que indican qué sentencia va en local y cuál en Supabase.
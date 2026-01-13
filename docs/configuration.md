# Guía de Configuración

## Configuración del Interactive Report

### 1. Estructura del Query

Tu query debe incluir una columna vacía donde se inyectarán los botones:
```sql
SELECT col1,
       col2,
       col3,
       '' AS detalle  -- Columna para botones
FROM mi_tabla
WHERE condicion = :P1_FILTRO
ORDER BY col1;
```

**Recomendaciones:**
- Usa alias descriptivos en MAYÚSCULAS con underscores: `VER_ROLES`, `VER_DETALLE`
- Coloca la columna al inicio o final del SELECT para mejor visualización

### 2. Configuración de la Columna

En el Report Columns del IR:

**Column**: `DETALLE`
- **Type**: Plain Text
- **Heading**: "Ver Detalle" (o el texto que prefieras)
- **Static ID**: `DETALLE` ⚠️ **MUY IMPORTANTE**
- **Alignment**: Center (recomendado)
- **Width**: Fixed (opcional, ej: 100px)

**¿Por qué el Static ID es importante?**

El plugin busca la columna por su Static ID para inyectar los botones. Debe coincidir exactamente con el valor que configures en **Columna Trigger**.

---

## Configuración del Dynamic Action

### Crear Dynamic Action

1. **Event**: After Refresh
2. **Selection Type**: Region
3. **Region**: [Selecciona tu Interactive Report]

### Configurar True Action

**Action**: APEX IR Detail Row

---

## Atributos del Plugin

### Atributo 01: SQL Query para Detalle

**Descripción**: Query SQL que se ejecuta al expandir una fila.

**Ejemplo Básico**:
```sql
SELECT granted_role AS rol,
       admin_option AS con_admin
FROM dba_role_privs
WHERE grantee = :USUARIO
ORDER BY granted_role
```

**Características**:
- Puede usar cualquier bind variable definida en el mapeo
- Puede incluir CTEs, UNIONS, subconsultas
- Acepta funciones PL/SQL, TO_CHAR, CASE, etc.
- Las columnas del SELECT se convierten automáticamente en headers

**Ejemplo Avanzado**:
```sql
WITH privilegios AS (
  SELECT granted_role AS privilegio, 
         'Role' AS tipo,
         admin_option
  FROM dba_role_privs 
  WHERE grantee = :USUARIO
  UNION ALL
  SELECT privilege, 
         'System' AS tipo,
         admin_option
  FROM dba_sys_privs
  WHERE grantee = :USUARIO
)
SELECT tipo,
       privilegio,
       CASE 
         WHEN admin_option = 'YES' THEN 'Sí'
         ELSE 'No'
       END AS puede_otorgar
FROM privilegios
ORDER BY tipo, privilegio
```

### Atributo 02: Columna Trigger

**Descripción**: Nombre de la columna donde aparecerá el botón de expandir.

**Formato**: Debe coincidir con el **Static ID** configurado en la columna del IR.

**Ejemplos**:
- `DETALLE`
- `VER_ROLES`
- `ACCIONES`
- `VER_AFECTADOS`

**Búsqueda Flexible**: El plugin busca por:
1. Static ID exacto (recomendado)
2. Texto del header normalizado
3. ID de la columna APEX

### Atributo 03: Mapeo de Bind Variables

**Descripción**: Define qué columnas del IR se pasan como parámetros al query de detalle.

**Formato**: `COLUMNA_IR:BIND_VARIABLE,OTRA_COLUMNA:OTRA_BIND`

**Ejemplo Simple**:
```
USUARIO:USUARIO
```

Esto toma el valor de la columna `USUARIO` del IR y lo pasa como `:USUARIO` al query de detalle.

**Ejemplo Múltiple**:
```
ID_SOLICITUD:ID_SOLICITUD,ANIO:ANIO,ESTADO:ESTADO
```

Query de detalle usaría:
```sql
SELECT *
FROM tabla
WHERE id = :ID_SOLICITUD
  AND anio = :ANIO
  AND estado = :ESTADO
```

**Ejemplo con Nombres Diferentes**:
```
CODIGO_EMPLEADO:P_EMP_ID,CODIGO_DEPTO:P_DEPT_ID
```

Query de detalle:
```sql
SELECT *
FROM tareas
WHERE emp_id = :P_EMP_ID
  AND dept_id = :P_DEPT_ID
```

### Atributo 04: Etiqueta del Botón

**Descripción**: Texto que aparece en el botón de cada fila.

**Por defecto**: `Ver Detalle`

**Ejemplos**:
- `Ver Roles`
- `Mostrar Afectados`
- `Ver Permisos`
- `Detalles`

### Atributo 05: Clases CSS del Botón

**Descripción**: Clases CSS del botón.

**Por defecto**: `t-Button--icon t-Button--small`

**Opciones comunes**:
- `t-Button--icon t-Button--small` - Botón pequeño con icono
- `t-Button--icon t-Button--small t-Button--noUI` - Sin borde
- `t-Button--icon t-Button--hot` - Botón destacado
- `t-Button--simple` - Botón simple

### Atributo 06: Icono Expandir

**Descripción**: Icono Font Awesome cuando el detalle está contraído.

**Por defecto**: `fa-plus`

**Opciones**:
- `fa-plus` - Símbolo +
- `fa-chevron-down` - Flecha abajo
- `fa-caret-down` - Triángulo abajo
- `fa-angle-double-down` - Doble flecha

### Atributo 07: Icono Contraer

**Descripción**: Icono cuando el detalle está expandido.

**Por defecto**: `fa-minus`

**Opciones**:
- `fa-minus` - Símbolo -
- `fa-chevron-up` - Flecha arriba
- `fa-caret-up` - Triángulo arriba

### Atributo 08: Mostrar Botones Toolbar

**Descripción**: Agregar botones "Expandir/Contraer Todo" en el toolbar.

**Por defecto**: `Sí`

**Opciones**:
- `Sí` - Mostrar botones
- `No` - No mostrar

### Atributo 09: Etiqueta Expandir Todo

**Descripción**: Texto del botón "Expandir Todo".

**Por defecto**: `Expandir Todo`

### Atributo 10: Etiqueta Contraer Todo

**Descripción**: Texto del botón "Contraer Todo".

**Por defecto**: `Contraer Todo`

---

## Configuración Completa - Ejemplo

**Query del IR**:
```sql
SELECT u.username AS usuario,
       u.account_status AS estado,
       TO_CHAR(u.created, 'DD/MM/YYYY') AS fecha_creacion,
       '' AS ver_privilegios
FROM dba_users u
WHERE u.account_status = 'OPEN'
ORDER BY u.username
```

**Columna `VER_PRIVILEGIOS`**:
- Static ID: `VER_PRIVILEGIOS`
- Heading: "Privilegios"

**Plugin:**
- SQL Query: `SELECT granted_role FROM dba_role_privs WHERE grantee = :USUARIO`
- Columna Trigger: `VER_PRIVILEGIOS`
- Mapeo: `USUARIO:USUARIO`
- Etiqueta Botón: `Ver Roles`
- Mostrar Toolbar: `Sí`

---

## Troubleshooting de Configuración

### Los botones no aparecen

1. Verifica que el **Static ID** de la columna coincida con **Columna Trigger**
2. Revisa la consola del navegador para errores JavaScript
3. Asegúrate que el Dynamic Action es **After Refresh**
4. Verifica que el IR se haya refrescado al menos una vez

### Error "No se encontró columna trigger"

1. Abre la consola del navegador (F12)
2. Busca el mensaje que lista los headers disponibles
3. Copia exactamente el ID que aparece ahí
4. Úsalo en **Columna Trigger**

### El query de detalle falla

1. Habilita debug: `apex_debug.enable`
2. Revisa el debug de APEX después de hacer click
3. Verifica que las bind variables existan en el query
4. Prueba el query manualmente en SQL Workshop

### Botones del toolbar no aparecen

1. Verifica que **Mostrar Botones Toolbar** esté en `Sí`
2. Agrega el CSS proporcionado
3. Verifica que el IR tenga la estructura estándar `.a-IRR-toolbar`
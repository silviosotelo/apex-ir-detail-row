# Guía de Instalación

## Método 1: Importar Plugin Exportado (Recomendado)

### Paso 1: Descargar el Plugin

Descarga `dynamic_action_plugin_com_rw_ir_detail_row.sql` desde la carpeta `plugin/` del repositorio.

### Paso 2: Importar en APEX

1. Accede a tu workspace en APEX
2. Navega a **Shared Components**
3. En la sección **Other Components**, haz clic en **Plug-ins**
4. Haz clic en el botón **Import**
5. Selecciona el archivo `.sql` descargado
6. Haz clic en **Next**
7. Revisa la información del plugin
8. Haz clic en **Import Plug-in**

### Paso 3: Verificar Instalación

1. Verifica que el plugin aparece en la lista con el nombre **APEX IR Detail Row**
2. Internal Name debe ser: `com.rws.ir_detail_row`
3. Type debe ser: **Dynamic Action**

---

## Método 2: Instalación Manual

Si prefieres crear el plugin desde cero o personalizarlo:

### Paso 1: Crear Plugin Base

1. En **Shared Components > Plug-ins**, haz clic en **Create**
2. Selecciona **Plug-in** y haz clic en **Next**
3. Configuración:
   - **Name**: `APEX IR Detail Row`
   - **Internal Name**: `com.rws.ir_detail_row`
   - **Type**: Dynamic Action
   - **Category**: Region
4. Haz clic en **Create Plug-in**

### Paso 2: Subir JavaScript

1. Descarga `src/js/ir-detail-row.js`
2. En el plugin, ve a la pestaña **Files**
3. Haz clic en **Upload New File**
4. Selecciona el archivo JavaScript
5. En **File URLs to Load**, agrega:
```
   #PLUGIN_FILES#ir-detail-row.js
```

### Paso 3: Configurar Custom Attributes

En la pestaña **Custom Attributes**, crea los siguientes atributos:

| # | Attribute | Display Sequence | Label | Type | Required |
|---|-----------|-----------------|-------|------|----------|
| 01 | attribute_01 | 10 | SQL Query para Detalle | SQL | Yes |
| 02 | attribute_02 | 20 | Columna Trigger | Text | Yes |
| 03 | attribute_03 | 30 | Mapeo de Bind Variables | Textarea | Yes |
| 04 | attribute_04 | 40 | Etiqueta del Botón | Text | No |
| 05 | attribute_05 | 50 | Clases CSS del Botón | Text | No |
| 06 | attribute_06 | 60 | Icono Expandir | Text | No |
| 07 | attribute_07 | 70 | Icono Contraer | Text | No |
| 08 | attribute_08 | 80 | Mostrar Botones Toolbar | Select List | No |
| 09 | attribute_09 | 90 | Etiqueta Expandir Todo | Text | No |
| 10 | attribute_10 | 100 | Etiqueta Contraer Todo | Text | No |

**Configuración de attribute_08 (Select List):**
- Display Values: `Sí,No`
- Return Values: `Y,N`

**Valores por defecto:**
- attribute_04: `Ver Detalle`
- attribute_05: `t-Button--icon t-Button--small`
- attribute_06: `fa-plus`
- attribute_07: `fa-minus`
- attribute_08: `Y`
- attribute_09: `Expandir Todo`
- attribute_10: `Contraer Todo`

### Paso 4: Agregar Render Function

En **Callbacks > Render Function**, pega el código de `render_ir_detail` (ver archivo completo en el repositorio).

### Paso 5: Agregar AJAX Callback

En **Callbacks > Ajax Function**, pega el código de `ajax_ir_detail` (ver archivo completo en el repositorio).

### Paso 6: CSS Opcional

Descarga `src/css/ir-detail-row.css` y agrégalo:

**Opción A: A nivel de aplicación**
1. **Shared Components > Files > CSS**
2. Sube el archivo
3. Referéncial en **User Interface > CSS > File URLs**

**Opción B: A nivel de página**
1. Edita la página donde está el IR
2. **Page > CSS > Inline**
3. Pega el contenido del archivo CSS

---

## Verificación Post-Instalación

1. Crea un nuevo Dynamic Action en cualquier página
2. Para **Action**, deberías ver **APEX IR Detail Row** en la lista
3. Si aparece, ¡la instalación fue exitosa!

## Troubleshooting de Instalación

### No veo el plugin en la lista

**Problema**: El plugin no aparece al crear Dynamic Action

**Solución**:
1. Verifica que el **Type** del plugin sea **Dynamic Action**
2. Asegúrate de estar buscando en el tipo correcto de componente
3. Intenta refrescar la cache del navegador (Ctrl+Shift+R)

### Error al importar

**Problema**: Error durante la importación del archivo SQL

**Solución**:
1. Verifica que el archivo no esté corrupto
2. Asegúrate que estás en un workspace válido
3. Verifica que tienes permisos de Developer
4. Intenta con el método de instalación manual

### JavaScript no carga

**Problema**: Consola muestra error "apex.irDetailRow is undefined"

**Solución**:
1. Verifica que el archivo JS se subió correctamente en **Files**
2. Confirma que **File URLs to Load** tiene la ruta correcta
3. Limpia cache del navegador
4. Verifica que no haya errores de sintaxis en el JS

## Próximos Pasos

Una vez instalado, continúa con:
- [Configuración](configuration.md)
- [Ejemplos de Uso](examples.md)
# APEX IR Detail Row Plugin

Un plugin dinámico para Oracle APEX 20.2+ que agrega funcionalidad de filas expandibles (master-detail) a Interactive Reports sin modificar el query principal.

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![APEX](https://img.shields.io/badge/APEX-20.2%2B-orange.svg)
![Oracle](https://img.shields.io/badge/Oracle-12c%20R1.2%2B-red.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## 📋 Características

- ✅ **Configuración 100% Declarativa** - Sin código personalizado requerido
- ✅ **Query SQL Dinámico** - Define tu propio query para el detalle
- ✅ **Bind Variables Flexibles** - Mapea cualquier columna del IR como parámetro
- ✅ **Botones de Control Automáticos** - "Expandir Todo" y "Contraer Todo" en el toolbar
- ✅ **Cache Inteligente** - Evita llamadas AJAX repetidas
- ✅ **Búsqueda Flexible de Columnas** - Por Static ID, texto o normalización
- ✅ **Compatible con Sticky Headers** - Funciona con headers fijos del IR
- ✅ **Sin Dependencias Externas** - Todo autocontenido en el plugin

## 🎬 Demo

![Demo](docs/screenshots/example-1.png)

## 📦 Instalación

### Opción 1: Importar Plugin (Recomendado)

1. Descarga `dynamic_action_plugin_com_rws_ir_detail_row.sql`
2. En APEX: **Shared Components > Plug-ins > Import**
3. Selecciona el archivo descargado
4. Haz clic en **Import**

### Opción 2: Instalación Manual

1. **Crear Plugin:**
   - Tipo: Dynamic Action
   - Internal Name: `com.apex.ir_detail`

2. **Agregar JavaScript:**
   - Copia el contenido de `src/js/ir-detail-row.js`
   - En **Files**: Sube como `ir-detail-row.js`
   - En **File URLs to Load**: `#PLUGIN_FILES#ir-detail-row.js`

3. **Configurar Callbacks:**
   - Copia las funciones `render_ir_detail` y `ajax_ir_detail`

4. **Opcional - CSS:**
   - Copia el contenido de `src/css/ir-detail-row.css`
   - Agrégalo en **Page > CSS > Inline** o como archivo estático

Ver [Guía de Instalación Detallada](docs/installation.md)

## 🚀 Uso Rápido

### 1. Preparar tu Interactive Report
```sql
SELECT u.username AS usuario,
       u.account_status AS estado,
       u.created AS fecha_creacion,
       '' AS ver_roles  -- Columna vacía para los botones
FROM dba_users u
WHERE u.account_status = 'OPEN'
ORDER BY u.username;
```

**Configurar Columna en IR:**
- **Column**: `VER_ROLES`
- **Type**: Plain Text  
- **Heading**: "Roles Asignados" (puede ser cualquier texto)
- **Static ID**: `VER_ROLES` ⚠️ **IMPORTANTE**

### 2. Crear Dynamic Action

**Event**: After Refresh  
**Selection Type**: Region  
**Region**: [Tu Interactive Report]

**True Action**: APEX IR Detail Row

### 3. Configurar Plugin

| Atributo | Valor | Descripción |
|----------|-------|-------------|
| **SQL Query para Detalle** | `SELECT granted_role FROM dba_role_privs WHERE grantee = :USUARIO` | Query que se ejecuta al expandir |
| **Columna Trigger** | `VER_ROLES` | Columna donde aparecerá el botón |
| **Mapeo de Bind Variables** | `USUARIO:USUARIO` | Formato: `COLUMNA_IR:BIND_VARIABLE` |
| Etiqueta del Botón | `Ver Roles` | Texto del botón |
| Mostrar Botones Toolbar | `Sí` | Agregar controles expandir/contraer |

### 4. ¡Listo!

Al refrescar el IR, verás:
- Botones "+" en la columna `VER_ROLES`
- Botones "Expandir Todo" y "Contraer Todo" en el toolbar
- Click en "+" carga el detalle vía AJAX

## 📚 Documentación

- [Guía de Instalación](docs/installation.md)
- [Configuración Detallada](docs/configuration.md)
- [Ejemplos de Uso](docs/examples.md)
- [API JavaScript](#api-javascript)

## 🔧 Configuración Avanzada

### Múltiples Bind Variables
```
ID_SOLICITUD:ID_SOLICITUD,ANIO:ANIO,ESTADO:ESTADO
```

Query de detalle:
```sql
SELECT a.nombre, a.documento
FROM afectados a
WHERE a.id_solicitud = :ID_SOLICITUD
  AND a.anio = :ANIO
  AND a.estado = :ESTADO
```

### Query Complejo
```sql
SELECT p.privilegio,
       CASE 
         WHEN p.admin_option = 'YES' THEN 'Con Admin'
         ELSE 'Sin Admin'
       END AS tipo,
       p.granted_date
FROM (
  SELECT granted_role AS privilegio, 
         admin_option,
         TO_CHAR(SYSDATE, 'DD/MM/YYYY') AS granted_date
  FROM dba_role_privs 
  WHERE grantee = :USUARIO
  UNION ALL
  SELECT privilege, 
         admin_option,
         TO_CHAR(SYSDATE, 'DD/MM/YYYY')
  FROM dba_sys_privs
  WHERE grantee = :USUARIO
) p
ORDER BY p.privilegio
```

## 🎨 Personalización CSS
```css
/* Estilo personalizado para filas de detalle */
.ir-detail-row td.ir-detail-cell {
    background: linear-gradient(to bottom, #f8f9fa, #ffffff);
    border-left: 4px solid #007bff;
    padding: 1.5rem;
}

.ir-detail-row .a-IRR-table {
    box-shadow: 0 2px 8px rgba(0,0,0,0.1);
    border-radius: 4px;
}
```

## 🔌 API JavaScript
```javascript
// Obtener instancia del plugin
var plugin = apex.gPageContext$.data("irDetailPlugin_region_static_id");

// Expandir todos los detalles
plugin.showAll();

// Contraer todos los detalles
plugin.hideAll();

// Refrescar (útil tras modificar el IR)
plugin.refresh();
```

### Integración con Botones Personalizados
```html
<button onclick="apex.gPageContext$.data('irDetailPlugin_regUsuarios').showAll();" 
        class="t-Button t-Button--hot">
    <span class="fa fa-expand"></span> Expandir Todo
</button>
```

## 🐛 Troubleshooting

### El plugin no encuentra la columna

**Problema:** `No se encontró columna trigger: 'MI_COLUMNA'`

**Solución:**
1. Verifica que el **Static ID** de la columna coincida exactamente
2. Revisa la consola del navegador para ver headers disponibles
3. Usa el **alias SQL** como Static ID (ej: `AS ver_roles` → Static ID: `VER_ROLES`)

### No se muestran los botones del toolbar

**Problema:** Los botones "Expandir/Contraer Todo" no aparecen

**Solución:**
1. Verifica que **Mostrar Botones Toolbar** esté en "Sí"
2. Asegúrate que el IR tiene la clase `.a-IRR-toolbar`
3. Agrega el CSS proporcionado en `src/css/ir-detail-row.css`

### Error en AJAX

**Problema:** `Error al cargar detalle: ...`

**Solución:**
1. Habilita debug: `apex_debug.enable(p_level => apex_debug.c_log_level_info)`
2. Revisa el debug de APEX para ver el error SQL
3. Valida que las bind variables existan en el query
4. Verifica que el query de detalle sea válido

## 📋 Requisitos

- Oracle APEX 20.2 o superior
- Oracle Database 12c R1.2 o superior
- Theme que use clases estándar de APEX IR (`a-IRR-*`)

## 🤝 Contribuir

Las contribuciones son bienvenidas! Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/amazing-feature`)
3. Commit tus cambios (`git commit -m 'Add amazing feature'`)
4. Push a la rama (`git push origin feature/amazing-feature`)
5. Abre un Pull Request

## 📝 Changelog

Ver [CHANGELOG.md](CHANGELOG.md) para historial de cambios.

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver [LICENSE](LICENSE) para detalles.

## 👤 Autor

**Tu Nombre**
- GitHub: [@silviosotelo](https://github.com/silviosotelo)
- Email: silvio.sotelo@hotmail.com

## 🙏 Agradecimientos

- Comunidad APEX en Oracle Forums
- Contribuidores del proyecto
- [Anthropic Claude](https://claude.ai) por asistencia en desarrollo

## ⭐ Star History

Si este plugin te resulta útil, considera darle una estrella ⭐

---

**¿Preguntas? ¿Problemas?** Abre un [issue](https://github.com/silviosotelo/apex-ir-detail-row/issues)
# Changelog

Todos los cambios notables a este proyecto serán documentados en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/),
y este proyecto adhiere a [Versionado Semántico](https://semver.org/lang/es/).

## [1.0.0] - 2026-01-13

### Añadido
- Plugin dinámico inicial para Interactive Reports
- Soporte para query SQL dinámico configurable
- Mapeo flexible de bind variables
- Botones automáticos "Expandir/Contraer Todo" en toolbar
- Cache inteligente de filas expandidas
- Búsqueda flexible de columnas (Static ID, texto, normalización)
- Soporte para sticky headers del IR
- Código PL/SQL autocontenido (sin dependencias externas)
- Logging completo con apex_debug
- Manejo robusto de errores
- Escape de HTML para prevenir XSS
- API JavaScript pública (showAll, hideAll, refresh)

### Compatibilidad
- Oracle APEX 20.2+
- Oracle Database 12c R1.2+
- Themes estándar de APEX

## [Unreleased]

### Planificado
- Soporte para Interactive Grid
- Animaciones de transición
- Templates personalizables para detalle
- Exportar detalles expandidos a Excel/PDF
- Modo de edición inline en detalle
- Precarga (prefetch) de detalles
- Soporte para múltiples niveles (detalle de detalle)
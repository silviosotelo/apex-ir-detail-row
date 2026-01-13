/**
 * Generic IR Detail Row Plugin
 * APEX 20.2 Compatible
 * Corregido para manejar sticky headers del IR
 */
(function(apex, $, util) {
    "use strict";
    
    var PLUGIN_NS = "irDetailRowGeneric";
    var detailCache = {};
    
    // Crear namespace si no existe
    apex.irDetailRow = apex.irDetailRow || {};
    
    /**
     * Inicializar plugin genérico de detalle para IR
     */
    apex.irDetailRow.init = function(options) {
        
        var settings = $.extend({
            ajaxIdentifier: null,
            regionId: null,
            detailSql: null,
            bindColumns: [],
            triggerColumn: null,
            buttonLabel: "Ver Detalle",
            buttonClass: "t-Button--icon t-Button--small",
            showIcon: "fa-plus",
            hideIcon: "fa-minus",
            loadingIcon: "fa-refresh fa-anim-spin",
            showToolbarButtons: true,
            expandAllLabel: "Expandir Todo",
            collapseAllLabel: "Contraer Todo"
        }, options);
        
        // Validaciones
        if (!settings.ajaxIdentifier) {
            apex.debug.error(PLUGIN_NS + ": ajaxIdentifier es requerido");
            return;
        }
        
        if (!settings.regionId) {
            apex.debug.error(PLUGIN_NS + ": regionId es requerido");
            return;
        }
        
        apex.debug.info(PLUGIN_NS + ": Inicializando plugin", settings);
        
        var region$ = $("#" + settings.regionId);
        
        // Buscar tabla del IR - puede estar en diferentes ubicaciones
        var reportTable$ = region$.find("table.a-IRR-table").first();
        
        if (reportTable$.length === 0) {
            apex.debug.error(PLUGIN_NS + ": No se encontró tabla del IR");
            return;
        }
        
        apex.debug.info(PLUGIN_NS + ": Tabla encontrada, ID: " + reportTable$.attr("id"));
        
        /**
         * Normalizar nombre de columna para comparación
         */
        function normalizeColumnName(name) {
            if (!name) return "";
            return name.toUpperCase().replace(/_/g, ' ').replace(/\s+/g, ' ').trim();
        }
        
        /**
         * Obtener headers del IR
         * Busca en el sticky header si existe, sino en la tabla original
         */
        function getHeaderCells() {
            // OPCIÓN 1: Buscar en sticky header (más confiable si existe)
            var stickyHeaders = region$.find(".t-fht-thead th.a-IRR-header");
            
            if (stickyHeaders.length > 0) {
                apex.debug.info(PLUGIN_NS + ": Usando sticky headers (" + stickyHeaders.length + " columnas)");
                return stickyHeaders;
            }
            
            // OPCIÓN 2: Buscar en tabla original
            var originalHeaders = region$.find("th.a-IRR-header");
            
            if (originalHeaders.length > 0) {
                apex.debug.info(PLUGIN_NS + ": Usando headers originales (" + originalHeaders.length + " columnas)");
                return originalHeaders;
            }
            
            apex.debug.error(PLUGIN_NS + ": No se encontraron headers");
            return $([]);
        }
        
        /**
         * Buscar índice de columna
         */
        function findColumnIndex(headerCells, columnName) {
            var foundIndex = -1;
            
            apex.debug.info(PLUGIN_NS + ": Buscando columna: '" + columnName + "'");
            
            // PRIORIDAD 1: Búsqueda directa por ID del <th>
            headerCells.each(function(index) {
                var headerId = $(this).attr("id");
                
                if (headerId === columnName) {
                    foundIndex = index;
                    apex.debug.info(PLUGIN_NS + ": ✓ Columna encontrada por ID en índice " + index);
                    return false; // break
                }
            });
            
            // PRIORIDAD 2: Búsqueda por texto normalizado
            if (foundIndex === -1) {
                var normalizedSearch = normalizeColumnName(columnName);
                
                headerCells.each(function(index) {
                    var $th = $(this);
                    var headerText = $th.text().trim();
                    var normalizedHeader = normalizeColumnName(headerText);
                    var $link = $th.find("a[data-column]");
                    var dataColumn = $link.length > 0 ? $link.attr("data-column") : null;
                    
                    if (normalizedHeader === normalizedSearch || 
                        dataColumn === columnName ||
                        headerText === columnName) {
                        foundIndex = index;
                        apex.debug.info(PLUGIN_NS + ": ✓ Columna encontrada por texto en índice " + index);
                        return false; // break
                    }
                });
            }
            
            // Si no se encontró, mostrar headers disponibles
            if (foundIndex === -1) {
                apex.debug.error(PLUGIN_NS + ": ✗ No se encontró columna: '" + columnName + "'");
                apex.debug.error(PLUGIN_NS + ": Headers disponibles:");
                headerCells.each(function(index) {
                    var $th = $(this);
                    var id = $th.attr("id");
                    var text = $th.text().trim();
                    apex.debug.error(PLUGIN_NS + ":   [" + index + "] id='" + id + "' text='" + text + "'");
                });
            }
            
            return foundIndex;
        }
        
        /**
         * Inyectar botones de control en el toolbar
         */
        function injectToolbarButtons() {
            if (!settings.showToolbarButtons) {
                apex.debug.info(PLUGIN_NS + ": Botones de toolbar deshabilitados");
                return;
            }
            
            apex.debug.info(PLUGIN_NS + ": Inyectando botones en toolbar");
            
            var toolbar$ = region$.find(".a-IRR-toolbar");
            
            if (toolbar$.length === 0) {
                apex.debug.warn(PLUGIN_NS + ": No se encontró toolbar");
                return;
            }
            
            var rightArea$ = toolbar$.find(".a-IRR-buttons");
            
            if (rightArea$.length === 0) {
                apex.debug.info(PLUGIN_NS + ": Creando contenedor de botones");
                rightArea$ = $('<div class="a-IRR-buttons"></div>');
                toolbar$.append(rightArea$);
            }
            
            // Evitar duplicados
            if (rightArea$.find(".js-ir-detail-expand-all").length > 0) {
                apex.debug.info(PLUGIN_NS + ": Botones ya existen");
                return;
            }
            
            var buttonGroup$ = $('<div class="a-IRR-buttonGroup js-ir-detail-controls"></div>');
            
            var expandBtn$ = $('<button type="button" ' +
                             'class="a-Button a-IRR-button a-IRR-button--actions js-ir-detail-expand-all" ' +
                             'title="' + apex.util.escapeHTML(settings.expandAllLabel) + '">' +
                             '<span class="a-Icon ' + settings.showIcon + '" aria-hidden="true"></span>' +
                             '<span class="a-IRR-button-label">' + apex.util.escapeHTML(settings.expandAllLabel) + '</span>' +
                             '</button>');
            
            var collapseBtn$ = $('<button type="button" ' +
                               'class="a-Button a-IRR-button a-IRR-button--actions js-ir-detail-collapse-all" ' +
                               'title="' + apex.util.escapeHTML(settings.collapseAllLabel) + '">' +
                               '<span class="a-Icon ' + settings.hideIcon + '" aria-hidden="true"></span>' +
                               '<span class="a-IRR-button-label">' + apex.util.escapeHTML(settings.collapseAllLabel) + '</span>' +
                               '</button>');
            
            expandBtn$.on("click.irdetail", function(e) {
                e.preventDefault();
                showAll();
            });
            
            collapseBtn$.on("click.irdetail", function(e) {
                e.preventDefault();
                hideAll();
            });
            
            buttonGroup$.append(expandBtn$).append(collapseBtn$);
            rightArea$.prepend(buttonGroup$);
            
            apex.debug.info(PLUGIN_NS + ": Botones agregados al toolbar");
        }
        
        /**
         * Inyectar botones en filas
         */
        function injectButtons() {
            apex.debug.info(PLUGIN_NS + ": Inyectando botones en filas");
            
            // Obtener headers (sticky o original)
            var headerCells = getHeaderCells();
            
            if (headerCells.length === 0) {
                apex.debug.error(PLUGIN_NS + ": No hay headers disponibles");
                return;
            }
            
            // Buscar índice de columna trigger
            var triggerColumnIndex = findColumnIndex(headerCells, settings.triggerColumn);
            
            if (triggerColumnIndex === -1) {
                return;
            }
            
            // Buscar tbody - puede estar en t-fht-tbody o directamente en la tabla
            var tbody$ = region$.find(".t-fht-tbody tbody, table.a-IRR-table tbody").first();
            
            if (tbody$.length === 0) {
                apex.debug.error(PLUGIN_NS + ": No se encontró tbody");
                return;
            }
            
            apex.debug.info(PLUGIN_NS + ": Tbody encontrado, procesando filas");
            
            var rowCount = 0;
            var skipCount = 0;
            
            tbody$.find("tr").each(function() {
                var row$ = $(this);
                var cells = row$.children("td");
                
                // Saltar filas sin celdas
                if (cells.length === 0) {
                    return;
                }
                
                // Validar índice
                if (triggerColumnIndex >= cells.length) {
                    skipCount++;
                    return;
                }
                
                var triggerCell$ = $(cells[triggerColumnIndex]);
                
                // Saltar si ya tiene botón
                if (triggerCell$.find(".js-ir-detail-btn").length > 0) {
                    return;
                }
                
                // Extraer bind values
                var bindValues = {};
                var hasAllBinds = true;
                
                if (settings.bindColumns && settings.bindColumns.length > 0) {
                    settings.bindColumns.forEach(function(bindConfig) {
                        var colIndex = findColumnIndex(headerCells, bindConfig.column);
                        
                        if (colIndex !== -1 && colIndex < cells.length) {
                            var cellValue = $(cells[colIndex]).text().trim();
                            bindValues[bindConfig.bindVar] = cellValue;
                        } else {
                            apex.debug.warn(PLUGIN_NS + ": No se pudo extraer bind: " + bindConfig.column);
                            hasAllBinds = false;
                        }
                    });
                }
                
                if (!hasAllBinds) {
                    skipCount++;
                    return;
                }
                
                // Crear botón
                var uniqueId = "detail_" + Math.random().toString(36).substr(2, 9);
                var button$ = $('<button type="button" ' +
                              'class="t-Button ' + settings.buttonClass + ' js-ir-detail-btn" ' +
                              'data-bind-values=\'' + JSON.stringify(bindValues) + '\' ' +
                              'data-row-id="' + uniqueId + '" ' +
                              'title="' + apex.util.escapeHTML(settings.buttonLabel) + '">' +
                              '<span class="t-Icon ' + settings.showIcon + '" aria-hidden="true"></span>' +
                              '<span class="t-Button-label">' + apex.util.escapeHTML(settings.buttonLabel) + '</span>' +
                              '</button>');
                
                triggerCell$.html(button$);
                
                button$.on("click.irdetail", function(e) {
                    e.preventDefault();
                    handleButtonClick($(this), row$);
                });
                
                rowCount++;
            });
            
            apex.debug.info(PLUGIN_NS + ": Inyección completa - " + rowCount + " botones, " + skipCount + " omitidos");
        }
        
        /**
         * Manejar click
         */
        function handleButtonClick(button$, row$) {
            var rowId = button$.data("row-id");
            var detailRowId = "tr-detail-" + rowId;
            var existingDetail$ = $("#" + detailRowId);
            var icon$ = button$.find(".t-Icon");
            
            if (existingDetail$.length > 0) {
                var isVisible = existingDetail$.is(":visible");
                existingDetail$.toggle();
                icon$.toggleClass(settings.showIcon + " " + settings.hideIcon);
                detailCache[detailRowId].visible = !isVisible;
                return;
            }
            
            loadDetail(button$, row$, rowId, detailRowId, icon$);
        }
        
        /**
         * Cargar detalle via AJAX
         */
        function loadDetail(button$, row$, rowId, detailRowId, icon$) {
            var bindValues = button$.data("bind-values");
            var colSpan = row$.children("td").length;
            
            apex.debug.info(PLUGIN_NS + ": Cargando detalle via AJAX");
            
            button$.prop("disabled", true);
            icon$.removeClass(settings.showIcon + " " + settings.hideIcon).addClass(settings.loadingIcon);
            
            apex.server.plugin(
                settings.ajaxIdentifier,
                { x01: JSON.stringify(bindValues) },
                {
                    dataType: "html",
                    success: function(html) {
                        apex.debug.info(PLUGIN_NS + ": Detalle cargado exitosamente");
                        
                        var detailRow$ = $('<tr id="' + detailRowId + '" class="ir-detail-row">' +
                                         '<td colspan="' + colSpan + '" class="ir-detail-cell">' +
                                         html +
                                         '</td></tr>');
                        
                        row$.after(detailRow$);
                        
                        detailCache[detailRowId] = {
                            row: detailRow$,
                            visible: true
                        };
                        
                        button$.prop("disabled", false);
                        icon$.removeClass(settings.loadingIcon).addClass(settings.hideIcon);
                    },
                    error: function(jqXHR, textStatus, errorThrown) {
                        apex.debug.error(PLUGIN_NS + ": Error AJAX - " + textStatus);
                        
                        apex.message.showErrors([{
                            type: "error",
                            location: "page",
                            message: "Error al cargar detalle: " + (errorThrown || textStatus),
                            unsafe: false
                        }]);
                        
                        button$.prop("disabled", false);
                        icon$.removeClass(settings.loadingIcon).addClass(settings.showIcon);
                    }
                }
            );
        }
        
        /**
         * Expandir todos
         */
        function showAll() {
            apex.debug.info(PLUGIN_NS + ": Expandiendo todos");
            
            region$.find(".js-ir-detail-btn").each(function() {
                var button$ = $(this);
                var rowId = button$.data("row-id");
                var detailRowId = "tr-detail-" + rowId;
                var existingDetail$ = $("#" + detailRowId);
                var icon$ = button$.find(".t-Icon");
                
                if (existingDetail$.length > 0 && !existingDetail$.is(":visible")) {
                    existingDetail$.show();
                    icon$.removeClass(settings.showIcon).addClass(settings.hideIcon);
                    detailCache[detailRowId].visible = true;
                } else if (existingDetail$.length === 0) {
                    button$.trigger("click");
                }
            });
        }
        
        /**
         * Contraer todos
         */
        function hideAll() {
            apex.debug.info(PLUGIN_NS + ": Contrayendo todos");
            
            region$.find(".js-ir-detail-btn").each(function() {
                var button$ = $(this);
                var rowId = button$.data("row-id");
                var detailRowId = "tr-detail-" + rowId;
                var existingDetail$ = $("#" + detailRowId);
                var icon$ = button$.find(".t-Icon");
                
                if (existingDetail$.length > 0 && existingDetail$.is(":visible")) {
                    existingDetail$.hide();
                    icon$.removeClass(settings.hideIcon).addClass(settings.showIcon);
                    detailCache[detailRowId].visible = false;
                }
            });
        }
        
        /**
         * Refrescar
         */
        function refresh() {
            apex.debug.info(PLUGIN_NS + ": Refrescando plugin");
            detailCache = {};
            region$.find(".js-ir-detail-controls").remove();
            injectToolbarButtons();
            injectButtons();
        }
        
        // Inicializar
        injectButtons();
        injectToolbarButtons();
        
        apex.debug.info(PLUGIN_NS + ": Inicialización completa");
        
        // API pública
        return {
            showAll: showAll,
            hideAll: hideAll,
            refresh: refresh
        };
    };
    
})(apex, apex.jQuery, apex.util);
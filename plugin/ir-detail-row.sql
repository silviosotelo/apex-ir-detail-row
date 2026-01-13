function render_ir_detail
(
     p_dynamic_action in apex_plugin.t_dynamic_action
    ,p_plugin         in apex_plugin.t_plugin
) return apex_plugin.t_dynamic_action_render_result is
     l_result         apex_plugin.t_dynamic_action_render_result;
     l_detail_sql     varchar2(32767) := p_dynamic_action.attribute_01;
     l_trigger_column varchar2(255) := p_dynamic_action.attribute_02;
     l_bind_mapping   varchar2(4000) := p_dynamic_action.attribute_03;
     l_button_label   varchar2(255) := nvl(p_dynamic_action.attribute_04, 'Ver Detalle');
     l_button_class   varchar2(255) := nvl(p_dynamic_action.attribute_05, 't-Button--icon t-Button--small');
     l_show_icon      varchar2(50) := nvl(p_dynamic_action.attribute_06, 'fa-plus');
     l_hide_icon      varchar2(50) := nvl(p_dynamic_action.attribute_07, 'fa-minus');
     l_show_toolbar   varchar2(1) := nvl(p_dynamic_action.attribute_08, 'Y');
     l_expand_label   varchar2(255) := nvl(p_dynamic_action.attribute_09, 'Expandir Todo');
     l_collapse_label varchar2(255) := nvl(p_dynamic_action.attribute_10, 'Contraer Todo');
     l_bind_json      clob;
     l_pairs          apex_t_varchar2;

begin
     apex_debug.info('IR Detail Generic: Inicializando render');

     -- validaciones
     if l_detail_sql is null
     then
          raise_application_error(-20001, 'SQL Query para Detalle es requerido');
     end if;

     if l_trigger_column is null
     then
          raise_application_error(-20001, 'Columna Trigger es requerida');
     end if;

     -- construir json array con apex_json
     apex_json.initialize_clob_output;
     apex_json.open_array;

     -- parsear bind mapping: formato "col1:bind1,col2:bind2"
     l_pairs := apex_string.split(l_bind_mapping, ',');

     for i in 1 .. l_pairs.count
     loop
          declare
               l_pair     apex_t_varchar2;
               l_column   varchar2(255);
               l_bind_var varchar2(255);
          begin
               l_pair := apex_string.split(trim(l_pairs(i)), ':');
          
               if l_pair.count = 2
               then
                    l_column   := trim(l_pair(1));
                    l_bind_var := trim(l_pair(2));
               
                    apex_json.open_object;
                    apex_json.write('column', l_column);
                    apex_json.write('bindVar', l_bind_var);
                    apex_json.close_object;
               
                    apex_debug.info('Bind mapping: %s -> %s', l_column, l_bind_var);
               end if;
          end;
     end loop;

     apex_json.close_array;
     l_bind_json := apex_json.get_clob_output;
     apex_json.free_output;

     apex_debug.info('Bind JSON generado: %s', l_bind_json);

     -- javascript de inicialización
     l_result.javascript_function := 'function() {' || '    var da = this,' || '        region$ = da.affectedElements,' ||
                                     '        regionId = region$.attr("id");' || '    ' ||
                                     '    apex.debug.info("IR Detail Generic: Ejecutando para región", regionId);' || '    ' ||
                                     '    var pluginInstance = apex.irDetailRow.init({' || '        ajaxIdentifier: ' ||
                                     apex_javascript.add_value(apex_plugin.get_ajax_identifier, true) || '        regionId: regionId,' ||
                                     '        bindColumns: ' || l_bind_json || ',' || '        triggerColumn: ' ||
                                     apex_javascript.add_value(l_trigger_column, true) || '        buttonLabel: ' ||
                                     apex_javascript.add_value(l_button_label, true) || '        buttonClass: ' ||
                                     apex_javascript.add_value(l_button_class, true) || '        showIcon: ' ||
                                     apex_javascript.add_value(l_show_icon, true) || '        hideIcon: ' ||
                                     apex_javascript.add_value(l_hide_icon, true) || '        showToolbarButtons: ' || case
                                         when l_show_toolbar = 'Y' then
                                          'true'
                                         else
                                          'false'
                                    end || ',' || '        expandAllLabel: ' || apex_javascript.add_value(l_expand_label, true) ||
                                     '        collapseAllLabel: ' || apex_javascript.add_value(l_collapse_label, false) || '    });' || '    ' ||
                                     '    apex.gPageContext$.data("irDetailPlugin_" + regionId, pluginInstance);' || '}';

     apex_debug.info('IR Detail Generic: Render completado');

     return l_result;

exception
     when others then
          apex_debug.error('IR Detail Generic Error: %s', sqlerrm);
          apex_json.free_output;
          raise;
end render_ir_detail;

function ajax_ir_detail
(
     p_dynamic_action in apex_plugin.t_dynamic_action
    ,p_plugin         in apex_plugin.t_plugin
) return apex_plugin.t_dynamic_action_ajax_result is
     l_result     apex_plugin.t_dynamic_action_ajax_result;
     l_bind_json  varchar2(4000) := apex_application.g_x01;
     l_detail_sql varchar2(32767) := p_dynamic_action.attribute_01;

     -- variables para dbms_sql
     l_cursor      number;
     l_col_count   number;
     l_col_desc    dbms_sql.desc_tab2;
     l_col_value   varchar2(32767);
     l_html        clob;
     l_result_exec integer;
     l_row_count   pls_integer := 0;

     -- variables para parsing json
     l_members    apex_t_varchar2;
     l_bind_name  varchar2(255);
     l_bind_value varchar2(4000);

begin
     apex_debug.info('=== IR Detail Generic AJAX ===');
     apex_debug.info('Bind JSON: %s', l_bind_json);
     apex_debug.info('SQL: %s', substr(l_detail_sql, 1, 200));

     -- validar sql
     if l_detail_sql is null
     then
          htp.prn('<div class="t-Alert t-Alert--warning">' || '<div class="t-alert-wrap"><div class="t-alert-content">' ||
                  '<div class="t-Alert-body">Query SQL no configurado.</div>' || '</div></div></div>');
          return l_result;
     end if;

     -- parsear json con apex_json
     apex_json.parse(l_bind_json);

     -- abrir cursor dinámico
     l_cursor := dbms_sql.open_cursor;

     begin
          -- parse del sql
          dbms_sql.parse(l_cursor, l_detail_sql, dbms_sql.native);
     
          -- obtener bind variables del json
          l_members := apex_json.get_members(p_path => '.');
     
          if l_members is not null
          then
               for i in 1 .. l_members.count
               loop
                    l_bind_name  := l_members(i);
                    l_bind_value := apex_json.get_varchar2(p_path => l_bind_name);
               
                    apex_debug.info('Bind: %s = %s', l_bind_name, l_bind_value);
               
                    -- bind variable al cursor
                    dbms_sql.bind_variable(l_cursor, l_bind_name, l_bind_value);
               end loop;
          end if;
     
          -- describir columnas
          dbms_sql.describe_columns2(l_cursor, l_col_count, l_col_desc);
     
          -- definir columnas como varchar2
          for i in 1 .. l_col_count
          loop
               dbms_sql.define_column(l_cursor, i, l_col_value, 32767);
          end loop;
     
          -- ejecutar query
          l_result_exec := dbms_sql.execute(l_cursor);
     
          -- construir html
          l_html := '<div class="t-Region t-Region--noPadding t-Region--scrollBody">' ||
                    '<table class="a-IRR-table" role="presentation" style="width:100%;">' || '<thead><tr>';
     
          -- headers dinámicos
          for i in 1 .. l_col_count
          loop
               l_html := l_html || '<th class="a-IRR-header">' || '<span class="a-IRR-headerLabel">' ||
                         apex_escape.html(initcap(replace(l_col_desc(i).col_name, '_', ' '))) || '</span></th>';
          end loop;
     
          l_html := l_html || '</tr></thead><tbody>';
     
          -- fetch de datos
          while dbms_sql.fetch_rows(l_cursor) > 0
          loop
               l_row_count := l_row_count + 1;
          
               l_html := l_html || '<tr class="' || case
                             when mod(l_row_count, 2) = 0 then
                              'even'
                             else
                              'odd'
                        end || '">';
          
               -- valores de columnas
               for i in 1 .. l_col_count
               loop
                    dbms_sql.column_value(l_cursor, i, l_col_value);
               
                    l_html := l_html || '<td class="a-IRR-tableCell">' || apex_escape.html(l_col_value) || '</td>';
               end loop;
          
               l_html := l_html || '</tr>';
          end loop;
     
          l_html := l_html || '</tbody></table></div>';
     
          -- si no hay datos
          if l_row_count = 0
          then
               l_html := '<div class="t-Alert t-Alert--warning t-Alert--horizontal t-Alert--defaultIcons" role="alert">' ||
                         '<div class="t-Alert-wrap">' || '<div class="t-Alert-icon"><span class="t-Icon"></span></div>' ||
                         '<div class="t-Alert-content">' || '<div class="t-Alert-header"><h2 class="t-Alert-title">Sin Datos</h2></div>' ||
                         '<div class="t-Alert-body">No se encontraron registros.</div>' || '</div></div></div>';
          end if;
     
          apex_debug.info('Registros: %s', l_row_count);
     
          -- cerrar cursor
          dbms_sql.close_cursor(l_cursor);
     
          -- enviar respuesta
          htp.prn(l_html);
     
     exception
          when others then
               if dbms_sql.is_open(l_cursor)
               then
                    dbms_sql.close_cursor(l_cursor);
               end if;
               raise;
     end;

     return l_result;

exception
     when others then
          apex_debug.error('AJAX Error: %s', sqlerrm);
     
          htp.prn('<div class="t-Alert t-Alert--danger t-Alert--horizontal t-Alert--defaultIcons" role="alert">' || '<div class="t-alert-wrap">' ||
                  '<div class="t-Alert-icon"><span class="t-Icon"></span></div>' || '<div class="t-Alert-content">' ||
                  '<div class="t-Alert-header"><h2 class="t-Alert-title">Error</h2></div>' || '<div class="t-Alert-body">' ||
                  apex_escape.html(sqlerrm) || '</div>' || '</div></div></div>');
     
          return l_result;
end ajax_ir_detail;

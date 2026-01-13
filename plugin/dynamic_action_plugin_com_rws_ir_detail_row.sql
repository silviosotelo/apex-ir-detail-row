prompt --application/set_environment
set define off verify off feedback off
whenever sqlerror exit sql.sqlcode rollback
--------------------------------------------------------------------------------
--
-- ORACLE Application Express (APEX) export file
--
-- You should run the script connected to SQL*Plus as the Oracle user
-- APEX_200200 or as the owner (parsing schema) of the application.
--
-- NOTE: Calls to apex_application_install override the defaults below.
--
--------------------------------------------------------------------------------
begin
wwv_flow_api.import_begin (
 p_version_yyyy_mm_dd=>'2020.10.01'
,p_release=>'20.2.0.00.20'
,p_default_workspace_id=>110000
,p_default_application_id=>400
,p_default_id_offset=>0
,p_default_owner=>'ANAMNESIS'
);
end;
/
 
prompt APPLICATION 400 - Roheka Web Services
--
-- Application Export:
--   Application:     400
--   Name:            Roheka Web Services
--   Date and Time:   10:58 Tuesday January 13, 2026
--   Exported By:     RWS
--   Flashback:       0
--   Export Type:     Component Export
--   Manifest
--     PLUGIN: 877108040817220481
--   Manifest End
--   Version:         20.2.0.00.20
--   Instance ID:     69430136799558
--

begin
  -- replace components
  wwv_flow_api.g_mode := 'REPLACE';
end;
/
prompt --application/shared_components/plugins/dynamic_action/com_rws_ir_detail_row
begin
wwv_flow_api.create_plugin(
 p_id=>wwv_flow_api.id(877108040817220481)
,p_plugin_type=>'DYNAMIC ACTION'
,p_name=>'COM.RWS.IR_DETAIL_ROW'
,p_display_name=>'APEX IR DetailRow'
,p_category=>'COMPONENT'
,p_supported_ui_types=>'DESKTOP'
,p_javascript_file_urls=>'#PLUGIN_FILES#ir-detail-row.js'
,p_css_file_urls=>'#PLUGIN_FILES#ir-detail-row.css'
,p_plsql_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'function render_ir_detail',
'(',
'     p_dynamic_action in apex_plugin.t_dynamic_action',
'    ,p_plugin         in apex_plugin.t_plugin',
') return apex_plugin.t_dynamic_action_render_result is',
'     l_result         apex_plugin.t_dynamic_action_render_result;',
'     l_detail_sql     varchar2(32767) := p_dynamic_action.attribute_01;',
'     l_trigger_column varchar2(255) := p_dynamic_action.attribute_02;',
'     l_bind_mapping   varchar2(4000) := p_dynamic_action.attribute_03;',
'     l_button_label   varchar2(255) := nvl(p_dynamic_action.attribute_04, ''Ver Detalle'');',
'     l_button_class   varchar2(255) := nvl(p_dynamic_action.attribute_05, ''t-Button--icon t-Button--small'');',
'     l_show_icon      varchar2(50) := nvl(p_dynamic_action.attribute_06, ''fa-plus'');',
'     l_hide_icon      varchar2(50) := nvl(p_dynamic_action.attribute_07, ''fa-minus'');',
'     l_show_toolbar   varchar2(1) := nvl(p_dynamic_action.attribute_08, ''Y'');',
'     l_expand_label   varchar2(255) := nvl(p_dynamic_action.attribute_09, ''Expandir Todo'');',
'     l_collapse_label varchar2(255) := nvl(p_dynamic_action.attribute_10, ''Contraer Todo'');',
'     l_bind_json      clob;',
'     l_pairs          apex_t_varchar2;',
'',
'begin',
'     apex_debug.info(''IR Detail Generic: Inicializando render'');',
'',
'     -- validaciones',
'     if l_detail_sql is null',
'     then',
'          raise_application_error(-20001, ''SQL Query para Detalle es requerido'');',
'     end if;',
'',
'     if l_trigger_column is null',
'     then',
'          raise_application_error(-20001, ''Columna Trigger es requerida'');',
'     end if;',
'',
'     -- construir json array con apex_json',
'     apex_json.initialize_clob_output;',
'     apex_json.open_array;',
'',
'     -- parsear bind mapping: formato "col1:bind1,col2:bind2"',
'     l_pairs := apex_string.split(l_bind_mapping, '','');',
'',
'     for i in 1 .. l_pairs.count',
'     loop',
'          declare',
'               l_pair     apex_t_varchar2;',
'               l_column   varchar2(255);',
'               l_bind_var varchar2(255);',
'          begin',
'               l_pair := apex_string.split(trim(l_pairs(i)), '':'');',
'          ',
'               if l_pair.count = 2',
'               then',
'                    l_column   := trim(l_pair(1));',
'                    l_bind_var := trim(l_pair(2));',
'               ',
'                    apex_json.open_object;',
'                    apex_json.write(''column'', l_column);',
'                    apex_json.write(''bindVar'', l_bind_var);',
'                    apex_json.close_object;',
'               ',
'                    apex_debug.info(''Bind mapping: %s -> %s'', l_column, l_bind_var);',
'               end if;',
'          end;',
'     end loop;',
'',
'     apex_json.close_array;',
'     l_bind_json := apex_json.get_clob_output;',
'     apex_json.free_output;',
'',
'     apex_debug.info(''Bind JSON generado: %s'', l_bind_json);',
'',
unistr('     -- javascript de inicializaci\00F3n'),
'     l_result.javascript_function := ''function() {'' || ''    var da = this,'' || ''        region$ = da.affectedElements,'' ||',
'                                     ''        regionId = region$.attr("id");'' || ''    '' ||',
unistr('                                     ''    apex.debug.info("IR Detail Generic: Ejecutando para regi\00F3n", regionId);'' || ''    '' ||'),
'                                     ''    var pluginInstance = apex.irDetailRow.init({'' || ''        ajaxIdentifier: '' ||',
'                                     apex_javascript.add_value(apex_plugin.get_ajax_identifier, true) || ''        regionId: regionId,'' ||',
'                                     ''        bindColumns: '' || l_bind_json || '','' || ''        triggerColumn: '' ||',
'                                     apex_javascript.add_value(l_trigger_column, true) || ''        buttonLabel: '' ||',
'                                     apex_javascript.add_value(l_button_label, true) || ''        buttonClass: '' ||',
'                                     apex_javascript.add_value(l_button_class, true) || ''        showIcon: '' ||',
'                                     apex_javascript.add_value(l_show_icon, true) || ''        hideIcon: '' ||',
'                                     apex_javascript.add_value(l_hide_icon, true) || ''        showToolbarButtons: '' || case',
'                                         when l_show_toolbar = ''Y'' then',
'                                          ''true''',
'                                         else',
'                                          ''false''',
'                                    end || '','' || ''        expandAllLabel: '' || apex_javascript.add_value(l_expand_label, true) ||',
'                                     ''        collapseAllLabel: '' || apex_javascript.add_value(l_collapse_label, false) || ''    });'' || ''    '' ||',
'                                     ''    apex.gPageContext$.data("irDetailPlugin_" + regionId, pluginInstance);'' || ''}'';',
'',
'     apex_debug.info(''IR Detail Generic: Render completado'');',
'',
'     return l_result;',
'',
'exception',
'     when others then',
'          apex_debug.error(''IR Detail Generic Error: %s'', sqlerrm);',
'          apex_json.free_output;',
'          raise;',
'end render_ir_detail;',
'',
'function ajax_ir_detail',
'(',
'     p_dynamic_action in apex_plugin.t_dynamic_action',
'    ,p_plugin         in apex_plugin.t_plugin',
') return apex_plugin.t_dynamic_action_ajax_result is',
'     l_result     apex_plugin.t_dynamic_action_ajax_result;',
'     l_bind_json  varchar2(4000) := apex_application.g_x01;',
'     l_detail_sql varchar2(32767) := p_dynamic_action.attribute_01;',
'',
'     -- variables para dbms_sql',
'     l_cursor      number;',
'     l_col_count   number;',
'     l_col_desc    dbms_sql.desc_tab2;',
'     l_col_value   varchar2(32767);',
'     l_html        clob;',
'     l_result_exec integer;',
'     l_row_count   pls_integer := 0;',
'',
'     -- variables para parsing json',
'     l_members    apex_t_varchar2;',
'     l_bind_name  varchar2(255);',
'     l_bind_value varchar2(4000);',
'',
'begin',
'     apex_debug.info(''=== IR Detail Generic AJAX ==='');',
'     apex_debug.info(''Bind JSON: %s'', l_bind_json);',
'     apex_debug.info(''SQL: %s'', substr(l_detail_sql, 1, 200));',
'',
'     -- validar sql',
'     if l_detail_sql is null',
'     then',
'          htp.prn(''<div class="t-Alert t-Alert--warning">'' || ''<div class="t-alert-wrap"><div class="t-alert-content">'' ||',
'                  ''<div class="t-Alert-body">Query SQL no configurado.</div>'' || ''</div></div></div>'');',
'          return l_result;',
'     end if;',
'',
'     -- parsear json con apex_json',
'     apex_json.parse(l_bind_json);',
'',
unistr('     -- abrir cursor din\00E1mico'),
'     l_cursor := dbms_sql.open_cursor;',
'',
'     begin',
'          -- parse del sql',
'          dbms_sql.parse(l_cursor, l_detail_sql, dbms_sql.native);',
'     ',
'          -- obtener bind variables del json',
'          l_members := apex_json.get_members(p_path => ''.'');',
'     ',
'          if l_members is not null',
'          then',
'               for i in 1 .. l_members.count',
'               loop',
'                    l_bind_name  := l_members(i);',
'                    l_bind_value := apex_json.get_varchar2(p_path => l_bind_name);',
'               ',
'                    apex_debug.info(''Bind: %s = %s'', l_bind_name, l_bind_value);',
'               ',
'                    -- bind variable al cursor',
'                    dbms_sql.bind_variable(l_cursor, l_bind_name, l_bind_value);',
'               end loop;',
'          end if;',
'     ',
'          -- describir columnas',
'          dbms_sql.describe_columns2(l_cursor, l_col_count, l_col_desc);',
'     ',
'          -- definir columnas como varchar2',
'          for i in 1 .. l_col_count',
'          loop',
'               dbms_sql.define_column(l_cursor, i, l_col_value, 32767);',
'          end loop;',
'     ',
'          -- ejecutar query',
'          l_result_exec := dbms_sql.execute(l_cursor);',
'     ',
'          -- construir html',
'          l_html := ''<div class="t-Region t-Region--noPadding t-Region--scrollBody">'' ||',
'                    ''<table class="a-IRR-table" role="presentation" style="width:100%;">'' || ''<thead><tr>'';',
'     ',
unistr('          -- headers din\00E1micos'),
'          for i in 1 .. l_col_count',
'          loop',
'               l_html := l_html || ''<th class="a-IRR-header">'' || ''<span class="a-IRR-headerLabel">'' ||',
'                         apex_escape.html(initcap(replace(l_col_desc(i).col_name, ''_'', '' ''))) || ''</span></th>'';',
'          end loop;',
'     ',
'          l_html := l_html || ''</tr></thead><tbody>'';',
'     ',
'          -- fetch de datos',
'          while dbms_sql.fetch_rows(l_cursor) > 0',
'          loop',
'               l_row_count := l_row_count + 1;',
'          ',
'               l_html := l_html || ''<tr class="'' || case',
'                             when mod(l_row_count, 2) = 0 then',
'                              ''even''',
'                             else',
'                              ''odd''',
'                        end || ''">'';',
'          ',
'               -- valores de columnas',
'               for i in 1 .. l_col_count',
'               loop',
'                    dbms_sql.column_value(l_cursor, i, l_col_value);',
'               ',
'                    l_html := l_html || ''<td class="a-IRR-tableCell">'' || apex_escape.html(l_col_value) || ''</td>'';',
'               end loop;',
'          ',
'               l_html := l_html || ''</tr>'';',
'          end loop;',
'     ',
'          l_html := l_html || ''</tbody></table></div>'';',
'     ',
'          -- si no hay datos',
'          if l_row_count = 0',
'          then',
'               l_html := ''<div class="t-Alert t-Alert--warning t-Alert--horizontal t-Alert--defaultIcons" role="alert">'' ||',
'                         ''<div class="t-Alert-wrap">'' || ''<div class="t-Alert-icon"><span class="t-Icon"></span></div>'' ||',
'                         ''<div class="t-Alert-content">'' || ''<div class="t-Alert-header"><h2 class="t-Alert-title">Sin Datos</h2></div>'' ||',
'                         ''<div class="t-Alert-body">No se encontraron registros.</div>'' || ''</div></div></div>'';',
'          end if;',
'     ',
'          apex_debug.info(''Registros: %s'', l_row_count);',
'     ',
'          -- cerrar cursor',
'          dbms_sql.close_cursor(l_cursor);',
'     ',
'          -- enviar respuesta',
'          htp.prn(l_html);',
'     ',
'     exception',
'          when others then',
'               if dbms_sql.is_open(l_cursor)',
'               then',
'                    dbms_sql.close_cursor(l_cursor);',
'               end if;',
'               raise;',
'     end;',
'',
'     return l_result;',
'',
'exception',
'     when others then',
'          apex_debug.error(''AJAX Error: %s'', sqlerrm);',
'     ',
'          htp.prn(''<div class="t-Alert t-Alert--danger t-Alert--horizontal t-Alert--defaultIcons" role="alert">'' || ''<div class="t-alert-wrap">'' ||',
'                  ''<div class="t-Alert-icon"><span class="t-Icon"></span></div>'' || ''<div class="t-Alert-content">'' ||',
'                  ''<div class="t-Alert-header"><h2 class="t-Alert-title">Error</h2></div>'' || ''<div class="t-Alert-body">'' ||',
'                  apex_escape.html(sqlerrm) || ''</div>'' || ''</div></div></div>'');',
'     ',
'          return l_result;',
'end ajax_ir_detail;',
''))
,p_api_version=>2
,p_render_function=>'render_ir_detail'
,p_ajax_function=>'ajax_ir_detail'
,p_standard_attributes=>'TRIGGERING_ELEMENT:REQUIRED:ONLOAD:STOP_EXECUTION_ON_ERROR:WAIT_FOR_RESULT'
,p_substitute_attributes=>true
,p_subscribe_plugin_settings=>true
,p_version_identifier=>'1.0.3'
,p_about_url=>'https://github.com/silviosotelo/APEX-IR-DetailRow'
,p_files_version=>10
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877109138501236454)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>1
,p_display_sequence=>10
,p_prompt=>'SQL Query para Detalle'
,p_attribute_type=>'SQL'
,p_is_required=>true
,p_show_in_wizard=>false
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877109461379237699)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>2
,p_display_sequence=>20
,p_prompt=>'Columna Trigger'
,p_attribute_type=>'TEXT'
,p_is_required=>true
,p_show_in_wizard=>false
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877109907266239089)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>3
,p_display_sequence=>30
,p_prompt=>'Mapeo de Bind Variables'
,p_attribute_type=>'TEXTAREA'
,p_is_required=>true
,p_show_in_wizard=>false
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877110207749240788)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>4
,p_display_sequence=>40
,p_prompt=>unistr('Etiqueta del Bot\00F3n')
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_show_in_wizard=>false
,p_default_value=>'Ver Detalle'
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877110554348242288)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>5
,p_display_sequence=>50
,p_prompt=>unistr('Clases CSS del Bot\00F3n')
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_show_in_wizard=>false
,p_default_value=>'t-Button--icon t-Button--small'
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877110834126243633)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>6
,p_display_sequence=>60
,p_prompt=>'Icono Expandir'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_show_in_wizard=>false
,p_default_value=>'fa-plus'
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877111140293245417)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>7
,p_display_sequence=>70
,p_prompt=>'Icono Contraer'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_show_in_wizard=>false
,p_default_value=>'fa-minus'
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877111483761247871)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>8
,p_display_sequence=>80
,p_prompt=>'Mostrar Botones Toolbar'
,p_attribute_type=>'CHECKBOX'
,p_is_required=>false
,p_show_in_wizard=>false
,p_default_value=>'Y'
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877111705966249450)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>9
,p_display_sequence=>90
,p_prompt=>'Etiqueta Expandir Todo'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_show_in_wizard=>false
,p_default_value=>'Expandir Todo'
,p_is_translatable=>false
);
wwv_flow_api.create_plugin_attribute(
 p_id=>wwv_flow_api.id(877112097823250487)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_attribute_scope=>'COMPONENT'
,p_attribute_sequence=>10
,p_display_sequence=>100
,p_prompt=>'Etiqueta Contraer Todo'
,p_attribute_type=>'TEXT'
,p_is_required=>false
,p_show_in_wizard=>false
,p_default_value=>'Contraer Todo'
,p_is_translatable=>false
);
end;
/
begin
wwv_flow_api.g_varchar2_table := wwv_flow_api.empty_varchar2_table;
wwv_flow_api.g_varchar2_table(1) := '2F2A20426F746F6E657320646520636F6E74726F6C20656E20746F6F6C626172204952202A2F0D0A2E612D4952522D627574746F6E47726F75702E6A732D69722D64657461696C2D636F6E74726F6C73207B0D0A20202020646973706C61793A20696E6C';
wwv_flow_api.g_varchar2_table(2) := '696E652D666C65783B0D0A202020206761703A20302E323572656D3B0D0A202020206D617267696E2D72696768743A20302E3572656D3B0D0A7D0D0A0D0A2E612D4952522D627574746F6E2E6A732D69722D64657461696C2D657870616E642D616C6C2C';
wwv_flow_api.g_varchar2_table(3) := '0D0A2E612D4952522D627574746F6E2E6A732D69722D64657461696C2D636F6C6C617073652D616C6C207B0D0A2020202077686974652D73706163653A206E6F777261703B0D0A7D0D0A0D0A2F2A2049636F6E6F7320706572736F6E616C697A61646F73';
wwv_flow_api.g_varchar2_table(4) := '202A2F0D0A2E69636F6E2D6972722D657870616E642D616C6C3A6265666F7265207B0D0A20202020636F6E74656E743A20225C66306665223B202F2A2066612D706C75732D737175617265202A2F0D0A20202020666F6E742D66616D696C793A2022466F';
wwv_flow_api.g_varchar2_table(5) := '6E74417765736F6D65223B0D0A7D0D0A0D0A2E69636F6E2D6972722D636F6C6C617073652D616C6C3A6265666F7265207B0D0A20202020636F6E74656E743A20225C66313436223B202F2A2066612D6D696E75732D737175617265202A2F0D0A20202020';
wwv_flow_api.g_varchar2_table(6) := '666F6E742D66616D696C793A2022466F6E74417765736F6D65223B0D0A7D0D0A0D0A2F2A20526573706F6E736976653A206F63756C746172206C6162656C7320656E2070616E74616C6C6173207065717565C3B16173202A2F0D0A406D6564696120286D';
wwv_flow_api.g_varchar2_table(7) := '61782D77696474683A20363430707829207B0D0A202020202E6A732D69722D64657461696C2D636F6E74726F6C73202E612D4952522D627574746F6E2D6C6162656C207B0D0A2020202020202020646973706C61793A206E6F6E653B0D0A202020207D0D';
wwv_flow_api.g_varchar2_table(8) := '0A7D0D0A0D0A2F2A2046696C617320646520646574616C6C65202A2F0D0A74722E69722D64657461696C2D726F772074642E69722D64657461696C2D63656C6C207B0D0A202020206261636B67726F756E642D636F6C6F723A20236638663966613B0D0A';
wwv_flow_api.g_varchar2_table(9) := '2020202070616464696E673A203172656D3B0D0A20202020626F726465722D746F703A2032707820736F6C696420236465653265363B0D0A20202020626F726465722D626F74746F6D3A2032707820736F6C696420236465653265363B0D0A7D0D0A0D0A';
wwv_flow_api.g_varchar2_table(10) := '74722E69722D64657461696C2D726F77202E742D526567696F6E207B0D0A20202020626F782D736861646F773A20696E73657420302032707820367078207267626128302C302C302C302E3038293B0D0A20202020626F726465722D7261646975733A20';
wwv_flow_api.g_varchar2_table(11) := '3470783B0D0A7D0D0A0D0A74722E69722D64657461696C2D726F77202E612D4952522D7461626C65207B0D0A202020206D617267696E3A20303B0D0A20202020666F6E742D73697A653A20302E3972656D3B0D0A7D0D0A0D0A74722E69722D6465746169';
wwv_flow_api.g_varchar2_table(12) := '6C2D726F77202E612D4952522D7461626C65207468656164207468207B0D0A202020206261636B67726F756E642D636F6C6F723A20236539656365663B0D0A2020202070616464696E673A20302E3572656D3B0D0A20202020666F6E742D776569676874';
wwv_flow_api.g_varchar2_table(13) := '3A203630303B0D0A7D0D0A0D0A74722E69722D64657461696C2D726F77202E612D4952522D7461626C652074626F6479207464207B0D0A2020202070616464696E673A20302E3572656D3B0D0A7D0D0A0D0A2F2A20416E696D616369C3B36E206C6F6164';
wwv_flow_api.g_varchar2_table(14) := '696E67202A2F0D0A2E742D49636F6E2E66612D726566726573682E66612D616E696D2D7370696E207B0D0A20202020616E696D6174696F6E3A2066612D7370696E20317320696E66696E697465206C696E6561723B0D0A7D0D0A0D0A406B65796672616D';
wwv_flow_api.g_varchar2_table(15) := '65732066612D7370696E207B0D0A202020203025207B207472616E73666F726D3A20726F746174652830646567293B207D0D0A2020202031303025207B207472616E73666F726D3A20726F7461746528333630646567293B207D0D0A7D';
null;
end;
/
begin
wwv_flow_api.create_plugin_file(
 p_id=>wwv_flow_api.id(877108480060223949)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_file_name=>'ir-detail-row.css'
,p_mime_type=>'text/css'
,p_file_charset=>'utf-8'
,p_file_content=>wwv_flow_api.varchar2_to_blob(wwv_flow_api.g_varchar2_table)
);
end;
/
begin
wwv_flow_api.g_varchar2_table := wwv_flow_api.empty_varchar2_table;
wwv_flow_api.g_varchar2_table(1) := '2F2A2A0D0A202A2047656E657269632049522044657461696C20526F7720506C7567696E0D0A202A20415045582032302E3220436F6D70617469626C650D0A202A20436F7272656769646F2070617261206D616E656A617220737469636B792068656164';
wwv_flow_api.g_varchar2_table(2) := '6572732064656C2049520D0A202A2F0D0A2866756E6374696F6E28617065782C20242C207574696C29207B0D0A202020202275736520737472696374223B0D0A202020200D0A2020202076617220504C5547494E5F4E53203D2022697244657461696C52';
wwv_flow_api.g_varchar2_table(3) := '6F7747656E65726963223B0D0A202020207661722064657461696C4361636865203D207B7D3B0D0A202020200D0A202020202F2F204372656172206E616D657370616365207369206E6F206578697374650D0A20202020617065782E697244657461696C';
wwv_flow_api.g_varchar2_table(4) := '526F77203D20617065782E697244657461696C526F77207C7C207B7D3B0D0A202020200D0A202020202F2A2A0D0A20202020202A20496E696369616C697A617220706C7567696E2067656EC3A97269636F20646520646574616C6C652070617261204952';
wwv_flow_api.g_varchar2_table(5) := '0D0A20202020202A2F0D0A20202020617065782E697244657461696C526F772E696E6974203D2066756E6374696F6E286F7074696F6E7329207B0D0A20202020202020200D0A20202020202020207661722073657474696E6773203D20242E657874656E';
wwv_flow_api.g_varchar2_table(6) := '64287B0D0A202020202020202020202020616A61784964656E7469666965723A206E756C6C2C0D0A202020202020202020202020726567696F6E49643A206E756C6C2C0D0A20202020202020202020202064657461696C53716C3A206E756C6C2C0D0A20';
wwv_flow_api.g_varchar2_table(7) := '202020202020202020202062696E64436F6C756D6E733A205B5D2C0D0A20202020202020202020202074726967676572436F6C756D6E3A206E756C6C2C0D0A202020202020202020202020627574746F6E4C6162656C3A202256657220446574616C6C65';
wwv_flow_api.g_varchar2_table(8) := '222C0D0A202020202020202020202020627574746F6E436C6173733A2022742D427574746F6E2D2D69636F6E20742D427574746F6E2D2D736D616C6C222C0D0A20202020202020202020202073686F7749636F6E3A202266612D706C7573222C0D0A2020';
wwv_flow_api.g_varchar2_table(9) := '202020202020202020206869646549636F6E3A202266612D6D696E7573222C0D0A2020202020202020202020206C6F6164696E6749636F6E3A202266612D726566726573682066612D616E696D2D7370696E222C0D0A2020202020202020202020207368';
wwv_flow_api.g_varchar2_table(10) := '6F77546F6F6C626172427574746F6E733A20747275652C0D0A202020202020202020202020657870616E64416C6C4C6162656C3A2022457870616E64697220546F646F222C0D0A202020202020202020202020636F6C6C61707365416C6C4C6162656C3A';
wwv_flow_api.g_varchar2_table(11) := '2022436F6E747261657220546F646F220D0A20202020202020207D2C206F7074696F6E73293B0D0A20202020202020200D0A20202020202020202F2F2056616C69646163696F6E65730D0A2020202020202020696620282173657474696E67732E616A61';
wwv_flow_api.g_varchar2_table(12) := '784964656E74696669657229207B0D0A202020202020202020202020617065782E64656275672E6572726F7228504C5547494E5F4E53202B20223A20616A61784964656E7469666965722065732072657175657269646F22293B0D0A2020202020202020';
wwv_flow_api.g_varchar2_table(13) := '2020202072657475726E3B0D0A20202020202020207D0D0A20202020202020200D0A2020202020202020696620282173657474696E67732E726567696F6E496429207B0D0A202020202020202020202020617065782E64656275672E6572726F7228504C';
wwv_flow_api.g_varchar2_table(14) := '5547494E5F4E53202B20223A20726567696F6E49642065732072657175657269646F22293B0D0A20202020202020202020202072657475726E3B0D0A20202020202020207D0D0A20202020202020200D0A2020202020202020617065782E64656275672E';
wwv_flow_api.g_varchar2_table(15) := '696E666F28504C5547494E5F4E53202B20223A20496E696369616C697A616E646F20706C7567696E222C2073657474696E6773293B0D0A20202020202020200D0A202020202020202076617220726567696F6E24203D202428222322202B207365747469';
wwv_flow_api.g_varchar2_table(16) := '6E67732E726567696F6E4964293B0D0A20202020202020200D0A20202020202020202F2F20427573636172207461626C612064656C204952202D20707565646520657374617220656E206469666572656E74657320756269636163696F6E65730D0A2020';
wwv_flow_api.g_varchar2_table(17) := '202020202020766172207265706F72745461626C6524203D20726567696F6E242E66696E6428227461626C652E612D4952522D7461626C6522292E666972737428293B0D0A20202020202020200D0A2020202020202020696620287265706F7274546162';
wwv_flow_api.g_varchar2_table(18) := '6C65242E6C656E677468203D3D3D203029207B0D0A202020202020202020202020617065782E64656275672E6572726F7228504C5547494E5F4E53202B20223A204E6F20736520656E636F6E7472C3B3207461626C612064656C20495222293B0D0A2020';
wwv_flow_api.g_varchar2_table(19) := '2020202020202020202072657475726E3B0D0A20202020202020207D0D0A20202020202020200D0A2020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A205461626C6120656E636F6E74726164612C2049443A';
wwv_flow_api.g_varchar2_table(20) := '2022202B207265706F72745461626C65242E61747472282269642229293B0D0A20202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A204E6F726D616C697A6172206E6F6D62726520646520636F6C756D6E61207061726120';
wwv_flow_api.g_varchar2_table(21) := '636F6D706172616369C3B36E0D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E206E6F726D616C697A65436F6C756D6E4E616D65286E616D6529207B0D0A20202020202020202020202069662028216E616D65292072657475';
wwv_flow_api.g_varchar2_table(22) := '726E2022223B0D0A20202020202020202020202072657475726E206E616D652E746F55707065724361736528292E7265706C616365282F5F2F672C20272027292E7265706C616365282F5C732B2F672C20272027292E7472696D28293B0D0A2020202020';
wwv_flow_api.g_varchar2_table(23) := '2020207D0D0A20202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A204F6274656E657220686561646572732064656C2049520D0A2020202020202020202A20427573636120656E20656C20737469636B7920686561646572';
wwv_flow_api.g_varchar2_table(24) := '207369206578697374652C2073696E6F20656E206C61207461626C61206F726967696E616C0D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E2067657448656164657243656C6C732829207B0D0A2020202020202020202020';
wwv_flow_api.g_varchar2_table(25) := '202F2F204F504349C3934E20313A2042757363617220656E20737469636B792068656164657220286DC3A17320636F6E666961626C6520736920657869737465290D0A20202020202020202020202076617220737469636B7948656164657273203D2072';
wwv_flow_api.g_varchar2_table(26) := '6567696F6E242E66696E6428222E742D6668742D74686561642074682E612D4952522D68656164657222293B0D0A2020202020202020202020200D0A20202020202020202020202069662028737469636B79486561646572732E6C656E677468203E2030';
wwv_flow_api.g_varchar2_table(27) := '29207B0D0A20202020202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A205573616E646F20737469636B792068656164657273202822202B20737469636B79486561646572732E6C656E67746820';
wwv_flow_api.g_varchar2_table(28) := '2B202220636F6C756D6E61732922293B0D0A2020202020202020202020202020202072657475726E20737469636B79486561646572733B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A2020202020202020202020202F2F';
wwv_flow_api.g_varchar2_table(29) := '204F504349C3934E20323A2042757363617220656E207461626C61206F726967696E616C0D0A202020202020202020202020766172206F726967696E616C48656164657273203D20726567696F6E242E66696E64282274682E612D4952522D6865616465';
wwv_flow_api.g_varchar2_table(30) := '7222293B0D0A2020202020202020202020200D0A202020202020202020202020696620286F726967696E616C486561646572732E6C656E677468203E203029207B0D0A20202020202020202020202020202020617065782E64656275672E696E666F2850';
wwv_flow_api.g_varchar2_table(31) := '4C5547494E5F4E53202B20223A205573616E646F2068656164657273206F726967696E616C6573202822202B206F726967696E616C486561646572732E6C656E677468202B202220636F6C756D6E61732922293B0D0A2020202020202020202020202020';
wwv_flow_api.g_varchar2_table(32) := '202072657475726E206F726967696E616C486561646572733B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A202020202020202020202020617065782E64656275672E6572726F7228504C5547494E5F4E53202B20223A20';
wwv_flow_api.g_varchar2_table(33) := '4E6F20736520656E636F6E747261726F6E206865616465727322293B0D0A20202020202020202020202072657475726E2024285B5D293B0D0A20202020202020207D0D0A20202020202020200D0A20202020202020202F2A2A0D0A202020202020202020';
wwv_flow_api.g_varchar2_table(34) := '2A2042757363617220C3AD6E6469636520646520636F6C756D6E610D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E2066696E64436F6C756D6E496E6465782868656164657243656C6C732C20636F6C756D6E4E616D652920';
wwv_flow_api.g_varchar2_table(35) := '7B0D0A20202020202020202020202076617220666F756E64496E646578203D202D313B0D0A2020202020202020202020200D0A202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A2042757363616E';
wwv_flow_api.g_varchar2_table(36) := '646F20636F6C756D6E613A202722202B20636F6C756D6E4E616D65202B20222722293B0D0A2020202020202020202020200D0A2020202020202020202020202F2F205052494F524944414420313A2042C3BA737175656461206469726563746120706F72';
wwv_flow_api.g_varchar2_table(37) := '2049442064656C203C74683E0D0A20202020202020202020202068656164657243656C6C732E656163682866756E6374696F6E28696E64657829207B0D0A20202020202020202020202020202020766172206865616465724964203D2024287468697329';
wwv_flow_api.g_varchar2_table(38) := '2E617474722822696422293B0D0A202020202020202020202020202020200D0A20202020202020202020202020202020696620286865616465724964203D3D3D20636F6C756D6E4E616D6529207B0D0A2020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(39) := '666F756E64496E646578203D20696E6465783B0D0A2020202020202020202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20E29C9320436F6C756D6E6120656E636F6E747261646120706F722049';
wwv_flow_api.g_varchar2_table(40) := '4420656E20C3AD6E646963652022202B20696E646578293B0D0A202020202020202020202020202020202020202072657475726E2066616C73653B202F2F20627265616B0D0A202020202020202020202020202020207D0D0A2020202020202020202020';
wwv_flow_api.g_varchar2_table(41) := '207D293B0D0A2020202020202020202020200D0A2020202020202020202020202F2F205052494F524944414420323A2042C3BA73717565646120706F7220746578746F206E6F726D616C697A61646F0D0A20202020202020202020202069662028666F75';
wwv_flow_api.g_varchar2_table(42) := '6E64496E646578203D3D3D202D3129207B0D0A20202020202020202020202020202020766172206E6F726D616C697A6564536561726368203D206E6F726D616C697A65436F6C756D6E4E616D6528636F6C756D6E4E616D65293B0D0A2020202020202020';
wwv_flow_api.g_varchar2_table(43) := '20202020202020200D0A2020202020202020202020202020202068656164657243656C6C732E656163682866756E6374696F6E28696E64657829207B0D0A202020202020202020202020202020202020202076617220247468203D20242874686973293B';
wwv_flow_api.g_varchar2_table(44) := '0D0A20202020202020202020202020202020202020207661722068656164657254657874203D202474682E7465787428292E7472696D28293B0D0A2020202020202020202020202020202020202020766172206E6F726D616C697A656448656164657220';
wwv_flow_api.g_varchar2_table(45) := '3D206E6F726D616C697A65436F6C756D6E4E616D652868656164657254657874293B0D0A202020202020202020202020202020202020202076617220246C696E6B203D202474682E66696E642822615B646174612D636F6C756D6E5D22293B0D0A202020';
wwv_flow_api.g_varchar2_table(46) := '20202020202020202020202020202020207661722064617461436F6C756D6E203D20246C696E6B2E6C656E677468203E2030203F20246C696E6B2E617474722822646174612D636F6C756D6E2229203A206E756C6C3B0D0A202020202020202020202020';
wwv_flow_api.g_varchar2_table(47) := '20202020202020200D0A2020202020202020202020202020202020202020696620286E6F726D616C697A6564486561646572203D3D3D206E6F726D616C697A6564536561726368207C7C200D0A2020202020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(48) := '2064617461436F6C756D6E203D3D3D20636F6C756D6E4E616D65207C7C0D0A20202020202020202020202020202020202020202020202068656164657254657874203D3D3D20636F6C756D6E4E616D6529207B0D0A202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(49) := '202020202020202020666F756E64496E646578203D20696E6465783B0D0A202020202020202020202020202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20E29C9320436F6C756D6E6120656E63';
wwv_flow_api.g_varchar2_table(50) := '6F6E747261646120706F7220746578746F20656E20C3AD6E646963652022202B20696E646578293B0D0A20202020202020202020202020202020202020202020202072657475726E2066616C73653B202F2F20627265616B0D0A20202020202020202020';
wwv_flow_api.g_varchar2_table(51) := '202020202020202020207D0D0A202020202020202020202020202020207D293B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A2020202020202020202020202F2F205369206E6F20736520656E636F6E7472C3B32C206D6F';
wwv_flow_api.g_varchar2_table(52) := '7374726172206865616465727320646973706F6E69626C65730D0A20202020202020202020202069662028666F756E64496E646578203D3D3D202D3129207B0D0A20202020202020202020202020202020617065782E64656275672E6572726F7228504C';
wwv_flow_api.g_varchar2_table(53) := '5547494E5F4E53202B20223A20E29C97204E6F20736520656E636F6E7472C3B320636F6C756D6E613A202722202B20636F6C756D6E4E616D65202B20222722293B0D0A20202020202020202020202020202020617065782E64656275672E6572726F7228';
wwv_flow_api.g_varchar2_table(54) := '504C5547494E5F4E53202B20223A204865616465727320646973706F6E69626C65733A22293B0D0A2020202020202020202020202020202068656164657243656C6C732E656163682866756E6374696F6E28696E64657829207B0D0A2020202020202020';
wwv_flow_api.g_varchar2_table(55) := '20202020202020202020202076617220247468203D20242874686973293B0D0A2020202020202020202020202020202020202020766172206964203D202474682E617474722822696422293B0D0A20202020202020202020202020202020202020207661';
wwv_flow_api.g_varchar2_table(56) := '722074657874203D202474682E7465787428292E7472696D28293B0D0A2020202020202020202020202020202020202020617065782E64656275672E6572726F7228504C5547494E5F4E53202B20223A2020205B22202B20696E646578202B20225D2069';
wwv_flow_api.g_varchar2_table(57) := '643D2722202B206964202B20222720746578743D2722202B2074657874202B20222722293B0D0A202020202020202020202020202020207D293B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A2020202020202020202020';
wwv_flow_api.g_varchar2_table(58) := '2072657475726E20666F756E64496E6465783B0D0A20202020202020207D0D0A20202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A20496E79656374617220626F746F6E657320646520636F6E74726F6C20656E20656C20';
wwv_flow_api.g_varchar2_table(59) := '746F6F6C6261720D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E20696E6A656374546F6F6C626172427574746F6E732829207B0D0A202020202020202020202020696620282173657474696E67732E73686F77546F6F6C62';
wwv_flow_api.g_varchar2_table(60) := '6172427574746F6E7329207B0D0A20202020202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20426F746F6E657320646520746F6F6C62617220646573686162696C697461646F7322293B0D0A20';
wwv_flow_api.g_varchar2_table(61) := '20202020202020202020202020202072657475726E3B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20496E7965';
wwv_flow_api.g_varchar2_table(62) := '6374616E646F20626F746F6E657320656E20746F6F6C62617222293B0D0A2020202020202020202020200D0A20202020202020202020202076617220746F6F6C62617224203D20726567696F6E242E66696E6428222E612D4952522D746F6F6C62617222';
wwv_flow_api.g_varchar2_table(63) := '293B0D0A2020202020202020202020200D0A20202020202020202020202069662028746F6F6C626172242E6C656E677468203D3D3D203029207B0D0A20202020202020202020202020202020617065782E64656275672E7761726E28504C5547494E5F4E';
wwv_flow_api.g_varchar2_table(64) := '53202B20223A204E6F20736520656E636F6E7472C3B320746F6F6C62617222293B0D0A2020202020202020202020202020202072657475726E3B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A2020202020202020202020';
wwv_flow_api.g_varchar2_table(65) := '207661722072696768744172656124203D20746F6F6C626172242E66696E6428222E612D4952522D627574746F6E7322293B0D0A2020202020202020202020200D0A20202020202020202020202069662028726967687441726561242E6C656E67746820';
wwv_flow_api.g_varchar2_table(66) := '3D3D3D203029207B0D0A20202020202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20437265616E646F20636F6E74656E65646F7220646520626F746F6E657322293B0D0A202020202020202020';
wwv_flow_api.g_varchar2_table(67) := '2020202020202072696768744172656124203D202428273C64697620636C6173733D22612D4952522D627574746F6E73223E3C2F6469763E27293B0D0A20202020202020202020202020202020746F6F6C626172242E617070656E642872696768744172';
wwv_flow_api.g_varchar2_table(68) := '656124293B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A2020202020202020202020202F2F20457669746172206475706C696361646F730D0A20202020202020202020202069662028726967687441726561242E66696E';
wwv_flow_api.g_varchar2_table(69) := '6428222E6A732D69722D64657461696C2D657870616E642D616C6C22292E6C656E677468203E203029207B0D0A20202020202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20426F746F6E657320';
wwv_flow_api.g_varchar2_table(70) := '7961206578697374656E22293B0D0A2020202020202020202020202020202072657475726E3B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A20202020202020202020202076617220627574746F6E47726F757024203D20';
wwv_flow_api.g_varchar2_table(71) := '2428273C64697620636C6173733D22612D4952522D627574746F6E47726F7570206A732D69722D64657461696C2D636F6E74726F6C73223E3C2F6469763E27293B0D0A2020202020202020202020200D0A20202020202020202020202076617220657870';
wwv_flow_api.g_varchar2_table(72) := '616E6442746E24203D202428273C627574746F6E20747970653D22627574746F6E222027202B0D0A202020202020202020202020202020202020202020202020202020202027636C6173733D22612D427574746F6E20612D4952522D627574746F6E2061';
wwv_flow_api.g_varchar2_table(73) := '2D4952522D627574746F6E2D2D616374696F6E73206A732D69722D64657461696C2D657870616E642D616C6C222027202B0D0A2020202020202020202020202020202020202020202020202020202020277469746C653D2227202B20617065782E757469';
wwv_flow_api.g_varchar2_table(74) := '6C2E65736361706548544D4C2873657474696E67732E657870616E64416C6C4C6162656C29202B2027223E27202B0D0A2020202020202020202020202020202020202020202020202020202020273C7370616E20636C6173733D22612D49636F6E202720';
wwv_flow_api.g_varchar2_table(75) := '2B2073657474696E67732E73686F7749636F6E202B20272220617269612D68696464656E3D2274727565223E3C2F7370616E3E27202B0D0A2020202020202020202020202020202020202020202020202020202020273C7370616E20636C6173733D2261';
wwv_flow_api.g_varchar2_table(76) := '2D4952522D627574746F6E2D6C6162656C223E27202B20617065782E7574696C2E65736361706548544D4C2873657474696E67732E657870616E64416C6C4C6162656C29202B20273C2F7370616E3E27202B0D0A20202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(77) := '20202020202020202020202020273C2F627574746F6E3E27293B0D0A2020202020202020202020200D0A20202020202020202020202076617220636F6C6C6170736542746E24203D202428273C627574746F6E20747970653D22627574746F6E22202720';
wwv_flow_api.g_varchar2_table(78) := '2B0D0A2020202020202020202020202020202020202020202020202020202020202027636C6173733D22612D427574746F6E20612D4952522D627574746F6E20612D4952522D627574746F6E2D2D616374696F6E73206A732D69722D64657461696C2D63';
wwv_flow_api.g_varchar2_table(79) := '6F6C6C617073652D616C6C222027202B0D0A20202020202020202020202020202020202020202020202020202020202020277469746C653D2227202B20617065782E7574696C2E65736361706548544D4C2873657474696E67732E636F6C6C6170736541';
wwv_flow_api.g_varchar2_table(80) := '6C6C4C6162656C29202B2027223E27202B0D0A20202020202020202020202020202020202020202020202020202020202020273C7370616E20636C6173733D22612D49636F6E2027202B2073657474696E67732E6869646549636F6E202B202722206172';
wwv_flow_api.g_varchar2_table(81) := '69612D68696464656E3D2274727565223E3C2F7370616E3E27202B0D0A20202020202020202020202020202020202020202020202020202020202020273C7370616E20636C6173733D22612D4952522D627574746F6E2D6C6162656C223E27202B206170';
wwv_flow_api.g_varchar2_table(82) := '65782E7574696C2E65736361706548544D4C2873657474696E67732E636F6C6C61707365416C6C4C6162656C29202B20273C2F7370616E3E27202B0D0A20202020202020202020202020202020202020202020202020202020202020273C2F627574746F';
wwv_flow_api.g_varchar2_table(83) := '6E3E27293B0D0A2020202020202020202020200D0A202020202020202020202020657870616E6442746E242E6F6E2822636C69636B2E697264657461696C222C2066756E6374696F6E286529207B0D0A20202020202020202020202020202020652E7072';
wwv_flow_api.g_varchar2_table(84) := '6576656E7444656661756C7428293B0D0A2020202020202020202020202020202073686F77416C6C28293B0D0A2020202020202020202020207D293B0D0A2020202020202020202020200D0A202020202020202020202020636F6C6C6170736542746E24';
wwv_flow_api.g_varchar2_table(85) := '2E6F6E2822636C69636B2E697264657461696C222C2066756E6374696F6E286529207B0D0A20202020202020202020202020202020652E70726576656E7444656661756C7428293B0D0A2020202020202020202020202020202068696465416C6C28293B';
wwv_flow_api.g_varchar2_table(86) := '0D0A2020202020202020202020207D293B0D0A2020202020202020202020200D0A202020202020202020202020627574746F6E47726F7570242E617070656E6428657870616E6442746E24292E617070656E6428636F6C6C6170736542746E24293B0D0A';
wwv_flow_api.g_varchar2_table(87) := '202020202020202020202020726967687441726561242E70726570656E6428627574746F6E47726F757024293B0D0A2020202020202020202020200D0A202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B';
wwv_flow_api.g_varchar2_table(88) := '20223A20426F746F6E657320616772656761646F7320616C20746F6F6C62617222293B0D0A20202020202020207D0D0A20202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A20496E79656374617220626F746F6E65732065';
wwv_flow_api.g_varchar2_table(89) := '6E2066696C61730D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E20696E6A656374427574746F6E732829207B0D0A202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A';
wwv_flow_api.g_varchar2_table(90) := '20496E79656374616E646F20626F746F6E657320656E2066696C617322293B0D0A2020202020202020202020200D0A2020202020202020202020202F2F204F6274656E657220686561646572732028737469636B79206F206F726967696E616C290D0A20';
wwv_flow_api.g_varchar2_table(91) := '20202020202020202020207661722068656164657243656C6C73203D2067657448656164657243656C6C7328293B0D0A2020202020202020202020200D0A2020202020202020202020206966202868656164657243656C6C732E6C656E677468203D3D3D';
wwv_flow_api.g_varchar2_table(92) := '203029207B0D0A20202020202020202020202020202020617065782E64656275672E6572726F7228504C5547494E5F4E53202B20223A204E6F20686179206865616465727320646973706F6E69626C657322293B0D0A2020202020202020202020202020';
wwv_flow_api.g_varchar2_table(93) := '202072657475726E3B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A2020202020202020202020202F2F2042757363617220C3AD6E6469636520646520636F6C756D6E6120747269676765720D0A20202020202020202020';
wwv_flow_api.g_varchar2_table(94) := '20207661722074726967676572436F6C756D6E496E646578203D2066696E64436F6C756D6E496E6465782868656164657243656C6C732C2073657474696E67732E74726967676572436F6C756D6E293B0D0A2020202020202020202020200D0A20202020';
wwv_flow_api.g_varchar2_table(95) := '20202020202020206966202874726967676572436F6C756D6E496E646578203D3D3D202D3129207B0D0A2020202020202020202020202020202072657475726E3B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A20202020';
wwv_flow_api.g_varchar2_table(96) := '20202020202020202F2F204275736361722074626F6479202D20707565646520657374617220656E20742D6668742D74626F6479206F20646972656374616D656E746520656E206C61207461626C610D0A2020202020202020202020207661722074626F';
wwv_flow_api.g_varchar2_table(97) := '647924203D20726567696F6E242E66696E6428222E742D6668742D74626F64792074626F64792C207461626C652E612D4952522D7461626C652074626F647922292E666972737428293B0D0A2020202020202020202020200D0A20202020202020202020';
wwv_flow_api.g_varchar2_table(98) := '20206966202874626F6479242E6C656E677468203D3D3D203029207B0D0A20202020202020202020202020202020617065782E64656275672E6572726F7228504C5547494E5F4E53202B20223A204E6F20736520656E636F6E7472C3B32074626F647922';
wwv_flow_api.g_varchar2_table(99) := '293B0D0A2020202020202020202020202020202072657475726E3B0D0A2020202020202020202020207D0D0A2020202020202020202020200D0A202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A';
wwv_flow_api.g_varchar2_table(100) := '2054626F647920656E636F6E747261646F2C2070726F636573616E646F2066696C617322293B0D0A2020202020202020202020200D0A20202020202020202020202076617220726F77436F756E74203D20303B0D0A202020202020202020202020766172';
wwv_flow_api.g_varchar2_table(101) := '20736B6970436F756E74203D20303B0D0A2020202020202020202020200D0A20202020202020202020202074626F6479242E66696E642822747222292E656163682866756E6374696F6E2829207B0D0A2020202020202020202020202020202076617220';
wwv_flow_api.g_varchar2_table(102) := '726F7724203D20242874686973293B0D0A202020202020202020202020202020207661722063656C6C73203D20726F77242E6368696C6472656E2822746422293B0D0A202020202020202020202020202020200D0A202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(103) := '202F2F2053616C7461722066696C61732073696E2063656C6461730D0A202020202020202020202020202020206966202863656C6C732E6C656E677468203D3D3D203029207B0D0A202020202020202020202020202020202020202072657475726E3B0D';
wwv_flow_api.g_varchar2_table(104) := '0A202020202020202020202020202020207D0D0A202020202020202020202020202020200D0A202020202020202020202020202020202F2F2056616C6964617220C3AD6E646963650D0A2020202020202020202020202020202069662028747269676765';
wwv_flow_api.g_varchar2_table(105) := '72436F6C756D6E496E646578203E3D2063656C6C732E6C656E67746829207B0D0A2020202020202020202020202020202020202020736B6970436F756E742B2B3B0D0A202020202020202020202020202020202020202072657475726E3B0D0A20202020';
wwv_flow_api.g_varchar2_table(106) := '2020202020202020202020207D0D0A202020202020202020202020202020200D0A20202020202020202020202020202020766172207472696767657243656C6C24203D20242863656C6C735B74726967676572436F6C756D6E496E6465785D293B0D0A20';
wwv_flow_api.g_varchar2_table(107) := '2020202020202020202020202020200D0A202020202020202020202020202020202F2F2053616C746172207369207961207469656E6520626F74C3B36E0D0A20202020202020202020202020202020696620287472696767657243656C6C242E66696E64';
wwv_flow_api.g_varchar2_table(108) := '28222E6A732D69722D64657461696C2D62746E22292E6C656E677468203E203029207B0D0A202020202020202020202020202020202020202072657475726E3B0D0A202020202020202020202020202020207D0D0A202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(109) := '200D0A202020202020202020202020202020202F2F20457874726165722062696E642076616C7565730D0A202020202020202020202020202020207661722062696E6456616C756573203D207B7D3B0D0A20202020202020202020202020202020766172';
wwv_flow_api.g_varchar2_table(110) := '20686173416C6C42696E6473203D20747275653B0D0A202020202020202020202020202020200D0A202020202020202020202020202020206966202873657474696E67732E62696E64436F6C756D6E732026262073657474696E67732E62696E64436F6C';
wwv_flow_api.g_varchar2_table(111) := '756D6E732E6C656E677468203E203029207B0D0A202020202020202020202020202020202020202073657474696E67732E62696E64436F6C756D6E732E666F72456163682866756E6374696F6E2862696E64436F6E66696729207B0D0A20202020202020';
wwv_flow_api.g_varchar2_table(112) := '202020202020202020202020202020202076617220636F6C496E646578203D2066696E64436F6C756D6E496E6465782868656164657243656C6C732C2062696E64436F6E6669672E636F6C756D6E293B0D0A202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(113) := '2020202020200D0A20202020202020202020202020202020202020202020202069662028636F6C496E64657820213D3D202D3120262620636F6C496E646578203C2063656C6C732E6C656E67746829207B0D0A2020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(114) := '20202020202020202020207661722063656C6C56616C7565203D20242863656C6C735B636F6C496E6465785D292E7465787428292E7472696D28293B0D0A2020202020202020202020202020202020202020202020202020202062696E6456616C756573';
wwv_flow_api.g_varchar2_table(115) := '5B62696E64436F6E6669672E62696E645661725D203D2063656C6C56616C75653B0D0A2020202020202020202020202020202020202020202020207D20656C7365207B0D0A20202020202020202020202020202020202020202020202020202020617065';
wwv_flow_api.g_varchar2_table(116) := '782E64656275672E7761726E28504C5547494E5F4E53202B20223A204E6F207365207075646F20657874726165722062696E643A2022202B2062696E64436F6E6669672E636F6C756D6E293B0D0A20202020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(117) := '202020202020686173416C6C42696E6473203D2066616C73653B0D0A2020202020202020202020202020202020202020202020207D0D0A20202020202020202020202020202020202020207D293B0D0A202020202020202020202020202020207D0D0A20';
wwv_flow_api.g_varchar2_table(118) := '2020202020202020202020202020200D0A202020202020202020202020202020206966202821686173416C6C42696E647329207B0D0A2020202020202020202020202020202020202020736B6970436F756E742B2B3B0D0A202020202020202020202020';
wwv_flow_api.g_varchar2_table(119) := '202020202020202072657475726E3B0D0A202020202020202020202020202020207D0D0A202020202020202020202020202020200D0A202020202020202020202020202020202F2F20437265617220626F74C3B36E0D0A20202020202020202020202020';
wwv_flow_api.g_varchar2_table(120) := '20202076617220756E697175654964203D202264657461696C5F22202B204D6174682E72616E646F6D28292E746F537472696E67283336292E73756273747228322C2039293B0D0A2020202020202020202020202020202076617220627574746F6E2420';
wwv_flow_api.g_varchar2_table(121) := '3D202428273C627574746F6E20747970653D22627574746F6E222027202B0D0A20202020202020202020202020202020202020202020202020202020202027636C6173733D22742D427574746F6E2027202B2073657474696E67732E627574746F6E436C';
wwv_flow_api.g_varchar2_table(122) := '617373202B2027206A732D69722D64657461696C2D62746E222027202B0D0A20202020202020202020202020202020202020202020202020202020202027646174612D62696E642D76616C7565733D5C2727202B204A534F4E2E737472696E6769667928';
wwv_flow_api.g_varchar2_table(123) := '62696E6456616C75657329202B20275C272027202B0D0A20202020202020202020202020202020202020202020202020202020202027646174612D726F772D69643D2227202B20756E697175654964202B2027222027202B0D0A20202020202020202020';
wwv_flow_api.g_varchar2_table(124) := '2020202020202020202020202020202020202020277469746C653D2227202B20617065782E7574696C2E65736361706548544D4C2873657474696E67732E627574746F6E4C6162656C29202B2027223E27202B0D0A202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(125) := '202020202020202020202020202020273C7370616E20636C6173733D22742D49636F6E2027202B2073657474696E67732E73686F7749636F6E202B20272220617269612D68696464656E3D2274727565223E3C2F7370616E3E27202B0D0A202020202020';
wwv_flow_api.g_varchar2_table(126) := '202020202020202020202020202020202020202020202020273C7370616E20636C6173733D22742D427574746F6E2D6C6162656C223E27202B20617065782E7574696C2E65736361706548544D4C2873657474696E67732E627574746F6E4C6162656C29';
wwv_flow_api.g_varchar2_table(127) := '202B20273C2F7370616E3E27202B0D0A202020202020202020202020202020202020202020202020202020202020273C2F627574746F6E3E27293B0D0A202020202020202020202020202020200D0A202020202020202020202020202020207472696767';
wwv_flow_api.g_varchar2_table(128) := '657243656C6C242E68746D6C28627574746F6E24293B0D0A202020202020202020202020202020200D0A20202020202020202020202020202020627574746F6E242E6F6E2822636C69636B2E697264657461696C222C2066756E6374696F6E286529207B';
wwv_flow_api.g_varchar2_table(129) := '0D0A2020202020202020202020202020202020202020652E70726576656E7444656661756C7428293B0D0A202020202020202020202020202020202020202068616E646C65427574746F6E436C69636B28242874686973292C20726F7724293B0D0A2020';
wwv_flow_api.g_varchar2_table(130) := '20202020202020202020202020207D293B0D0A202020202020202020202020202020200D0A20202020202020202020202020202020726F77436F756E742B2B3B0D0A2020202020202020202020207D293B0D0A2020202020202020202020200D0A202020';
wwv_flow_api.g_varchar2_table(131) := '202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20496E7965636369C3B36E20636F6D706C657461202D2022202B20726F77436F756E74202B202220626F746F6E65732C2022202B20736B6970436F756E';
wwv_flow_api.g_varchar2_table(132) := '74202B2022206F6D697469646F7322293B0D0A20202020202020207D0D0A20202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A204D616E656A617220636C69636B0D0A2020202020202020202A2F0D0A2020202020202020';
wwv_flow_api.g_varchar2_table(133) := '66756E6374696F6E2068616E646C65427574746F6E436C69636B28627574746F6E242C20726F772429207B0D0A20202020202020202020202076617220726F774964203D20627574746F6E242E646174612822726F772D696422293B0D0A202020202020';
wwv_flow_api.g_varchar2_table(134) := '2020202020207661722064657461696C526F774964203D202274722D64657461696C2D22202B20726F7749643B0D0A202020202020202020202020766172206578697374696E6744657461696C24203D202428222322202B2064657461696C526F774964';
wwv_flow_api.g_varchar2_table(135) := '293B0D0A2020202020202020202020207661722069636F6E24203D20627574746F6E242E66696E6428222E742D49636F6E22293B0D0A2020202020202020202020200D0A202020202020202020202020696620286578697374696E6744657461696C242E';
wwv_flow_api.g_varchar2_table(136) := '6C656E677468203E203029207B0D0A2020202020202020202020202020202076617220697356697369626C65203D206578697374696E6744657461696C242E697328223A76697369626C6522293B0D0A2020202020202020202020202020202065786973';
wwv_flow_api.g_varchar2_table(137) := '74696E6744657461696C242E746F67676C6528293B0D0A2020202020202020202020202020202069636F6E242E746F67676C65436C6173732873657474696E67732E73686F7749636F6E202B20222022202B2073657474696E67732E6869646549636F6E';
wwv_flow_api.g_varchar2_table(138) := '293B0D0A2020202020202020202020202020202064657461696C43616368655B64657461696C526F7749645D2E76697369626C65203D2021697356697369626C653B0D0A2020202020202020202020202020202072657475726E3B0D0A20202020202020';
wwv_flow_api.g_varchar2_table(139) := '20202020207D0D0A2020202020202020202020200D0A2020202020202020202020206C6F616444657461696C28627574746F6E242C20726F77242C20726F7749642C2064657461696C526F7749642C2069636F6E24293B0D0A20202020202020207D0D0A';
wwv_flow_api.g_varchar2_table(140) := '20202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A2043617267617220646574616C6C652076696120414A41580D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E206C6F616444657461696C28';
wwv_flow_api.g_varchar2_table(141) := '627574746F6E242C20726F77242C20726F7749642C2064657461696C526F7749642C2069636F6E2429207B0D0A2020202020202020202020207661722062696E6456616C756573203D20627574746F6E242E64617461282262696E642D76616C75657322';
wwv_flow_api.g_varchar2_table(142) := '293B0D0A20202020202020202020202076617220636F6C5370616E203D20726F77242E6368696C6472656E2822746422292E6C656E6774683B0D0A2020202020202020202020200D0A202020202020202020202020617065782E64656275672E696E666F';
wwv_flow_api.g_varchar2_table(143) := '28504C5547494E5F4E53202B20223A2043617267616E646F20646574616C6C652076696120414A415822293B0D0A2020202020202020202020200D0A202020202020202020202020627574746F6E242E70726F70282264697361626C6564222C20747275';
wwv_flow_api.g_varchar2_table(144) := '65293B0D0A20202020202020202020202069636F6E242E72656D6F7665436C6173732873657474696E67732E73686F7749636F6E202B20222022202B2073657474696E67732E6869646549636F6E292E616464436C6173732873657474696E67732E6C6F';
wwv_flow_api.g_varchar2_table(145) := '6164696E6749636F6E293B0D0A2020202020202020202020200D0A202020202020202020202020617065782E7365727665722E706C7567696E280D0A2020202020202020202020202020202073657474696E67732E616A61784964656E7469666965722C';
wwv_flow_api.g_varchar2_table(146) := '0D0A202020202020202020202020202020207B207830313A204A534F4E2E737472696E676966792862696E6456616C75657329207D2C0D0A202020202020202020202020202020207B0D0A20202020202020202020202020202020202020206461746154';
wwv_flow_api.g_varchar2_table(147) := '7970653A202268746D6C222C0D0A2020202020202020202020202020202020202020737563636573733A2066756E6374696F6E2868746D6C29207B0D0A202020202020202020202020202020202020202020202020617065782E64656275672E696E666F';
wwv_flow_api.g_varchar2_table(148) := '28504C5547494E5F4E53202B20223A20446574616C6C65206361726761646F20657869746F73616D656E746522293B0D0A2020202020202020202020202020202020202020202020200D0A20202020202020202020202020202020202020202020202076';
wwv_flow_api.g_varchar2_table(149) := '61722064657461696C526F7724203D202428273C74722069643D2227202B2064657461696C526F774964202B20272220636C6173733D2269722D64657461696C2D726F77223E27202B0D0A20202020202020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(150) := '20202020202020202020202020202020273C746420636F6C7370616E3D2227202B20636F6C5370616E202B20272220636C6173733D2269722D64657461696C2D63656C6C223E27202B0D0A20202020202020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(151) := '2020202020202020202020202020202068746D6C202B0D0A2020202020202020202020202020202020202020202020202020202020202020202020202020202020273C2F74643E3C2F74723E27293B0D0A20202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(152) := '20202020200D0A202020202020202020202020202020202020202020202020726F77242E61667465722864657461696C526F7724293B0D0A2020202020202020202020202020202020202020202020200D0A202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(153) := '20202020202064657461696C43616368655B64657461696C526F7749645D203D207B0D0A20202020202020202020202020202020202020202020202020202020726F773A2064657461696C526F77242C0D0A202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(154) := '2020202020202020202076697369626C653A20747275650D0A2020202020202020202020202020202020202020202020207D3B0D0A2020202020202020202020202020202020202020202020200D0A202020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(155) := '202020627574746F6E242E70726F70282264697361626C6564222C2066616C7365293B0D0A20202020202020202020202020202020202020202020202069636F6E242E72656D6F7665436C6173732873657474696E67732E6C6F6164696E6749636F6E29';
wwv_flow_api.g_varchar2_table(156) := '2E616464436C6173732873657474696E67732E6869646549636F6E293B0D0A20202020202020202020202020202020202020207D2C0D0A20202020202020202020202020202020202020206572726F723A2066756E6374696F6E286A715848522C207465';
wwv_flow_api.g_varchar2_table(157) := '78745374617475732C206572726F725468726F776E29207B0D0A202020202020202020202020202020202020202020202020617065782E64656275672E6572726F7228504C5547494E5F4E53202B20223A204572726F7220414A4158202D2022202B2074';
wwv_flow_api.g_varchar2_table(158) := '657874537461747573293B0D0A2020202020202020202020202020202020202020202020200D0A202020202020202020202020202020202020202020202020617065782E6D6573736167652E73686F774572726F7273285B7B0D0A202020202020202020';
wwv_flow_api.g_varchar2_table(159) := '20202020202020202020202020202020202020747970653A20226572726F72222C0D0A202020202020202020202020202020202020202020202020202020206C6F636174696F6E3A202270616765222C0D0A202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(160) := '202020202020202020206D6573736167653A20224572726F7220616C2063617267617220646574616C6C653A2022202B20286572726F725468726F776E207C7C2074657874537461747573292C0D0A202020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(161) := '20202020202020756E736166653A2066616C73650D0A2020202020202020202020202020202020202020202020207D5D293B0D0A2020202020202020202020202020202020202020202020200D0A20202020202020202020202020202020202020202020';
wwv_flow_api.g_varchar2_table(162) := '2020627574746F6E242E70726F70282264697361626C6564222C2066616C7365293B0D0A20202020202020202020202020202020202020202020202069636F6E242E72656D6F7665436C6173732873657474696E67732E6C6F6164696E6749636F6E292E';
wwv_flow_api.g_varchar2_table(163) := '616464436C6173732873657474696E67732E73686F7749636F6E293B0D0A20202020202020202020202020202020202020207D0D0A202020202020202020202020202020207D0D0A202020202020202020202020293B0D0A20202020202020207D0D0A20';
wwv_flow_api.g_varchar2_table(164) := '202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A20457870616E64697220746F646F730D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E2073686F77416C6C2829207B0D0A2020202020202020';
wwv_flow_api.g_varchar2_table(165) := '20202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20457870616E6469656E646F20746F646F7322293B0D0A2020202020202020202020200D0A202020202020202020202020726567696F6E242E66696E6428222E6A73';
wwv_flow_api.g_varchar2_table(166) := '2D69722D64657461696C2D62746E22292E656163682866756E6374696F6E2829207B0D0A2020202020202020202020202020202076617220627574746F6E24203D20242874686973293B0D0A2020202020202020202020202020202076617220726F7749';
wwv_flow_api.g_varchar2_table(167) := '64203D20627574746F6E242E646174612822726F772D696422293B0D0A202020202020202020202020202020207661722064657461696C526F774964203D202274722D64657461696C2D22202B20726F7749643B0D0A2020202020202020202020202020';
wwv_flow_api.g_varchar2_table(168) := '2020766172206578697374696E6744657461696C24203D202428222322202B2064657461696C526F774964293B0D0A202020202020202020202020202020207661722069636F6E24203D20627574746F6E242E66696E6428222E742D49636F6E22293B0D';
wwv_flow_api.g_varchar2_table(169) := '0A202020202020202020202020202020200D0A20202020202020202020202020202020696620286578697374696E6744657461696C242E6C656E677468203E203020262620216578697374696E6744657461696C242E697328223A76697369626C652229';
wwv_flow_api.g_varchar2_table(170) := '29207B0D0A20202020202020202020202020202020202020206578697374696E6744657461696C242E73686F7728293B0D0A202020202020202020202020202020202020202069636F6E242E72656D6F7665436C6173732873657474696E67732E73686F';
wwv_flow_api.g_varchar2_table(171) := '7749636F6E292E616464436C6173732873657474696E67732E6869646549636F6E293B0D0A202020202020202020202020202020202020202064657461696C43616368655B64657461696C526F7749645D2E76697369626C65203D20747275653B0D0A20';
wwv_flow_api.g_varchar2_table(172) := '2020202020202020202020202020207D20656C736520696620286578697374696E6744657461696C242E6C656E677468203D3D3D203029207B0D0A2020202020202020202020202020202020202020627574746F6E242E747269676765722822636C6963';
wwv_flow_api.g_varchar2_table(173) := '6B22293B0D0A202020202020202020202020202020207D0D0A2020202020202020202020207D293B0D0A20202020202020207D0D0A20202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A20436F6E747261657220746F646F';
wwv_flow_api.g_varchar2_table(174) := '730D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E2068696465416C6C2829207B0D0A202020202020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20436F6E74726179656E646F';
wwv_flow_api.g_varchar2_table(175) := '20746F646F7322293B0D0A2020202020202020202020200D0A202020202020202020202020726567696F6E242E66696E6428222E6A732D69722D64657461696C2D62746E22292E656163682866756E6374696F6E2829207B0D0A20202020202020202020';
wwv_flow_api.g_varchar2_table(176) := '20202020202076617220627574746F6E24203D20242874686973293B0D0A2020202020202020202020202020202076617220726F774964203D20627574746F6E242E646174612822726F772D696422293B0D0A2020202020202020202020202020202076';
wwv_flow_api.g_varchar2_table(177) := '61722064657461696C526F774964203D202274722D64657461696C2D22202B20726F7749643B0D0A20202020202020202020202020202020766172206578697374696E6744657461696C24203D202428222322202B2064657461696C526F774964293B0D';
wwv_flow_api.g_varchar2_table(178) := '0A202020202020202020202020202020207661722069636F6E24203D20627574746F6E242E66696E6428222E742D49636F6E22293B0D0A202020202020202020202020202020200D0A20202020202020202020202020202020696620286578697374696E';
wwv_flow_api.g_varchar2_table(179) := '6744657461696C242E6C656E677468203E2030202626206578697374696E6744657461696C242E697328223A76697369626C65222929207B0D0A20202020202020202020202020202020202020206578697374696E6744657461696C242E686964652829';
wwv_flow_api.g_varchar2_table(180) := '3B0D0A202020202020202020202020202020202020202069636F6E242E72656D6F7665436C6173732873657474696E67732E6869646549636F6E292E616464436C6173732873657474696E67732E73686F7749636F6E293B0D0A20202020202020202020';
wwv_flow_api.g_varchar2_table(181) := '2020202020202020202064657461696C43616368655B64657461696C526F7749645D2E76697369626C65203D2066616C73653B0D0A202020202020202020202020202020207D0D0A2020202020202020202020207D293B0D0A20202020202020207D0D0A';
wwv_flow_api.g_varchar2_table(182) := '20202020202020200D0A20202020202020202F2A2A0D0A2020202020202020202A205265667265736361720D0A2020202020202020202A2F0D0A202020202020202066756E6374696F6E20726566726573682829207B0D0A202020202020202020202020';
wwv_flow_api.g_varchar2_table(183) := '617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A2052656672657363616E646F20706C7567696E22293B0D0A20202020202020202020202064657461696C4361636865203D207B7D3B0D0A202020202020202020202020726567';
wwv_flow_api.g_varchar2_table(184) := '696F6E242E66696E6428222E6A732D69722D64657461696C2D636F6E74726F6C7322292E72656D6F766528293B0D0A202020202020202020202020696E6A656374546F6F6C626172427574746F6E7328293B0D0A202020202020202020202020696E6A65';
wwv_flow_api.g_varchar2_table(185) := '6374427574746F6E7328293B0D0A20202020202020207D0D0A20202020202020200D0A20202020202020202F2F20496E696369616C697A61720D0A2020202020202020696E6A656374427574746F6E7328293B0D0A2020202020202020696E6A65637454';
wwv_flow_api.g_varchar2_table(186) := '6F6F6C626172427574746F6E7328293B0D0A20202020202020200D0A2020202020202020617065782E64656275672E696E666F28504C5547494E5F4E53202B20223A20496E696369616C697A616369C3B36E20636F6D706C65746122293B0D0A20202020';
wwv_flow_api.g_varchar2_table(187) := '202020200D0A20202020202020202F2F204150492070C3BA626C6963610D0A202020202020202072657475726E207B0D0A20202020202020202020202073686F77416C6C3A2073686F77416C6C2C0D0A20202020202020202020202068696465416C6C3A';
wwv_flow_api.g_varchar2_table(188) := '2068696465416C6C2C0D0A202020202020202020202020726566726573683A20726566726573680D0A20202020202020207D3B0D0A202020207D3B0D0A202020200D0A7D2928617065782C20617065782E6A51756572792C20617065782E7574696C293B';
null;
end;
/
begin
wwv_flow_api.create_plugin_file(
 p_id=>wwv_flow_api.id(877133772616488531)
,p_plugin_id=>wwv_flow_api.id(877108040817220481)
,p_file_name=>'ir-detail-row.js'
,p_mime_type=>'application/javascript'
,p_file_charset=>'utf-8'
,p_file_content=>wwv_flow_api.varchar2_to_blob(wwv_flow_api.g_varchar2_table)
);
end;
/
prompt --application/end_environment
begin
wwv_flow_api.import_end(p_auto_install_sup_obj => nvl(wwv_flow_application_install.get_auto_install_sup_obj, false));
commit;
end;
/
set verify on feedback on define on
prompt  ...done

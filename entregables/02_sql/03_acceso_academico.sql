-- Exclusivamente proyecto académico SIN datos personales reales.
-- Acceso compartido sin login: cualquiera con la clave pública puede operar reportes.
-- RLS se mantiene activo. No usar estas políticas para un despliegue con datos privados.
begin;
grant usage on schema public to anon, authenticated;
revoke all on public.categorias, public.prioridades, public.estados_reporte,
  public.ubicaciones, public.perfiles, public.reportes, public.evidencias,
  public.historial_estados, public.notificaciones from anon, authenticated;
grant select on public.categorias, public.prioridades, public.estados_reporte,
  public.ubicaciones, public.perfiles, public.reportes, public.evidencias,
  public.historial_estados, public.notificaciones to anon, authenticated;

grant insert(titulo,descripcion,categoria_codigo,prioridad_codigo,estado_codigo,ubicacion_id,ubicacion_detalle,autor_id),
      update(titulo,descripcion,categoria_codigo,prioridad_codigo,estado_codigo,ubicacion_id,ubicacion_detalle,autor_id),
      delete on public.reportes to anon, authenticated;
grant insert(reporte_id,bucket,ruta_objeto,nombre_original,tipo_mime,tamano_bytes),
      update(bucket,ruta_objeto,nombre_original,tipo_mime,tamano_bytes),
      delete on public.evidencias to anon, authenticated;
grant insert(reporte_id,estado_codigo) on public.historial_estados to anon, authenticated;
grant insert(historial_id),update(leida_en) on public.notificaciones to anon, authenticated;
grant usage on sequence public.reportes_id_seq,public.historial_estados_id_seq,
  public.notificaciones_id_seq to anon, authenticated;

create policy demo_leer_categorias on public.categorias for select to anon, authenticated using(true);
create policy demo_leer_prioridades on public.prioridades for select to anon, authenticated using(true);
create policy demo_leer_estados on public.estados_reporte for select to anon, authenticated using(true);
create policy demo_leer_ubicaciones on public.ubicaciones for select to anon, authenticated using(true);
create policy demo_leer_perfiles_sinteticos on public.perfiles for select to anon, authenticated using(true);
create policy demo_crud_reportes on public.reportes for all to anon, authenticated using(true) with check(true);
create policy demo_crud_evidencias on public.evidencias for all to anon, authenticated using(true) with check(true);
create policy demo_leer_historial on public.historial_estados for select to anon, authenticated using(true);
create policy demo_insertar_historial on public.historial_estados for insert to anon, authenticated with check(true);
create policy demo_leer_notificaciones on public.notificaciones for select to anon, authenticated using(true);
create policy demo_insertar_notificaciones on public.notificaciones for insert to anon, authenticated with check(true);
create policy demo_leer_aviso on public.notificaciones for update to anon, authenticated using(true) with check(true);

-- El bucket privado se crea y los archivos se suben desde el Dashboard.
-- Solo lectura de estos archivos de demostración; carga de fotos desde Flutter es fase posterior.
create policy campusfix_leer_evidencias_demo on storage.objects for select to anon, authenticated
using(bucket_id='evidencias');
commit;

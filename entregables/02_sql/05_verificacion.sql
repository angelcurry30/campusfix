-- Prueba real del rol público. Todas las modificaciones se revierten con ROLLBACK.
-- Las secuencias IDENTITY pueden avanzar aunque se reviertan las filas.
begin;
set local role anon;
do $$
declare rid bigint; uid bigint; eventos integer; avisos integer; inicio timestamptz;
begin
  select id into uid from public.ubicaciones where nombre='Edificio A';
  insert into public.reportes(titulo,descripcion,categoria_codigo,prioridad_codigo,ubicacion_id)
  values('PRUEBA TEMPORAL CRUD','Este registro se revierte al terminar.','technology','medium',uid)
  returning id,creado_en into rid,inicio;
  if (select count(*) from public.historial_estados where reporte_id=rid)<>1 then
    raise exception 'Falló historial inicial'; end if;
  update public.reportes set titulo='PRUEBA EDITADA',estado_codigo='review' where id=rid;
  if not exists(select 1 from public.reportes where id=rid and titulo='PRUEBA EDITADA'
    and estado_codigo='review' and creado_en=inicio) then raise exception 'Falló UPDATE'; end if;
  select count(*) into eventos from public.historial_estados where reporte_id=rid;
  select count(*) into avisos from public.notificaciones n join public.historial_estados h
    on h.id=n.historial_id where h.reporte_id=rid;
  if eventos<>2 or avisos<>2 then raise exception 'Fallaron los triggers'; end if;
  update public.notificaciones set leida_en=now()
    where historial_id in(select id from public.historial_estados where reporte_id=rid);
  begin
    insert into public.reportes(titulo,descripcion,categoria_codigo,prioridad_codigo,ubicacion_id)
    values('   ','Descripción','technology','medium',uid);
    raise exception 'Se aceptó título vacío';
  exception when check_violation then null; end;
  begin
    insert into public.reportes(titulo,descripcion,categoria_codigo,prioridad_codigo,ubicacion_id)
    values('FK inválida','Descripción','no_existe','medium',uid);
    raise exception 'Se aceptó FK inválida';
  exception when foreign_key_violation then null; end;
  begin
    insert into public.reportes(titulo,descripcion,categoria_codigo,prioridad_codigo,ubicacion_id)
    select 'Sin detalle','Descripción','technology','medium',id from public.ubicaciones where requiere_detalle;
    raise exception 'Se aceptó otra ubicación sin detalle';
  exception when check_violation then null; end;
  begin
    insert into public.prioridades(codigo,nombre,orden) values('no_permitida','No permitida',99);
    raise exception 'El rol público pudo modificar un catálogo';
  exception when insufficient_privilege then null; end;
  delete from public.reportes where id=rid;
  if exists(select 1 from public.reportes where id=rid)
    or exists(select 1 from public.historial_estados where reporte_id=rid) then
    raise exception 'Falló DELETE o su cascada'; end if;
end $$;
reset role;
rollback;

select 'categorias' as tabla,count(*) as registros from public.categorias
union all select 'prioridades',count(*) from public.prioridades
union all select 'estados_reporte',count(*) from public.estados_reporte
union all select 'ubicaciones',count(*) from public.ubicaciones
union all select 'perfiles',count(*) from public.perfiles
union all select 'reportes',count(*) from public.reportes
union all select 'evidencias',count(*) from public.evidencias
union all select 'historial_estados',count(*) from public.historial_estados
union all select 'notificaciones',count(*) from public.notificaciones order by tabla;

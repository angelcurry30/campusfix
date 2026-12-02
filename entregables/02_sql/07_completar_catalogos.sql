-- Ampliación autorizada: diez registros por catálogo sin cambiar el dominio.
-- No modifica reportes existentes. Las pantallas consumirán estos catálogos.
begin;
insert into public.categorias(codigo,nombre) values
 ('security','Seguridad'),('accessibility','Accesibilidad'),('gardening','Jardinería')
on conflict(codigo) do nothing;

-- Escala de diez niveles de atención, de clasificación pendiente a emergencia.
update public.prioridades set orden=orden+100;
insert into public.prioridades(codigo,nombre,orden) values
 ('unclassified','Sin clasificar',1),('planned','Planificada',2),
 ('preventive','Preventiva',3),('normal','Normal',5),
 ('preferred','Preferente',7),('urgent','Urgente',9),('critical','Crítica',10)
on conflict(codigo) do nothing;
update public.prioridades set orden=case codigo
 when 'low' then 4 when 'medium' then 6 when 'high' then 8
 when 'unclassified' then 1 when 'planned' then 2 when 'preventive' then 3
 when 'normal' then 5 when 'preferred' then 7 when 'urgent' then 9 when 'critical' then 10 end;

insert into public.estados_reporte(codigo,nombre,descripcion,orden) values
 ('scheduled','Programado','La atención tiene una fecha programada.',5),
 ('waiting_materials','En espera de materiales','La atención requiere materiales pendientes.',6),
 ('waiting_information','En espera de información','Se requiere información adicional del reporte.',7),
 ('reopened','Reabierto','La incidencia requiere una nueva intervención.',8),
 ('cancelled','Cancelado','La solicitud fue cancelada.',9),
 ('duplicate','Duplicado','La incidencia ya está registrada en otro reporte.',10)
on conflict(codigo) do nothing;
insert into public.ubicaciones(nombre,requiere_detalle) values
 ('Auditorio',false),('Estacionamiento',false)
on conflict(nombre) do nothing;
commit;

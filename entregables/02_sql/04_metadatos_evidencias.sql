-- Ejecutar tras subir los 12 PNG de archivos-prueba al bucket privado evidencias.
-- No crea referencias a archivos inexistentes: consulta los objetos realmente subidos.
begin;
do $$ begin
  if (select count(*) from storage.objects where bucket_id='evidencias'
      and name ~ '^demo-(0[1-9]|1[0-2])\.png$') <> 12 then
    raise exception 'Faltan archivos: primero subir los doce PNG de demostración.';
  end if;
end $$;
with numerados as (
 select r.id,row_number() over(order by p.correo) as n
 from public.reportes r join public.perfiles p on p.id=r.autor_id
 where p.correo ~ '^prueba(0[1-9]|1[0-2])@example\.test$'
)
insert into public.evidencias(reporte_id,bucket,ruta_objeto,nombre_original,tipo_mime,tamano_bytes)
select r.id,o.bucket_id,o.name,o.name,o.metadata->>'mimetype',(o.metadata->>'size')::bigint
from numerados r join storage.objects o
on o.bucket_id='evidencias' and o.name='demo-'||lpad(r.n::text,2,'0')||'.png'
on conflict(bucket,ruta_objeto) do nothing;
commit;

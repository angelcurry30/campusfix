-- CampusFix: ejecutar UNA VEZ después de docs/fase-1/01_estructura.sql.
-- Datos sintéticos para una base académica nueva. No borra datos existentes.
begin;
do $$ begin
  if exists(select 1 from public.reportes) or exists(select 1 from public.perfiles) then
    raise exception 'La carga requiere reportes y perfiles vacíos; no se duplicarán datos.';
  end if;
end $$;

insert into public.perfiles(nombre,correo)
select 'Estudiante de prueba ' || lpad(n::text,2,'0'),
       'prueba' || lpad(n::text,2,'0') || '@example.test'
from generate_series(1,12) as g(n);

with ejemplos(n,titulo,categoria,prioridad,ubicacion,descripcion) as (values
 (1,'Lámpara fundida en salón B-204','electricity','medium','Edificio B','La lámpara principal no enciende.'),
 (2,'Fuga de agua en lavabo','plumbing','high','Baños','El lavabo del fondo pierde agua.'),
 (3,'Internet sin conexión','technology','high','Laboratorios','Los equipos de la segunda fila no acceden a la red.'),
 (4,'Banca deteriorada','furniture','low','Áreas exteriores','Una tabla del asiento está desprendida.'),
 (5,'Aire acondicionado dañado','infrastructure','medium','Biblioteca','El equipo solo expulsa aire tibio.'),
 (6,'Contenedor de residuos lleno','cleaning','low','Cafetería','El contenedor junto a la salida requiere vaciado.'),
 (7,'Proyector sin señal','technology','medium','Edificio A','El proyector del aula A-103 pierde señal.'),
 (8,'Pestillo flojo en acceso lateral','infrastructure','medium','Laboratorios','El pestillo se mueve al cerrar la puerta.'),
 (9,'Señal de orientación ilegible','other','low','Áreas exteriores','El letrero hacia la biblioteca perdió sus letras.'),
 (10,'Contacto eléctrico suelto','electricity','high','Edificio A','El contacto del salón A-201 está desprendido.'),
 (11,'Silla inestable en sala de lectura','furniture','medium','Biblioteca','La pata izquierda de una silla se mueve.'),
 (12,'Filtración en techo del pasillo','infrastructure','high','Otra ubicación','Se observa humedad después de la lluvia.')
)
insert into public.reportes(titulo,descripcion,categoria_codigo,prioridad_codigo,ubicacion_id,ubicacion_detalle,autor_id)
select e.titulo,e.descripcion,e.categoria,e.prioridad,u.id,
       case when u.requiere_detalle then 'Pasillo entre edificios A y B' end,p.id
from ejemplos e join public.ubicaciones u on u.nombre=e.ubicacion
join public.perfiles p on p.correo='prueba'||lpad(e.n::text,2,'0')||'@example.test'
order by e.n;

-- Transiciones reales persistidas: 12 altas + 9 revisiones + 6 avances + 3 cierres.
update public.reportes set estado_codigo='review'
where autor_id in(select id from public.perfiles where correo between 'prueba01@example.test' and 'prueba09@example.test');
update public.reportes set estado_codigo='progress'
where autor_id in(select id from public.perfiles where correo between 'prueba01@example.test' and 'prueba06@example.test');
update public.reportes set estado_codigo='resolved'
where autor_id in(select id from public.perfiles where correo between 'prueba01@example.test' and 'prueba03@example.test');
update public.notificaciones set leida_en=now() where id % 3 = 0;
commit;

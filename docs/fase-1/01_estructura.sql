-- CampusFix | Unidad 4 | Fase 1
-- Destino: un proyecto NUEVO de Supabase (PostgreSQL).
-- Una sola ejecución, transaccional. No elimina ni reemplaza tablas existentes.
-- Incluye estructura y catálogos funcionales; los datos de prueba son fase 2.
-- RLS queda habilitado SIN políticas: la API no tendrá acceso hasta la fase 2.
begin;

create table public.categorias (
  codigo varchar(30) primary key,
  nombre varchar(60) not null unique,
  constraint categorias_codigo_valido check (codigo ~ '^[a-z][a-z_]*$'),
  constraint categorias_nombre_no_vacio check (length(btrim(nombre)) > 0)
);

create table public.prioridades (
  codigo varchar(20) primary key,
  nombre varchar(30) not null unique,
  orden smallint not null unique check (orden > 0),
  constraint prioridades_codigo_valido check (codigo ~ '^[a-z][a-z_]*$'),
  constraint prioridades_nombre_no_vacio check (length(btrim(nombre)) > 0)
);

create table public.estados_reporte (
  codigo varchar(20) primary key,
  nombre varchar(40) not null unique,
  descripcion varchar(200) not null check (length(btrim(descripcion)) > 0),
  orden smallint not null unique check (orden > 0),
  constraint estados_codigo_valido check (codigo ~ '^[a-z][a-z_]*$'),
  constraint estados_nombre_no_vacio check (length(btrim(nombre)) > 0)
);

create table public.ubicaciones (
  id bigint generated always as identity primary key,
  nombre varchar(100) not null unique check (length(btrim(nombre)) > 0),
  requiere_detalle boolean not null default false
);

create table public.perfiles (
  id uuid primary key default gen_random_uuid(),
  nombre varchar(100) not null check (length(btrim(nombre)) > 0),
  correo varchar(254),
  creado_en timestamptz not null default now(),
  constraint perfiles_correo_formato check (
    correo is null or correo ~ '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$'
  )
);
create unique index perfiles_correo_unico on public.perfiles (lower(correo))
  where correo is not null;

create table public.reportes (
  id bigint generated always as identity primary key,
  titulo varchar(100) not null check (length(btrim(titulo)) > 0),
  descripcion varchar(600) not null check (length(btrim(descripcion)) > 0),
  categoria_codigo varchar(30) not null references public.categorias(codigo) on delete restrict,
  prioridad_codigo varchar(20) not null references public.prioridades(codigo) on delete restrict,
  estado_codigo varchar(20) not null default 'received' references public.estados_reporte(codigo) on delete restrict,
  ubicacion_id bigint not null references public.ubicaciones(id) on delete restrict,
  ubicacion_detalle varchar(100),
  autor_id uuid references public.perfiles(id) on delete set null,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint reportes_detalle_no_vacio check (
    ubicacion_detalle is null or length(btrim(ubicacion_detalle)) > 0
  ),
  constraint reportes_fechas_coherentes check (actualizado_en >= creado_en)
);

create table public.evidencias (
  id uuid primary key default gen_random_uuid(),
  reporte_id bigint not null references public.reportes(id) on delete cascade,
  bucket varchar(63) not null default 'evidencias',
  ruta_objeto text not null check (length(btrim(ruta_objeto)) > 0),
  nombre_original varchar(255) not null check (length(btrim(nombre_original)) > 0),
  tipo_mime varchar(50) not null check (tipo_mime in ('image/jpeg', 'image/png', 'image/webp')),
  tamano_bytes bigint not null check (tamano_bytes > 0 and tamano_bytes <= 10485760),
  creado_en timestamptz not null default now(),
  constraint evidencias_bucket_no_vacio check (length(btrim(bucket)) > 0),
  constraint evidencias_objeto_unico unique (bucket, ruta_objeto)
);

create table public.historial_estados (
  id bigint generated always as identity primary key,
  reporte_id bigint not null references public.reportes(id) on delete cascade,
  estado_codigo varchar(20) not null references public.estados_reporte(codigo) on delete restrict,
  registrado_en timestamptz not null default now()
);

create table public.notificaciones (
  id bigint generated always as identity primary key,
  historial_id bigint not null unique references public.historial_estados(id) on delete cascade,
  leida_en timestamptz,
  creado_en timestamptz not null default now(),
  constraint notificaciones_lectura_coherente check (leida_en is null or leida_en >= creado_en)
);

-- Índices para filtros, orden y relaciones del proyecto.
create index reportes_categoria_idx on public.reportes(categoria_codigo);
create index reportes_prioridad_idx on public.reportes(prioridad_codigo);
create index reportes_estado_fecha_idx on public.reportes(estado_codigo, creado_en desc);
create index reportes_ubicacion_idx on public.reportes(ubicacion_id);
create index reportes_autor_idx on public.reportes(autor_id);
create index reportes_fecha_idx on public.reportes(creado_en desc, id desc);
create index evidencias_reporte_idx on public.evidencias(reporte_id);
create index historial_reporte_fecha_idx on public.historial_estados(reporte_id, registrado_en, id);
create index historial_estado_idx on public.historial_estados(estado_codigo);
create index notificaciones_fecha_idx on public.notificaciones(creado_en desc, id desc);

insert into public.categorias (codigo, nombre) values
  ('electricity', 'Electricidad'), ('plumbing', 'Plomería'),
  ('infrastructure', 'Infraestructura'), ('cleaning', 'Limpieza'),
  ('technology', 'Tecnología'), ('furniture', 'Mobiliario'), ('other', 'Otros');
insert into public.prioridades (codigo, nombre, orden) values
  ('low', 'Baja', 1), ('medium', 'Media', 2), ('high', 'Alta', 3);
insert into public.estados_reporte (codigo, nombre, descripcion, orden) values
  ('received', 'Recibido', 'El reporte se registró correctamente.', 1),
  ('review', 'En revisión', 'El equipo evalúa la incidencia.', 2),
  ('progress', 'En proceso', 'Mantenimiento trabaja en la solución.', 3),
  ('resolved', 'Resuelto', 'La atención de la incidencia terminó.', 4);
insert into public.ubicaciones (nombre, requiere_detalle) values
  ('Edificio A', false), ('Edificio B', false), ('Biblioteca', false),
  ('Laboratorios', false), ('Cafetería', false), ('Baños', false),
  ('Áreas exteriores', false), ('Otra ubicación', true);

-- La regla depende de otra tabla: se verifica con trigger, no con CHECK.
create function public.validar_reporte() returns trigger
language plpgsql security invoker set search_path = '' as $$
declare necesita_detalle boolean;
begin
  select requiere_detalle into necesita_detalle
    from public.ubicaciones where id = new.ubicacion_id;
  if necesita_detalle and nullif(btrim(new.ubicacion_detalle), '') is null then
    raise exception 'Especifica la ubicación del reporte.' using errcode = '23514';
  end if;
  if tg_op = 'UPDATE' then
    new.creado_en := old.creado_en;
    new.actualizado_en := now();
  else
    new.creado_en := now();
    new.actualizado_en := new.creado_en;
  end if;
  return new;
end;
$$;
create trigger reportes_validar before insert or update on public.reportes
for each row execute function public.validar_reporte();

-- El reporte y sus eventos se guardan en la misma transacción.
-- SECURITY INVOKER: en fase 2 las políticas deberán permitir estos INSERT.
create function public.registrar_evento_reporte() returns trigger
language plpgsql security invoker set search_path = '' as $$
declare evento_id bigint;
begin
  if tg_op = 'UPDATE' then
    if new.estado_codigo is not distinct from old.estado_codigo then return new; end if;
  end if;
  insert into public.historial_estados (reporte_id, estado_codigo)
    values (new.id, new.estado_codigo) returning id into evento_id;
  insert into public.notificaciones (historial_id) values (evento_id);
  return new;
end;
$$;
create trigger reportes_evento after insert or update of estado_codigo on public.reportes
for each row execute function public.registrar_evento_reporte();

-- La fase 1 no habilita acceso público ni configura Supabase Storage.
alter table public.categorias enable row level security;
alter table public.prioridades enable row level security;
alter table public.estados_reporte enable row level security;
alter table public.ubicaciones enable row level security;
alter table public.perfiles enable row level security;
alter table public.reportes enable row level security;
alter table public.evidencias enable row level security;
alter table public.historial_estados enable row level security;
alter table public.notificaciones enable row level security;

comment on table public.perfiles is 'Perfil del dominio; no autentica ni almacena contraseñas. Autor opcional para conservar invitado.';
comment on table public.reportes is 'Entidad principal del CRUD. Folio visible CF- + id con mínimo 3 dígitos, calculado en Flutter.';
comment on table public.evidencias is 'Metadatos; archivo binario en Storage. Borrar esta fila no elimina el objeto remoto.';
comment on table public.historial_estados is 'Instantánea del estado al crear o cambiar un reporte. Se genera por trigger.';
comment on table public.notificaciones is 'Un aviso por evento. Lectura compartida en el modo académico sin autenticación.';

commit;

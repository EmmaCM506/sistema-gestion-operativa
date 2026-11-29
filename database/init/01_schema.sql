-- ============================================================================
-- Esquema inicial: Sistema de Gestión Operativa y Mantenimiento (PostgreSQL)
-- ============================================================================

-- 1. USUARIOS
CREATE TABLE IF NOT EXISTS usuarios (
    id              SERIAL PRIMARY KEY,
    nombre          VARCHAR(150) NOT NULL,
    correo          VARCHAR(180) NOT NULL UNIQUE,
    password_hash   TEXT NOT NULL,
    rol             VARCHAR(30) NOT NULL
                    CHECK (rol IN ('colaborador', 'encargado', 'tecnico', 'admin')),
    activo          BOOLEAN NOT NULL DEFAULT TRUE,
    creado_en       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. UBICACIONES
CREATE TABLE IF NOT EXISTS ubicaciones (
    id              SERIAL PRIMARY KEY,
    codigo          VARCHAR(50) NOT NULL UNIQUE,
    nombre          VARCHAR(150) NOT NULL,
    descripcion     TEXT
);

-- 3. EQUIPOS
CREATE TABLE IF NOT EXISTS equipos (
    id                  SERIAL PRIMARY KEY,
    codigo_serie        VARCHAR(100) NOT NULL UNIQUE,
    nombre              VARCHAR(150) NOT NULL,
    categoria           VARCHAR(100) NOT NULL,
    estado_operativo    VARCHAR(50) NOT NULL DEFAULT 'operativo',
    ubicacion_id        INT NOT NULL REFERENCES ubicaciones(id) ON DELETE RESTRICT,
    creado_en           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. SOLICITUDES
CREATE TABLE IF NOT EXISTS solicitudes (
    id              SERIAL PRIMARY KEY,
    titulo          VARCHAR(200) NOT NULL,
    descripcion     TEXT NOT NULL,
    categoria       VARCHAR(100) NOT NULL,
    urgencia        VARCHAR(20) NOT NULL
                    CHECK (urgencia IN ('baja', 'media', 'alta', 'critica')),
    prioridad       VARCHAR(20) NOT NULL DEFAULT 'media'
                    CHECK (prioridad IN ('baja', 'media', 'alta', 'urgente')),
    estado          VARCHAR(20) NOT NULL DEFAULT 'abierta'
                    CHECK (estado IN ('abierta', 'en_proceso', 'resuelta', 'cerrada')),
    ubicacion_id    INT NOT NULL REFERENCES ubicaciones(id) ON DELETE RESTRICT,
    equipo_id       INT REFERENCES equipos(id) ON DELETE SET NULL,
    creado_por_id   INT NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    asignado_a_id   INT REFERENCES usuarios(id) ON DELETE SET NULL,
    creado_en       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    asignado_en     TIMESTAMPTZ,
    cerrado_en      TIMESTAMPTZ
);

-- 5. HISTORIAL_SOLICITUDES (bitácora de auditoría)
CREATE TABLE IF NOT EXISTS historial_solicitudes (
    id              SERIAL PRIMARY KEY,
    solicitud_id    INT NOT NULL REFERENCES solicitudes(id) ON DELETE CASCADE,
    actor_id        INT NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    tipo_evento     VARCHAR(40) NOT NULL
                    CHECK (tipo_evento IN (
                        'creacion',
                        'asignacion',
                        'cambio_prioridad',
                        'cambio_estado',
                        'atencion'
                    )),
    detalle         TEXT NOT NULL,
    fecha_evento    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. ATENCIONES_TRABAJO
CREATE TABLE IF NOT EXISTS atenciones_trabajo (
    id                  SERIAL PRIMARY KEY,
    solicitud_id        INT NOT NULL REFERENCES solicitudes(id) ON DELETE CASCADE,
    tecnico_id          INT NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    diagnostico         TEXT NOT NULL,
    trabajo_realizado   TEXT NOT NULL,
    materiales          TEXT,
    observaciones       TEXT,
    tiempo_minutos      INT NOT NULL CHECK (tiempo_minutos >= 0),
    fecha_registro      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. ADJUNTOS
CREATE TABLE IF NOT EXISTS adjuntos (
    id              SERIAL PRIMARY KEY,
    solicitud_id    INT NOT NULL REFERENCES solicitudes(id) ON DELETE CASCADE,
    atencion_id     INT REFERENCES atenciones_trabajo(id) ON DELETE SET NULL,
    subido_por_id   INT NOT NULL REFERENCES usuarios(id) ON DELETE RESTRICT,
    nombre_archivo  VARCHAR(255) NOT NULL,
    ruta_storage    TEXT NOT NULL,
    fecha_subida    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- ÍNDICES RECOMENDADOS PARA FILTROS, BÚSQUEDAS Y TRAZABILIDAD
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_equipos_ubicacion ON equipos(ubicacion_id);

CREATE INDEX IF NOT EXISTS idx_solicitudes_estado ON solicitudes(estado);
CREATE INDEX IF NOT EXISTS idx_solicitudes_prioridad ON solicitudes(prioridad);
CREATE INDEX IF NOT EXISTS idx_solicitudes_urgencia ON solicitudes(urgencia);
CREATE INDEX IF NOT EXISTS idx_solicitudes_ubicacion ON solicitudes(ubicacion_id);
CREATE INDEX IF NOT EXISTS idx_solicitudes_equipo ON solicitudes(equipo_id);
CREATE INDEX IF NOT EXISTS idx_solicitudes_creado_por ON solicitudes(creado_por_id);
CREATE INDEX IF NOT EXISTS idx_solicitudes_asignado_a ON solicitudes(asignado_a_id);
CREATE INDEX IF NOT EXISTS idx_solicitudes_creado_en ON solicitudes(creado_en);

CREATE INDEX IF NOT EXISTS idx_historial_solicitud ON historial_solicitudes(solicitud_id);
CREATE INDEX IF NOT EXISTS idx_historial_fecha ON historial_solicitudes(fecha_evento);

CREATE INDEX IF NOT EXISTS idx_atenciones_solicitud ON atenciones_trabajo(solicitud_id);
CREATE INDEX IF NOT EXISTS idx_atenciones_tecnico ON atenciones_trabajo(tecnico_id);

CREATE INDEX IF NOT EXISTS idx_adjuntos_solicitud ON adjuntos(solicitud_id);
CREATE INDEX IF NOT EXISTS idx_adjuntos_atencion ON adjuntos(atencion_id);
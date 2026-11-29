


Distribución del proyecto

sistema-gestion-operativa/
├── .github/
│   └── workflows/          # (Opcional después) CI: build de API y frontend
├── docs/
│   ├── arquitectura.md     # Decisiones técnicas, roles, estados y flujos
│   ├── base-datos.md       # Notas del modelo ER y reglas de historial
│   └── figma/              # Enlaces a Figma, capturas de referencia y notas de UI
├── database/
│   ├── init/
│   │   ├── 01_schema.sql   # Tablas, llaves, CHECKs e índices
│   │   └── 02_seed.sql     # Datos de prueba (roles, ubicaciones, equipos base)
│   └── migrations/         # Cambios incrementales de esquema conforme crezca
├── backend/                # API REST en C# (.NET Web API)
│   ├── src/
│   │   ├── Api/            # Controllers/endpoints, middlewares, auth, config
│   │   ├── Application/    # Casos de uso, DTOs, validaciones, reglas de negocio
│   │   ├── Domain/         # Entidades, enums (estados, roles, urgencia), interfaces
│   │   └── Infrastructure/ # Acceso a PostgreSQL, repositorios, registro de historial
│   └── tests/              # Pruebas unitarias / integración cuando avances
├── frontend/               # Interfaz en React (estructura escalable por rol/módulo)
│   └── src/
│       ├── api/            # Cliente HTTP y llamadas a endpoints
│       ├── auth/           # Sesión, token/usuario y guardas por rol
│       ├── components/     # Componentes reutilizables (botones, badges, tablas, inputs)
│       ├── features/
│       │   ├── solicitudes/
│       │   ├── equipos/
│       │   ├── ubicaciones/
│       │   └── usuarios/
│       ├── pages/
│       │   ├── colaborador/
│       │   ├── encargado/
│       │   ├── tecnico/
│       │   └── admin/
│       └── routes/         # Rutas y vistas según perfil/permisos
├── docker-compose.yml      # Para levantar PostgreSQL (y más adelante API/front) fácil
├── .env.example            # Plantilla de variables de entorno (sin secretos reales)
├── .gitignore
└── README.md


Estructura de la base de datos:
erDiagram
    USUARIOS {
        int id PK
        string nombre
        string correo UK
        string password_hash
        string rol "colaborador | encargado | tecnico | admin"
        boolean activo
        timestamptz creado_en
    }

    UBICACIONES {
        int id PK
        string codigo UK
        string nombre
        string descripcion
    }

    EQUIPOS {
        int id PK
        string codigo_serie UK
        string nombre
        string categoria
        string estado_operativo
        int ubicacion_id FK
        timestamptz creado_en
    }

    SOLICITUDES {
        int id PK
        string titulo
        text descripcion
        string categoria
        string urgencia "baja | media | alta | critica"
        string prioridad "baja | media | alta | urgente"
        string estado "abierta | en_proceso | resuelta | cerrada"
        int ubicacion_id FK
        int equipo_id FK "nullable"
        int creado_por_id FK
        int asignado_a_id FK "nullable"
        timestamptz creado_en
        timestamptz asignado_en "nullable"
        timestamptz cerrado_en "nullable"
    }

    HISTORIAL_SOLICITUDES {
        int id PK
        int solicitud_id FK
        int actor_id FK
        string tipo_evento "creacion | asignacion | cambio_prioridad | cambio_estado | atencion"
        text detalle
        timestamptz fecha_evento
    }

    ATENCIONES_TRABAJO {
        int id PK
        int solicitud_id FK
        int tecnico_id FK
        text diagnostico
        text trabajo_realizado
        text materiales
        text observaciones
        int tiempo_minutos
        timestamptz fecha_registro
    }

    ADJUNTOS {
        int id PK
        int solicitud_id FK
        int atencion_id FK "nullable"
        int subido_por_id FK
        string nombre_archivo
        string ruta_storage
        timestamptz fecha_subida
    }

    UBICACIONES ||--o{ EQUIPOS : "aloja"
    UBICACIONES ||--o{ SOLICITUDES : "ocurre en"
    EQUIPOS ||--o{ SOLICITUDES : "asociado a"

    USUARIOS ||--o{ SOLICITUDES : "crea (creado_por_id)"
    USUARIOS ||--o{ SOLICITUDES : "atiende (asignado_a_id)"
    USUARIOS ||--o{ HISTORIAL_SOLICITUDES : "registra evento"
    USUARIOS ||--o{ ATENCIONES_TRABAJO : "ejecuta"
    USUARIOS ||--o{ ADJUNTOS : "sube"

    SOLICITUDES ||--o{ HISTORIAL_SOLICITUDES : "tiene bitacora"
    SOLICITUDES ||--o{ ATENCIONES_TRABAJO : "documenta"
    SOLICITUDES ||--o{ ADJUNTOS : "contiene"
    ATENCIONES_TRABAJO ||--o{ ADJUNTOS : "respalda"
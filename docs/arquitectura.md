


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
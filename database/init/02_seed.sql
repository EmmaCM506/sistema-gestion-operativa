-- ============================================================================
-- Datos semilla (seed) de prueba: Sistema de Gestión Operativa y Mantenimiento
-- ============================================================================

BEGIN;

-- 1. USUARIOS (admin, encargados, tecnicos, colaboradores)
INSERT INTO usuarios (nombre, correo, password_hash, rol, activo, creado_en)
VALUES
    ('Elena Morales',    'admin@empresa.local',       'HASH_PRUEBA_ADMIN_01',   'admin',       TRUE,  NOW() - INTERVAL '45 days'),
    ('Carlos Rojas',     'encargado1@empresa.local',  'HASH_PRUEBA_ENC_01',     'encargado',   TRUE,  NOW() - INTERVAL '40 days'),
    ('Valeria Chaves',   'encargado2@empresa.local',  'HASH_PRUEBA_ENC_02',     'encargado',   TRUE,  NOW() - INTERVAL '35 days'),
    ('Diego Segura',     'tec.electrico@empresa.local','HASH_PRUEBA_TEC_01',    'tecnico',     TRUE,  NOW() - INTERVAL '38 days'),
    ('Sofía Vindas',     'tec.clima@empresa.local',   'HASH_PRUEBA_TEC_02',     'tecnico',     TRUE,  NOW() - INTERVAL '32 days'),
    ('Andrés Solano',    'tec.mecanico@empresa.local','HASH_PRUEBA_TEC_03',     'tecnico',     TRUE,  NOW() - INTERVAL '30 days'),
    ('Lucía Jiménez',    'colab1@empresa.local',      'HASH_PRUEBA_COL_01',     'colaborador', TRUE,  NOW() - INTERVAL '28 days'),
    ('Mateo Herrera',    'colab2@empresa.local',      'HASH_PRUEBA_COL_02',     'colaborador', TRUE,  NOW() - INTERVAL '25 days'),
    ('Paula Araya',      'colab3@empresa.local',      'HASH_PRUEBA_COL_03',     'colaborador', TRUE,  NOW() - INTERVAL '20 days'),
    ('Javier Monge',     'inactivo@empresa.local',    'HASH_PRUEBA_INACT_01',   'colaborador', FALSE, NOW() - INTERVAL '50 days')
ON CONFLICT (correo) DO NOTHING;

-- 2. UBICACIONES
INSERT INTO ubicaciones (codigo, nombre, descripcion)
VALUES
    ('EDIF-A-P1', 'Edificio A - Planta Baja',       'Recepción, oficinas administrativas y sala de reuniones principal'),
    ('EDIF-A-P2', 'Edificio A - Segundo Piso',      'Área de ingeniería, soporte técnico y archivo'),
    ('BOD-NORTE', 'Bodega Norte',                   'Almacenamiento de insumos, estanterías y zona de carga'),
    ('PLANTA-01', 'Planta de Producción - Línea 1', 'Área operativa de ensamblaje y control de calidad'),
    ('CUARTO-MEC','Cuarto de Máquinas y Tableros',  'Tableros eléctricos principales, compresores y respaldo')
ON CONFLICT (codigo) DO NOTHING;

-- 3. EQUIPOS
INSERT INTO equipos (codigo_serie, nombre, categoria, estado_operativo, ubicacion_id, creado_en)
VALUES
    ('SER-HVAC-101', 'Unidad Aire Acondicionado Central #1', 'Climatización',   'operativo',     (SELECT id FROM ubicaciones WHERE codigo = 'EDIF-A-P2'), NOW() - INTERVAL '30 days'),
    ('SER-HVAC-102', 'Mini Split Sala Reuniones',            'Climatización',   'en_revision',   (SELECT id FROM ubicaciones WHERE codigo = 'EDIF-A-P1'), NOW() - INTERVAL '28 days'),
    ('SER-ELEC-201', 'Tablero de Distribución Principal',     'Eléctrico',       'operativo',     (SELECT id FROM ubicaciones WHERE codigo = 'CUARTO-MEC'),NOW() - INTERVAL '29 days'),
    ('SER-COMP-301', 'Compresor de Aire Industrial A',      'Neumática/Mec.',  'operativo',     (SELECT id FROM ubicaciones WHERE codigo = 'PLANTA-01'), NOW() - INTERVAL '27 days'),
    ('SER-MONT-401', 'Montacargas Eléctrico #2',            'Logística',       'fuera_servicio',(SELECT id FROM ubicaciones WHERE codigo = 'BOD-NORTE'), NOW() - INTERVAL '26 days'),
    ('SER-BOM-501',  'Bomba Hidroneumática de Presión',     'Hidráulica',      'operativo',     (SELECT id FROM ubicaciones WHERE codigo = 'CUARTO-MEC'),NOW() - INTERVAL '25 days')
ON CONFLICT (codigo_serie) DO NOTHING;

-- 4. SOLICITUDES (cubriendo distintos estados, urgencias, prioridades y casos con/sin equipo)
INSERT INTO solicitudes (
    titulo,
    descripcion,
    categoria,
    urgencia,
    prioridad,
    estado,
    ubicacion_id,
    equipo_id,
    creado_por_id,
    asignado_a_id,
    creado_en,
    asignado_en,
    cerrado_en
)
VALUES
    (
        'Fuga de agua en unidad de aire acondicionado',
        'Se detectó goteo constante desde el evaporador sobre el área de trabajo del segundo piso.',
        'Climatización',
        'alta',
        'alta',
        'en_proceso',
        (SELECT id FROM ubicaciones WHERE codigo = 'EDIF-A-P2'),
        (SELECT id FROM equipos WHERE codigo_serie = 'SER-HVAC-101'),
        (SELECT id FROM usuarios WHERE correo = 'colab1@empresa.local'),
        (SELECT id FROM usuarios WHERE correo = 'tec.clima@empresa.local'),
        NOW() - INTERVAL '3 days',
        NOW() - INTERVAL '2 days 20 hours',
        NULL
    ),
    (
        'Montacargas no enciende al iniciar turno',
        'Al girar la llave el panel parpadea y no habilita tracción; se requiere revisión urgente en bodega.',
        'Logística / Mecánica',
        'critica',
        'urgente',
        'en_proceso',
        (SELECT id FROM ubicaciones WHERE codigo = 'BOD-NORTE'),
        (SELECT id FROM equipos WHERE codigo_serie = 'SER-MONT-401'),
        (SELECT id FROM usuarios WHERE correo = 'colab2@empresa.local'),
        (SELECT id FROM usuarios WHERE correo = 'tec.mecanico@empresa.local'),
        NOW() - INTERVAL '18 hours',
        NOW() - INTERVAL '16 hours',
        NULL
    ),
    (
        'Luminarias parpadeantes en pasillo de recepción',
        'Dos lámparas LED del pasillo principal parpadean intermitentemente durante la tarde.',
        'Iluminación / Eléctrico',
        'media',
        'media',
        'abierta',
        (SELECT id FROM ubicaciones WHERE codigo = 'EDIF-A-P1'),
        NULL,
        (SELECT id FROM usuarios WHERE correo = 'colab3@empresa.local'),
        NULL,
        NOW() - INTERVAL '8 hours',
        NULL,
        NULL
    ),
    (
        'Ruido anormal en compresor de línea 1',
        'Se escucha vibración metálica al arrancar el compresor; no ha detenido la línea pero conviene revisar.',
        'Neumática / Mecánica',
        'alta',
        'alta',
        'resuelta',
        (SELECT id FROM ubicaciones WHERE codigo = 'PLANTA-01'),
        (SELECT id FROM equipos WHERE codigo_serie = 'SER-COMP-301'),
        (SELECT id FROM usuarios WHERE correo = 'colab2@empresa.local'),
        (SELECT id FROM usuarios WHERE correo = 'tec.mecanico@empresa.local'),
        NOW() - INTERVAL '6 days',
        NOW() - INTERVAL '5 days 18 hours',
        NOW() - INTERVAL '4 days'
    ),
    (
        'Revisión de breaker secundario en cuarto de máquinas',
        'El disyuntor secundario disparó una vez tras pico de carga; se solicitó inspección preventiva.',
        'Eléctrico',
        'media',
        'alta',
        'cerrada',
        (SELECT id FROM ubicaciones WHERE codigo = 'CUARTO-MEC'),
        (SELECT id FROM equipos WHERE codigo_serie = 'SER-ELEC-201'),
        (SELECT id FROM usuarios WHERE correo = 'colab1@empresa.local'),
        (SELECT id FROM usuarios WHERE correo = 'tec.electrico@empresa.local'),
        NOW() - INTERVAL '10 days',
        NOW() - INTERVAL '9 days 22 hours',
        NOW() - INTERVAL '8 days 12 hours'
    ),
    (
        'Mini split no enfría en sala de reuniones',
        'El equipo enciende pero el aire sale a temperatura ambiente pese a estar configurado a 20 °C.',
        'Climatización',
        'baja',
        'baja',
        'abierta',
        (SELECT id FROM ubicaciones WHERE codigo = 'EDIF-A-P1'),
        (SELECT id FROM equipos WHERE codigo_serie = 'SER-HVAC-102'),
        (SELECT id FROM usuarios WHERE correo = 'colab3@empresa.local'),
        NULL,
        NOW() - INTERVAL '2 days',
        NULL,
        NULL
    );

-- 5. HISTORIAL_SOLICITUDES (trazabilidad de creación, asignación, cambios y atención)
INSERT INTO historial_solicitudes (solicitud_id, actor_id, tipo_evento, detalle, fecha_evento)
VALUES
    -- Solicitud 1 (aire piso 2)
    (1, (SELECT id FROM usuarios WHERE correo = 'colab1@empresa.local'),    'creacion',        'Solicitud registrada por colaborador con urgencia alta.', NOW() - INTERVAL '3 days'),
    (1, (SELECT id FROM usuarios WHERE correo = 'encargado1@empresa.local'),'asignacion',      'Asignada a Sofía Vindas (tec.clima).',                    NOW() - INTERVAL '2 days 20 hours'),
    (1, (SELECT id FROM usuarios WHERE correo = 'tec.clima@empresa.local'), 'cambio_estado',   'Estado actualizado de abierta a en_proceso.',             NOW() - INTERVAL '2 days 15 hours'),

    -- Solicitud 2 (montacargas)
    (2, (SELECT id FROM usuarios WHERE correo = 'colab2@empresa.local'),    'creacion',        'Solicitud registrada por colaborador con urgencia crítica.', NOW() - INTERVAL '18 hours'),
    (2, (SELECT id FROM usuarios WHERE correo = 'encargado1@empresa.local'),'cambio_prioridad','Prioridad ajustada a urgente.',                           NOW() - INTERVAL '16 hours 10 minutes'),
    (2, (SELECT id FROM usuarios WHERE correo = 'encargado1@empresa.local'),'asignacion',      'Asignada a Andrés Solano (tec.mecanico).',                NOW() - INTERVAL '16 hours'),
    (2, (SELECT id FROM usuarios WHERE correo = 'tec.mecanico@empresa.local'),'cambio_estado', 'Estado actualizado de abierta a en_proceso.',             NOW() - INTERVAL '15 hours 30 minutes'),

    -- Solicitud 3 (luminarias)
    (3, (SELECT id FROM usuarios WHERE correo = 'colab3@empresa.local'),    'creacion',        'Solicitud registrada sin equipo asociado (infraestructura).', NOW() - INTERVAL '8 hours'),

    -- Solicitud 4 (compresor)
    (4, (SELECT id FROM usuarios WHERE correo = 'colab2@empresa.local'),    'creacion',        'Solicitud registrada sobre compresor de línea 1.',        NOW() - INTERVAL '6 days'),
    (4, (SELECT id FROM usuarios WHERE correo = 'encargado2@empresa.local'),'asignacion',      'Asignada a Andrés Solano (tec.mecanico).',                NOW() - INTERVAL '5 days 18 hours'),
    (4, (SELECT id FROM usuarios WHERE correo = 'tec.mecanico@empresa.local'),'atencion',      'Se ajustó anclaje y alineación de polea; prueba estable.',NOW() - INTERVAL '4 days 1 hour'),
    (4, (SELECT id FROM usuarios WHERE correo = 'tec.mecanico@empresa.local'),'cambio_estado', 'Estado actualizado a resuelta.',                          NOW() - INTERVAL '4 days'),

    -- Solicitud 5 (breaker)
    (5, (SELECT id FROM usuarios WHERE correo = 'colab1@empresa.local'),    'creacion',        'Solicitud registrada en cuarto de máquinas.',             NOW() - INTERVAL '10 days'),
    (5, (SELECT id FROM usuarios WHERE correo = 'encargado1@empresa.local'),'asignacion',      'Asignada a Diego Segura (tec.electrico).',                NOW() - INTERVAL '9 days 22 hours'),
    (5, (SELECT id FROM usuarios WHERE correo = 'tec.electrico@empresa.local'),'atencion',     'Medición de carga y reapriete de bornes completada.',     NOW() - INTERVAL '8 days 14 hours'),
    (5, (SELECT id FROM usuarios WHERE correo = 'encargado1@empresa.local'),'cambio_estado', 'Estado actualizado a cerrada tras verificación.',         NOW() - INTERVAL '8 days 12 hours'),

    -- Solicitud 6 (mini split)
    (6, (SELECT id FROM usuarios WHERE correo = 'colab3@empresa.local'),    'creacion',        'Solicitud registrada por colaborador en sala de reuniones.',NOW() - INTERVAL '2 days');

-- 6. ATENCIONES_TRABAJO
INSERT INTO atenciones_trabajo (
    solicitud_id,
    tecnico_id,
    diagnostico,
    trabajo_realizado,
    materiales,
    observaciones,
    tiempo_minutos,
    fecha_registro
)
VALUES
    (
        1,
        (SELECT id FROM usuarios WHERE correo = 'tec.clima@empresa.local'),
        'Bandeja de condensados parcialmente obstruida por acumulación de residuos.',
        'Limpieza manual de bandeja y prueba inicial de drenaje; pendiente verificar continuidad por 24 h.',
        'Desinfectante neutro, bridas plásticas',
        'Se recomienda limpieza preventiva trimestral del drenaje.',
        55,
        NOW() - INTERVAL '2 days 14 hours'
    ),
    (
        4,
        (SELECT id FROM usuarios WHERE correo = 'tec.mecanico@empresa.local'),
        'Tornillería de base floja y leve desalineación en transmisión.',
        'Reapriete con torquímetro, alineación de banda y prueba de operación continua por 45 minutos.',
        'Arandelas de presión, grasa multipropósito',
        'Nivel de vibración dentro de parámetros normales.',
        90,
        NOW() - INTERVAL '4 days 1 hour'
    ),
    (
        5,
        (SELECT id FROM usuarios WHERE correo = 'tec.electrico@empresa.local'),
        'Falso contacto leve por dilatación térmica en bornera secundaria.',
        'Desenergización segura, limpieza de contactos, reapriete de terminales y prueba bajo carga.',
        'Limpiador dieléctrico, cinchos térmicos',
        'Sin calentamiento anómalo tras 30 minutos de carga.',
        75,
        NOW() - INTERVAL '8 days 14 hours'
    );

-- 7. ADJUNTOS (evidencias de ejemplo)
INSERT INTO adjuntos (
    solicitud_id,
    atencion_id,
    subido_por_id,
    nombre_archivo,
    ruta_storage,
    fecha_subida
)
VALUES
    (
        1,
        NULL,
        (SELECT id FROM usuarios WHERE correo = 'colab1@empresa.local'),
        'goteo_aire_piso2.jpg',
        'uploads/solicitudes/1/goteo_aire_piso2.jpg',
        NOW() - INTERVAL '3 days'
    ),
    (
        1,
        1,
        (SELECT id FROM usuarios WHERE correo = 'tec.clima@empresa.local'),
        'bandeja_limpia_evidencia.jpg',
        'uploads/atenciones/1/bandeja_limpia_evidencia.jpg',
        NOW() - INTERVAL '2 days 14 hours'
    ),
    (
        2,
        NULL,
        (SELECT id FROM usuarios WHERE correo = 'colab2@empresa.local'),
        'panel_montacargas_error.jpg',
        'uploads/solicitudes/2/panel_montacargas_error.jpg',
        NOW() - INTERVAL '18 hours'
    ),
    (
        4,
        2,
        (SELECT id FROM usuarios WHERE correo = 'tec.mecanico@empresa.local'),
        'reporte_alineacion_compresor.pdf',
        'uploads/atenciones/2/reporte_alineacion_compresor.pdf',
        NOW() - INTERVAL '4 days 1 hour'
    );

COMMIT;
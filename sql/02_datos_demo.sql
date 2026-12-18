USE soporte_demo_portfolio;
SET time_zone = '+00:00';
START TRANSACTION;
INSERT INTO clientes (id,nombre,email) VALUES
 (1,'Lucía Torres','lucia@example.invalid'), (2,'Marcos Ruiz','marcos@example.invalid'),
 (3,'Ana Martín','ana@example.invalid'), (4,'Diego Santos','diego@example.invalid'),
 (5,'Elena Vega','elena@example.invalid'), (6,'Pablo León','pablo@example.invalid');
INSERT INTO agentes (id,nombre,email) VALUES
 (1,'Agente de ejemplo A','agente-a@example.invalid'),(2,'Agente de ejemplo B','agente-b@example.invalid');
INSERT INTO categorias (id,nombre) VALUES
 (1,'Cuenta y acceso'),(2,'Conectividad'),(3,'Software'),(4,'Información'),(5,'Facturación');

INSERT INTO incidencias
 (id,asunto,descripcion,cliente_id,categoria_id,agente_id,prioridad,estado,creada_en,actualizada_en,resuelta_en) VALUES
 (1,'No puedo acceder a mi cuenta','El enlace de recuperación no llega.',1,1,NULL,'alta','abierta','2026-12-18 08:00:00','2026-12-18 08:00:00',NULL),
 (2,'La conexión se interrumpe','La wifi se corta durante una videollamada.',2,2,1,'alta','en_curso','2026-12-17 08:00:00','2026-12-17 09:00:00',NULL),
 (3,'Descargar una factura','Solicita orientación para descargar su factura.',3,5,1,'media','abierta','2026-12-16 08:00:00','2026-12-16 08:00:00',NULL),
 (4,'La aplicación no se abre','Aparece un mensaje de error al iniciar.',4,3,2,'media','en_curso','2026-12-15 10:00:00','2026-12-16 10:00:00',NULL),
 (5,'Horario de asistencia','Consulta por el horario de soporte.',5,4,1,'baja','resuelta','2026-12-10 09:00:00','2026-12-11 09:00:00','2026-12-11 09:00:00'),
 (6,'Actualizar datos del perfil','Solicita localizar el apartado de datos.',6,1,2,'baja','resuelta','2026-12-12 09:00:00','2026-12-12 12:00:00','2026-12-12 12:00:00'),
 (7,'Otro problema de acceso','Se muestra un mensaje de cuenta bloqueada.',1,1,NULL,'alta','abierta','2026-12-18 09:00:00','2026-12-18 09:00:00',NULL),
 (8,'Correo de confirmación pendiente','No recibe la confirmación de una solicitud.',3,4,1,'media','en_curso','2026-12-17 11:00:00','2026-12-17 12:00:00',NULL),
 (9,'Información sobre canales de contacto','Consulta sobre los canales disponibles.',5,4,NULL,'baja','abierta','2026-12-14 10:00:00','2026-12-14 10:00:00',NULL),
 (10,'Error tras una actualización','Se revisa el aviso publicado por el fabricante.',4,3,2,'alta','resuelta','2026-12-13 08:00:00','2026-12-13 10:00:00','2026-12-13 10:00:00'),
 (11,'Consulta sobre red doméstica','Recogida de información sobre el router.',2,2,2,'baja','en_curso','2026-12-18 09:00:00','2026-12-18 10:00:00',NULL),
 (12,'Copia de recibo','Solicita localizar un recibo anterior.',6,5,NULL,'media','abierta','2026-12-18 10:00:00','2026-12-18 10:00:00',NULL);

INSERT INTO historial (incidencia_id,agente_id,tipo,detalle,creada_en)
 SELECT id,NULL,'creacion','Consulta registrada',creada_en FROM incidencias;
INSERT INTO historial (incidencia_id,agente_id,tipo,detalle,creada_en)
 SELECT id,agente_id,'cambio_estado',CONCAT('abierta -> ',estado),actualizada_en
 FROM incidencias WHERE estado <> 'abierta';
INSERT INTO historial (incidencia_id,agente_id,tipo,detalle,creada_en) VALUES
 (2,1,'nota','Pendiente de confirmar si otros dispositivos tienen conexión.','2026-12-17 09:00:00'),
 (4,2,'nota','Recogida la versión y el mensaje de error.','2026-12-16 10:00:00');
COMMIT;

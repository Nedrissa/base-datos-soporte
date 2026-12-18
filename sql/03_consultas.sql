USE soporte_demo_portfolio;
SET time_zone = '+00:00';
-- Fecha fija para que los resultados de la demo sean reproducibles.
SET @fecha_corte = '2026-12-18 12:00:00';

-- 1. Bandeja de consultas pendientes, con cliente y agente (si lo hay).
SELECT i.id,i.asunto,c.nombre AS cliente,cat.nombre AS categoria,
 i.prioridad,i.estado,COALESCE(a.nombre,'Sin asignar') AS agente
FROM incidencias i JOIN clientes c ON c.id=i.cliente_id
JOIN categorias cat ON cat.id=i.categoria_id LEFT JOIN agentes a ON a.id=i.agente_id
WHERE i.estado<>'resuelta'
ORDER BY CASE i.prioridad WHEN 'alta' THEN 0 WHEN 'media' THEN 1 ELSE 2 END,i.creada_en;

-- 2. Distribución por estado: 5 abiertas, 4 en curso y 3 resueltas.
SELECT estado,COUNT(*) AS total FROM incidencias GROUP BY estado ORDER BY estado;

-- 3. Prioridad alta pendiente de asignación: incidencias 1 y 7.
SELECT id,asunto,creada_en FROM incidencias
WHERE estado<>'resuelta' AND prioridad='alta' AND agente_id IS NULL ORDER BY creada_en;

-- 4. Pendientes sin actualización desde hace al menos 48 h: 3, 4 y 9.
SELECT id,asunto,TIMESTAMPDIFF(HOUR,actualizada_en,@fecha_corte) AS horas_sin_actualizar
FROM incidencias WHERE estado<>'resuelta' AND actualizada_en<=DATE_SUB(@fecha_corte,INTERVAL 48 HOUR)
ORDER BY actualizada_en;

-- 5. Tiempo medio de resolución en minutos: 580. No se presenta como SLA.
SELECT ROUND(AVG(TIMESTAMPDIFF(MINUTE,creada_en,resuelta_en)),1) AS media_minutos_resolucion
FROM incidencias WHERE estado='resuelta';

-- 6. Carga en curso por agente, también si algún agente no tiene casos.
SELECT a.id,a.nombre,COUNT(i.id) AS consultas_en_curso FROM agentes a
LEFT JOIN incidencias i ON i.agente_id=a.id AND i.estado='en_curso'
GROUP BY a.id,a.nombre ORDER BY consultas_en_curso DESC,a.id;

-- 7. Volumen por categoría, incluyendo las categorías sin incidencias.
SELECT cat.nombre,COUNT(i.id) AS total FROM categorias cat
LEFT JOIN incidencias i ON i.categoria_id=cat.id GROUP BY cat.id,cat.nombre ORDER BY total DESC,cat.nombre;

-- 8. Historial de una consulta. Orden secundario por ID para fechas coincidentes.
SET @incidencia_id = 2;
SELECT h.tipo,h.detalle,h.creada_en,COALESCE(a.nombre,'Registro inicial') AS autor
FROM historial h LEFT JOIN agentes a ON a.id=h.agente_id
WHERE h.incidencia_id=@incidencia_id ORDER BY h.creada_en,h.id;

-- 9. Personas con más de una consulta.
SELECT c.nombre,COUNT(i.id) AS consultas FROM clientes c JOIN incidencias i ON i.cliente_id=c.id
GROUP BY c.id,c.nombre HAVING COUNT(i.id)>1 ORDER BY consultas DESC,c.nombre;

-- 10. Indicadores en una sola fila: total 12, pendientes 9, altas pendientes 3.
SELECT COUNT(*) AS total,SUM(estado<>'resuelta') AS pendientes,
 SUM(prioridad='alta' AND estado<>'resuelta') AS altas_pendientes FROM incidencias;

-- 11. Distribución diaria de altas.
SELECT DATE(creada_en) AS dia,COUNT(*) AS consultas FROM incidencias GROUP BY DATE(creada_en) ORDER BY dia;

-- 12. Integridad referencial: no debe devolver ninguna fila.
SELECT i.id FROM incidencias i LEFT JOIN clientes c ON c.id=i.cliente_id WHERE c.id IS NULL;

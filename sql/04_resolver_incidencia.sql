USE soporte_demo_portfolio;
SET time_zone = '+00:00';
-- Ejemplo acotado: resolver la incidencia 2 y registrar el cambio de forma atómica.
-- Ejecutarlo por segunda vez no añade otro cierre al historial.
SET @incidencia_id = 2;
SET @agente_id = 1;
SET @estado_anterior = NULL;
START TRANSACTION;
SELECT estado INTO @estado_anterior FROM incidencias WHERE id=@incidencia_id FOR UPDATE;
SET @momento = UTC_TIMESTAMP();
UPDATE incidencias SET estado='resuelta',resuelta_en=@momento,actualizada_en=@momento
WHERE id=@incidencia_id AND estado<>'resuelta';
INSERT INTO historial (incidencia_id,agente_id,tipo,detalle,creada_en)
SELECT @incidencia_id,@agente_id,'cambio_estado',CONCAT(@estado_anterior,' -> resuelta'),@momento
WHERE @estado_anterior IS NOT NULL AND @estado_anterior<>'resuelta';
COMMIT;

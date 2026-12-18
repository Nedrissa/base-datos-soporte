USE soporte_demo_portfolio;
DELIMITER //
CREATE PROCEDURE verificar_cierre()
BEGIN
  IF (SELECT estado FROM incidencias WHERE id=2)<>'resuelta'
    OR (SELECT resuelta_en FROM incidencias WHERE id=2) IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La incidencia no se ha resuelto';
  END IF;
  IF (SELECT COUNT(*) FROM historial WHERE incidencia_id=2 AND detalle='en_curso -> resuelta')<>1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cierre ausente o duplicado en historial';
  END IF;
  IF (SELECT COUNT(*) FROM incidencias WHERE estado='resuelta')<>4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Se ha modificado una incidencia inesperada';
  END IF;
END//
DELIMITER ;
CALL verificar_cierre();
DROP PROCEDURE verificar_cierre;
SELECT 'OK: cierre registrado una sola vez' AS resultado;

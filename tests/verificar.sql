USE soporte_demo_portfolio;
DELIMITER //
CREATE PROCEDURE verificar_demo()
BEGIN
  DECLARE rechazado BOOLEAN DEFAULT FALSE;
  IF (SELECT COUNT(*) FROM clientes) <> 6 OR (SELECT COUNT(*) FROM agentes) <> 2
    OR (SELECT COUNT(*) FROM categorias) <> 5 OR (SELECT COUNT(*) FROM incidencias) <> 12
    OR (SELECT COUNT(*) FROM historial) <> 21 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El conjunto de datos no coincide con la demo';
  END IF;
  IF (SELECT COUNT(*) FROM incidencias WHERE estado='abierta')<>5
    OR (SELECT COUNT(*) FROM incidencias WHERE estado='en_curso')<>4
    OR (SELECT COUNT(*) FROM incidencias WHERE estado='resuelta')<>3 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Recuento de estados incorrecto';
  END IF;
  IF (SELECT AVG(TIMESTAMPDIFF(MINUTE,creada_en,resuelta_en)) FROM incidencias WHERE estado='resuelta')<>580 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Media de resolucion incorrecta';
  END IF;
  -- Un cliente inexistente debe activar la clave foránea. Rollback preserva la demo.
  START TRANSACTION;
  SET rechazado=FALSE;
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rechazado=TRUE;
    INSERT INTO incidencias (asunto,descripcion,cliente_id,categoria_id) VALUES ('Prueba FK','Prueba',99999,1);
  END;
  ROLLBACK;
  IF rechazado=FALSE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se aplica la clave foranea'; END IF;
  -- Un estado fuera del catálogo debe rechazarse.
  START TRANSACTION;
  SET rechazado=FALSE;
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rechazado=TRUE;
    UPDATE incidencias SET estado='inventado' WHERE id=1;
  END;
  ROLLBACK;
  IF rechazado=FALSE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se valida el estado'; END IF;
  -- No se puede resolver sin fecha de resolución.
  START TRANSACTION;
  SET rechazado=FALSE;
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rechazado=TRUE;
    UPDATE incidencias SET estado='resuelta',resuelta_en=NULL WHERE id=1;
  END;
  ROLLBACK;
  IF rechazado=FALSE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se valida la fecha de resolucion'; END IF;
  -- Tampoco se puede borrar un cliente que tenga consultas.
  START TRANSACTION;
  SET rechazado=FALSE;
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET rechazado=TRUE;
    DELETE FROM clientes WHERE id=1;
  END;
  ROLLBACK;
  IF rechazado=FALSE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se protege al cliente referenciado'; END IF;
END//
DELIMITER ;
CALL verificar_demo();
DROP PROCEDURE verificar_demo;
SELECT 'OK: datos, agregaciones, claves foraneas y restricciones' AS resultado;

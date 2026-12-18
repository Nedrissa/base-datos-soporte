# Base de datos de soporte · MySQL

Proyecto de portfolio de **Libia María López Ballesta**, estudiante de DAW. Modela un servicio de atención con clientes, agentes, categorías, incidencias e historial.

[Gestor web de consultas](https://github.com/Nedrissa/mini-helpdesk) · [Guías de soporte](https://github.com/Nedrissa/guias-soporte)

## Qué incluye

- Cinco tablas relacionadas con claves foráneas e índices.
- Estados y prioridades validados con restricciones `CHECK`.
- Seis clientes, dos agentes y doce incidencias ficticias, con historial.
- Doce consultas de seguimiento: pendientes, carga por agente, categorías y tiempo medio de resolución.
- Una transacción de cierre con bloqueo de fila y registro del cambio.
- Pruebas que verifican datos, integridad referencial y que un cierre repetido no duplica el historial.

## Modelo

```mermaid
erDiagram
  clientes ||--o{ incidencias : solicita
  agentes o|--o{ incidencias : atiende
  categorias ||--o{ incidencias : clasifica
  incidencias ||--|{ historial : registra
  agentes o|--o{ historial : escribe
  clientes {
    int id PK
    string nombre
    string email UK
  }
  agentes {
    int id PK
    string nombre
    string email UK
  }
  categorias {
    int id PK
    string nombre UK
  }
  incidencias {
    int id PK
    int cliente_id FK
    int categoria_id FK
    int agente_id FK
    string estado
    string prioridad
    datetime creada_en
    datetime actualizada_en
    datetime resuelta_en
  }
  historial {
    int id PK
    int incidencia_id FK
    int agente_id FK
    string tipo
    string detalle
    datetime creada_en
  }
```

La relación con el historial representa la regla del caso de uso: cada alta se acompaña de una entrada de creación. Las claves foráneas garantizan que un evento apunta a una incidencia existente; la aplicación o las transacciones deben registrar los eventos. No hay un trigger que cree automáticamente el historial al insertar una incidencia.

## Requisitos

MySQL **8.0.16 o superior** o MariaDB **10.6 o superior**, con InnoDB. El flujo de CI está configurado para MySQL 8.4 y MariaDB 10.11. Los motores antiguos pueden ignorar restricciones `CHECK`; no se consideran compatibles.

## Importar con phpMyAdmin / XAMPP

1. Inicia el servidor de base de datos de tu instalación local.
2. Abre phpMyAdmin y confirma que puedes crear una base de datos de demostración.
3. Importa **`sql/01_esquema.sql`**. Crea `soporte_demo_portfolio`.
4. Importa **`sql/02_datos_demo.sql`** una sola vez.
5. Ejecuta las consultas de **`sql/03_consultas.sql`** en el apartado SQL.
6. Cuando hayas revisado los resultados iniciales, prueba **`sql/04_resolver_incidencia.sql`**.

Utiliza una instalación local y una base nueva para este ejercicio. Los archivos no eliminan ni sustituyen tablas existentes: si ya importaste el esquema o los datos, volver a importarlos producirá errores de objetos o claves duplicadas. No deben importarse en una base con datos de trabajo.

Si tu cuenta no permite `CREATE DATABASE`, pide que se cree una base de pruebas con ese nombre. No cambies los scripts para apuntar a una base de producción.

## Ejecutar desde terminal

```bash
mysql -u root -p --default-character-set=utf8mb4 < sql/01_esquema.sql
mysql -u root -p --default-character-set=utf8mb4 < sql/02_datos_demo.sql
mysql -u root -p --default-character-set=utf8mb4 < sql/03_consultas.sql
mysql -u root -p --default-character-set=utf8mb4 < tests/verificar.sql
```

En MariaDB el ejecutable puede llamarse `mariadb`. Usa tu usuario local si no es `root`; `-p` solicita la contraseña sin escribirla en el comando.

Para probar la operación de cierre y su repetición:

```bash
mysql -u root -p < sql/04_resolver_incidencia.sql
mysql -u root -p < sql/04_resolver_incidencia.sql
mysql -u root -p < tests/verificar_resolucion.sql
```

Las pruebas usan procedimientos temporales y requieren permiso para crear rutinas en esta base de pruebas. Si phpMyAdmin no admite el delimitador del cliente, utiliza la terminal o revisa los resultados de GitHub Actions.

## Resultados de referencia

Antes de ejecutar el cierre:

| Indicador | Resultado |
| --- | ---: |
| Clientes | 6 |
| Agentes | 2 |
| Categorías | 5 |
| Incidencias | 12 |
| Eventos de historial | 21 |
| Abiertas | 5 |
| En curso | 4 |
| Resueltas | 3 |
| Prioridad alta pendiente | 3 |
| Prioridad alta sin asignar | 2 |
| Media de resolución, minutos | 580 |

La fecha de corte del análisis es **18 de diciembre de 2026 a las 12:00 UTC**, para que las consultas temporales sean reproducibles. Tras cerrar la incidencia 2 habrá cuatro incidencias resueltas y una entrada adicional de historial, aunque repitas el script de cierre.

## Decisiones que puedes explicar

- `agente_id` es opcional: una consulta puede estar sin asignar.
- `ON DELETE RESTRICT` protege registros referenciados; la demo no implementa borrado de clientes ni de incidencias.
- No puede existir una incidencia resuelta sin fecha de resolución, ni una abierta con fecha de resolución.
- `FOR UPDATE` serializa el cierre del mismo registro. La transacción actualiza el estado y añade el evento juntos.
- El cliente que ejecute una transacción debe **hacer rollback ante cualquier error**. En una aplicación real se necesita control de errores y transacciones desde la API; el SQL de ejemplo se ejecuta en una base de pruebas con datos conocidos.
- Se usan UTC, `utf8mb4` y una colación disponible en ambos motores.

## Alcance y aprendizaje

Este proyecto no está conectado al gestor web: es un ejercicio SQL independiente con conceptos compartidos. No es un sistema de producción, no tiene permisos de aplicación ni un motor de SLA. Todas las personas y direcciones de ejemplo son ficticias.

La primera versión se ha preparado con asistencia de IA para definir el esquema, las consultas, pruebas y documentación. Para ampliarla: practicar una consulta nueva, añadir su resultado esperado y explicar el índice que podría ayudar.

Referencias: [tablas y restricciones de MySQL](https://dev.mysql.com/doc/refman/8.4/en/create-table.html), [restricciones CHECK](https://dev.mysql.com/doc/refman/8.4/en/create-table-check-constraints.html).

Licencia MIT.

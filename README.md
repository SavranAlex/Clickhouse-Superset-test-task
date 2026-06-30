# Создание дашборда в Apache Superset с использованием Clickhouse 

В репозитроии находятся необходимые файлы для тестового задания на позицию Data Engineer.
В кофигурацию входят кластер Clickhouse (3 ноды), Apache Superset с бд Postgres под
метаданные. Включены DML, DDL скрипты для создания витрины с генерацией данных.

## Как воспроизвести

make start_all - поднимает все контейнеры и выполняет необходимые последвательности команд

Сервисы доступны по адресам:

* **ClickHouse HTTP** – `http://localhost:8123`
* **ClickHouse native** – `localhost:9000` (другие ноды: 9001/9002)
* **Superset UI** – `http://localhost:8088` (логин/пасс: admin/admin)

## Как остановить
make down - останавливает все конейнеры с удалением созданных volume

## Как были выбраны ключи сортировки, партиционирования, индексы, engine
* Выбор ключа сортировки был основан на низкой кардинальности данных полей (sender, country),
  далее для эффективной выборки данных добавлены поля send_date (с округлением до начала дня) и
  customer_id.
* Созданы skipping indexes. Добавлены не в ключ сортировки, чтобы не раздувать его, а отдельно 
  чтобы добавить эффективности для часто фильтруемых полей (reciever_operator, delivery_status)
* Партиции созданы по месяцам - toYYYYMM(sent_date), чтобы избежать избыточности
* Движок ReplicatedMergeTree синхронизирует данные между репликами, Distributed маршрутизирует

## Скрины дашбордов и чартов
  ### SMS operations
  <img src="screenshots/SMS operations dashboard.png" alt="Main Dashboard" width="500">

  ### Delivery rate
  <img src="screenshots/delivery rate.png" alt="Main Dashboard" width="500">

  ### Выручка
  <img src="screenshots/Выручка.png" alt="Main Dashboard" width="500">

  ### СМС по дням
  <img src="screenshots/СМС по дням.png" alt="Main Dashboard" width="500">

  ### Топ 10 стран
  <img src="screenshots/Топ 10 стран.png" alt="Main Dashboard" width="500">

  ### Топ операторов
  <img src="screenshots/Топ операторов.png" alt="Main Dashboard" width="500">

  ### FARR waste (коэффициент упущенной выгоды из-за повторных попыток)
  <img src="screenshots/FARR waste.png" alt="Main Dashboard" width="500">

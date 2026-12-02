-- ============================================================
-- CAMPUS CAFETERIA PREORDER & PICKUP
-- ADVANCED DATABASE SYSTEMS - DBMS SHOWCASE
-- PostgreSQL Database Read-Only Inspection Script
-- ============================================================
--
-- PURPOSE:
--   Demonstrate the actual PostgreSQL database against major
--   Advanced Database Systems syllabus requirements.
--
--   UNIT 1 : DBMS, relations, attributes, ER-to-relational mapping
--   UNIT 2 : keys, functional-dependency evidence, normalization
--   UNIT 3 : SQL, joins, subqueries, aggregation and views
--   UNIT 4 : constraints, indexes, triggers and database programming
--   UNIT 5 : transactions, locking, concurrency and recovery metadata.
--
-- SAFE:
--   This script is READ-ONLY.
--   It does not INSERT, UPDATE, DELETE, DROP, ALTER or
--   CREATE anything.
--
-- RUN:
--   psql -U cafeteria -d cafeteria
--
--   Then:
--   \i /path/to/DBMS_SHOWCASE.sql
--
-- ============================================================


\echo ''
\echo '============================================================'
\echo ' CAMPUS CAFETERIA - ADVANCED DATABASE SYSTEMS SHOWCASE'
\echo '============================================================'
\echo ''


-- ============================================================
-- UNIT 1 - DATABASE SYSTEMS / RELATIONAL MODEL / ER MAPPING
--
-- 1. DATABASE INFORMATION
-- ============================================================

\echo '------------------------------------------------------------'
\echo '1. DATABASE INFORMATION'
\echo '------------------------------------------------------------'

SELECT
    current_database() AS database_name,
    current_user AS connected_user,
    session_user AS session_user,
    current_schema() AS current_schema,
    version() AS postgresql_version;


-- ============================================================
-- 2. DATABASE SIZE
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '2. DATABASE SIZE'
\echo '------------------------------------------------------------'

SELECT
    current_database() AS database_name,
    pg_size_pretty(
        pg_database_size(current_database())
    ) AS database_size;


-- ============================================================
-- 3. SCHEMAS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '3. SCHEMAS'
\echo '------------------------------------------------------------'

SELECT
    schema_name
FROM information_schema.schemata
WHERE schema_name NOT IN (
    'pg_catalog',
    'information_schema'
)
ORDER BY schema_name;


-- ============================================================
-- 4. TABLE LIST
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '4. TABLES'
\echo '------------------------------------------------------------'

SELECT
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- ============================================================
-- 5. TABLE ROW COUNTS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '5. TABLE ROW COUNTS'
\echo '------------------------------------------------------------'

SELECT
    table_name,
    (
        xpath(
            '/row/c/text()',
            query_to_xml(
                format(
                    'SELECT count(*) AS c FROM %I.%I',
                    table_schema,
                    table_name
                ),
                true,
                false,
                ''
            )
        )
    )[1]::text::bigint AS row_count
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- ============================================================
-- 6. TABLE COLUMNS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '6. TABLE STRUCTURE / COLUMNS'
\echo '------------------------------------------------------------'

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    character_maximum_length,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY
    table_name,
    ordinal_position;


-- ============================================================
-- UNIT 2 - KEYS / NORMALIZATION / FUNCTIONAL DEPENDENCIES
--
-- 7. PRIMARY KEYS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '7. PRIMARY KEYS'
\echo '------------------------------------------------------------'

SELECT
    tc.table_name,
    tc.constraint_name,
    kcu.column_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
WHERE tc.table_schema = 'public'
  AND tc.constraint_type = 'PRIMARY KEY'
ORDER BY
    tc.table_name,
    kcu.ordinal_position;


-- ============================================================
-- 8. FOREIGN KEYS / RELATIONSHIPS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '8. FOREIGN KEYS / TABLE RELATIONSHIPS'
\echo '------------------------------------------------------------'

SELECT
    tc.table_name AS child_table,
    kcu.column_name AS child_column,
    ccu.table_name AS parent_table,
    ccu.column_name AS parent_column,
    tc.constraint_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage ccu
    ON ccu.constraint_name = tc.constraint_name
   AND ccu.table_schema = tc.table_schema
WHERE tc.table_schema = 'public'
  AND tc.constraint_type = 'FOREIGN KEY'
ORDER BY
    tc.table_name,
    kcu.column_name;


-- ============================================================
-- 9. UNIQUE / CHECK CONSTRAINTS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '9. UNIQUE / CHECK CONSTRAINTS'
\echo '------------------------------------------------------------'

SELECT
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type
FROM information_schema.table_constraints tc
WHERE tc.table_schema = 'public'
  AND tc.constraint_type IN (
      'UNIQUE',
      'CHECK'
  )
ORDER BY
    tc.table_name,
    tc.constraint_type,
    tc.constraint_name;


-- ============================================================
-- 9A. NORMALIZATION / FUNCTIONAL-DEPENDENCY EVIDENCE
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '9A. NORMALIZATION / FUNCTIONAL-DEPENDENCY EVIDENCE'
\echo '------------------------------------------------------------'

SELECT
    'orders -> order_lines' AS decomposition,
    'Order header separated from repeating order-item groups' AS reason
UNION ALL
SELECT
    'menu_items -> ingredients -> item_ingredients',
    'Many-to-many relationship represented by a junction relation'
UNION ALL
SELECT
    'orders -> order_status_history',
    'Current state separated from historical state transitions'
UNION ALL
SELECT
    'roles -> users',
    'Role attributes separated from user records';

\echo ''
\echo 'FUNCTIONAL-DEPENDENCY-ORIENTED EXAMPLES'

SELECT
    'menu_item_id -> item_name, price, is_available' AS dependency_example,
    'menu_items' AS relation
UNION ALL
SELECT
    'user_id -> role_id, full_name, email, is_active, created_at',
    'users'
UNION ALL
SELECT
    'order_id -> user_id, pickup_window_id, order_status, total_amount, ordered_at',
    'orders';


-- ============================================================
-- 10. INDEXES
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '10. INDEXES'
\echo '------------------------------------------------------------'

SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY
    tablename,
    indexname;


-- ============================================================
-- 11. ROLES
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '11. ROLES'
\echo '------------------------------------------------------------'

SELECT *
FROM roles
ORDER BY role_id;


-- ============================================================
-- 12. USERS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '12. USERS'
\echo '------------------------------------------------------------'

SELECT
    user_id,
    role_id,
    full_name,
    email,
    is_active,
    created_at
FROM users
ORDER BY user_id;


-- ============================================================
-- 13. MENU DATES
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '13. MENU DATES'
\echo '------------------------------------------------------------'

SELECT *
FROM menu_dates
ORDER BY menu_date;


-- ============================================================
-- 14. MENU ITEMS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '14. MENU ITEMS'
\echo '------------------------------------------------------------'

SELECT *
FROM menu_items
ORDER BY menu_item_id;


-- ============================================================
-- 15. INGREDIENTS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '15. INGREDIENTS'
\echo '------------------------------------------------------------'

SELECT *
FROM ingredients
ORDER BY ingredient_id;


-- ============================================================
-- 16. ITEM / INGREDIENT RELATIONSHIPS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '16. ITEM - INGREDIENT RELATIONSHIPS'
\echo '------------------------------------------------------------'

SELECT *
FROM item_ingredients
ORDER BY menu_item_id, ingredient_id;


-- ============================================================
-- 17. STOCK
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '17. STOCK'
\echo '------------------------------------------------------------'

SELECT *
FROM stock
ORDER BY stock_id;


-- ============================================================
-- 18. PICKUP WINDOWS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '18. PICKUP WINDOWS'
\echo '------------------------------------------------------------'

SELECT *
FROM pickup_windows
ORDER BY pickup_window_id;


-- ============================================================
-- 19. ORDERS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '19. ORDERS'
\echo '------------------------------------------------------------'

SELECT *
FROM orders
ORDER BY order_id;


-- ============================================================
-- 20. ORDER LINES
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '20. ORDER LINES'
\echo '------------------------------------------------------------'

SELECT *
FROM order_lines
ORDER BY order_id, order_line_id;


-- ============================================================
-- 21. ORDER STATUS HISTORY
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '21. ORDER STATUS HISTORY'
\echo '------------------------------------------------------------'

SELECT *
FROM order_status_history
ORDER BY status_history_id;


-- ============================================================
-- UNIT 4 - CONSTRAINTS / INDEXES / TRIGGERS / DATABASE PROGRAMMING
--
-- 22. STORED FUNCTIONS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '22. STORED FUNCTIONS'
\echo '------------------------------------------------------------'

SELECT
    n.nspname AS schema_name,
    p.proname AS function_name,
    pg_get_function_identity_arguments(p.oid)
        AS arguments,
    pg_get_function_result(p.oid)
        AS return_type,
    l.lanname AS language
FROM pg_proc p
JOIN pg_namespace n
    ON n.oid = p.pronamespace
JOIN pg_language l
    ON l.oid = p.prolang
WHERE n.nspname = 'public'
ORDER BY p.proname;


-- ============================================================
-- 23. FUNCTION DEFINITIONS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '23. FUNCTION DEFINITIONS'
\echo '------------------------------------------------------------'

SELECT
    n.nspname AS schema_name,
    p.proname AS function_name,
    pg_get_function_identity_arguments(p.oid)
        AS arguments,
    pg_get_functiondef(p.oid)
        AS definition
FROM pg_proc p
JOIN pg_namespace n
    ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
ORDER BY p.proname;


-- ============================================================
-- 24. TRIGGERS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '24. TRIGGERS'
\echo '------------------------------------------------------------'

SELECT
    event_object_table AS table_name,
    trigger_name,
    event_manipulation,
    action_timing,
    action_statement
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY
    event_object_table,
    trigger_name;


-- ============================================================
-- 25. TRIGGER DEFINITIONS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '25. TRIGGER DEFINITIONS'
\echo '------------------------------------------------------------'

SELECT
    n.nspname AS schema_name,
    c.relname AS table_name,
    t.tgname AS trigger_name,
    pg_get_triggerdef(t.oid) AS trigger_definition
FROM pg_trigger t
JOIN pg_class c
    ON c.oid = t.tgrelid
JOIN pg_namespace n
    ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND NOT t.tgisinternal
ORDER BY
    c.relname,
    t.tgname;


-- ============================================================
-- 26. VIEWS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '26. VIEWS'
\echo '------------------------------------------------------------'

SELECT
    table_schema,
    table_name
FROM information_schema.views
WHERE table_schema = 'public'
ORDER BY table_name;


-- ============================================================
-- 27. VIEW DEFINITIONS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '27. VIEW DEFINITIONS'
\echo '------------------------------------------------------------'

SELECT
    schemaname,
    viewname,
    definition
FROM pg_views
WHERE schemaname = 'public'
ORDER BY viewname;


-- ============================================================
-- UNIT 3 - SQL / JOINS / SUBQUERIES / AGGREGATION
--
-- 28. ORDER SUMMARY
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '28. ORDER SUMMARY'
\echo '------------------------------------------------------------'

SELECT
    order_status,
    COUNT(*) AS order_count,
    COALESCE(
        SUM(total_amount),
        0
    ) AS total_amount
FROM orders
GROUP BY order_status
ORDER BY order_status;


-- ============================================================
-- 29. ORDER STATUS HISTORY SUMMARY
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '29. STATUS HISTORY SUMMARY'
\echo '------------------------------------------------------------'

SELECT
    new_status,
    COUNT(*) AS transition_count
FROM order_status_history
GROUP BY new_status
ORDER BY new_status;


-- ============================================================
-- 30. MENU / STOCK SUMMARY
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '30. MENU AND STOCK SUMMARY'
\echo '------------------------------------------------------------'

SELECT
    mi.menu_item_id,
    mi.item_name,
    mi.price,
    mi.is_available,
    COALESCE(s.available_qty, 0) AS available_stock
FROM menu_items mi
LEFT JOIN stock s
    ON s.menu_item_id = mi.menu_item_id
ORDER BY mi.menu_item_id;


-- ============================================================
-- 31. PICKUP WINDOW CAPACITY
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '31. PICKUP WINDOW CAPACITY'
\echo '------------------------------------------------------------'

SELECT
    pickup_window_id,
    menu_date_id,
    start_time,
    end_time,
    capacity,
    reserved_count,
    capacity - reserved_count AS remaining_capacity
FROM pickup_windows
ORDER BY pickup_window_id;


-- ============================================================
-- 32. ORDER DETAILS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '32. ORDER DETAILS'
\echo '------------------------------------------------------------'

SELECT
    o.order_id,
    u.full_name,
    u.email,
    o.pickup_code,
    o.order_status,
    o.total_amount,
    o.ordered_at,
    pw.start_time,
    pw.end_time
FROM orders o
JOIN users u
    ON u.user_id = o.user_id
JOIN pickup_windows pw
    ON pw.pickup_window_id = o.pickup_window_id
ORDER BY o.order_id;


-- ============================================================
-- 33. ORDER LINE DETAILS
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '33. ORDER LINE DETAILS'
\echo '------------------------------------------------------------'

SELECT
    o.order_id,
    u.full_name,
    mi.item_name,
    ol.quantity,
    ol.unit_price,
    ol.quantity * ol.unit_price AS line_total
FROM order_lines ol
JOIN orders o
    ON o.order_id = ol.order_id
JOIN users u
    ON u.user_id = o.user_id
JOIN menu_items mi
    ON mi.menu_item_id = ol.menu_item_id
ORDER BY
    o.order_id,
    ol.order_line_id;


-- ============================================================
-- 34. ACTIVE PICKUP QUEUE
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '34. ACTIVE PICKUP QUEUE'
\echo '------------------------------------------------------------'

SELECT
    o.order_id,
    u.full_name,
    o.pickup_code,
    o.order_status,
    o.total_amount,
    o.ordered_at,
    pw.start_time,
    pw.end_time
FROM orders o
JOIN users u
    ON u.user_id = o.user_id
JOIN pickup_windows pw
    ON pw.pickup_window_id = o.pickup_window_id
WHERE o.order_status IN (
    'PLACED',
    'PREPARING',
    'READY'
)
ORDER BY
    o.ordered_at;


-- ============================================================
-- UNIT 5 - TRANSACTIONS / CONCURRENCY / LOCKING / RECOVERY
-- ============================================================

\echo ''
\echo '============================================================'
\echo 'UNIT 5 - TRANSACTIONS / CONCURRENCY / LOCKING / RECOVERY'
\echo '============================================================'

\echo ''
\echo '5.1 TRANSACTION ISOLATION LEVEL'
SHOW transaction_isolation;

\echo ''
\echo '5.2 TRANSACTION + ROW-LEVEL LOCK DEMONSTRATION'

BEGIN;

SELECT
    pickup_window_id,
    window_date,
    start_time,
    end_time,
    capacity,
    reserved_count
FROM pickup_windows
ORDER BY pickup_window_id
LIMIT 1
FOR UPDATE;

ROLLBACK;

\echo ''
\echo '5.3 RECOVERY / DATABASE STATE'

SELECT
    pg_is_in_recovery() AS is_in_recovery,
    pg_postmaster_start_time() AS server_start_time,
    pg_size_pretty(pg_database_size(current_database())) AS database_size;

\echo ''
\echo '5.4 DURABILITY / RECOVERY CONFIGURATION'

SELECT
    name,
    setting,
    unit,
    short_desc
FROM pg_settings
WHERE name IN ('fsync', 'full_page_writes', 'synchronous_commit', 'wal_level')
ORDER BY name;

\echo ''
\echo '5.5 QUERY EXECUTION PLAN'

EXPLAIN
SELECT
    order_id,
    order_status,
    total_amount
FROM orders
WHERE order_status = 'PLACED';


-- ============================================================
-- 35. DATABASE OBJECT SUMMARY
-- ============================================================

\echo ''
\echo '------------------------------------------------------------'
\echo '35. DATABASE OBJECT SUMMARY'
\echo '------------------------------------------------------------'

SELECT
    'Tables' AS object_type,
    COUNT(*) AS object_count
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'

UNION ALL

SELECT
    'Views',
    COUNT(*)
FROM information_schema.views
WHERE table_schema = 'public'

UNION ALL

SELECT
    'Functions',
    COUNT(*)
FROM pg_proc p
JOIN pg_namespace n
    ON n.oid = p.pronamespace
WHERE n.nspname = 'public'

UNION ALL

SELECT
    'Indexes',
    COUNT(*)
FROM pg_indexes
WHERE schemaname = 'public'

UNION ALL

SELECT
    'Triggers',
    COUNT(*)
FROM information_schema.triggers
WHERE trigger_schema = 'public'

ORDER BY object_type;


-- ============================================================
-- SYLLABUS COVERAGE SUMMARY
-- ============================================================

\echo ''
\echo '============================================================'
\echo 'SYLLABUS COVERAGE SUMMARY'
\echo '============================================================'

SELECT 'Unit 1' AS unit, 'Relations, attributes, table structure, primary/foreign keys and ER-to-relational mapping' AS demonstrated
UNION ALL
SELECT 'Unit 2', 'Keys, unique/check constraints, composite-key evidence, normalization and functional-dependency examples'
UNION ALL
SELECT 'Unit 3', 'SELECT, JOIN, LEFT JOIN, GROUP BY, aggregates, subqueries, order/menu reports and actual database views'
UNION ALL
SELECT 'Unit 4', 'Constraints, indexes, triggers, trigger definitions and stored functions/procedural database programming'
UNION ALL
SELECT 'Unit 5', 'Transaction isolation, BEGIN/ROLLBACK, row-level locking with FOR UPDATE, recovery state, WAL/durability settings and EXPLAIN';


-- ============================================================
-- END
-- ============================================================

\echo ''
\echo '============================================================'
\echo ' DATABASE INSPECTION COMPLETE'
\echo '============================================================'
\echo ''
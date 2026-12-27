SELECT
    table_schema,
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema IN ('zippto_raw', 'zippto_clean')
ORDER BY table_schema, table_name, ordinal_position;


SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'zippto_raw'
  AND table_name IN (
      'cost_rider',
      'stores'
  )
ORDER BY table_name, ordinal_position;
{% macro incremental_filter() %}

where record_inserted_at > ( select max(record_inserted_at) from {{ this }} )

{% endmacro %}
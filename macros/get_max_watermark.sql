{% macro get_max_watermark(column_name, model_ref) %}

    {%- set default_val = '1900-01-01' -%}

    {%- if execute and is_incremental() and not flags.FULL_REFRESH -%}

        {%- set relation = adapter.get_relation(
            database=model_ref.database,
            schema=model_ref.schema,
            identifier=model_ref.name
        ) -%}

        {%- if relation is not none -%}

            {%- set columns = adapter.get_columns_in_relation(relation) -%}

            {%- set column_names = columns | map(attribute='name') | list -%}

            {%- if column_name | upper in column_names -%}

                {% set query %}
                    select coalesce(max({{ column_name }}),'{{ default_val }}')::string
                    from {{ relation }}
                {% endset %}

                {% set results = run_query(query) %}

                {% if results and results.rows %}
                    {{ return(results.columns[0][0]) }}
                {% endif %}

            {% endif %}

        {% endif %}

    {% endif %}

    {{ return(default_val) }}

{% endmacro %}
{% macro cohort_month(signup_date) %}
    date_trunc(signup_date, month)
{% endmacro %}

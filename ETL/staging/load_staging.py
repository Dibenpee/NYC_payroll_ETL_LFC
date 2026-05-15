from src.utils.sql_loader import read_sql_files


def init_stg_layer(cur):
    stg_ddl_query = read_sql_files("sql/ddl/02_create_stg_tables.sql")
    cur.execute(stg_ddl_query)
    cur.execute("TRUNCATE TABLE stg.nyc_payroll;")


def load_stg_layer(cur):
    stg_dml_query = read_sql_files("sql/dml/02_load_stg_tables.sql")
    cur.execute(stg_dml_query)
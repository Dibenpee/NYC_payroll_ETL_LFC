from src.utils.sql_loader import read_sql_files

def init_raw_layer(cur):
    raw_ddl_query = read_sql_files("sql/ddl/01_create_raw_tables.sql")
    cur.execute(raw_ddl_query)
    cur.execute("TRUNCATE TABLE raw.nyc_payroll;")

def load_raw_layer(cur):
    raw_dml_query = read_sql_files("sql/dml/01_load_raw_tables.sql")

    with open("Citywide_Payroll_Data__Fiscal_Year_.csv", "r") as file:
        next(file)
        cur.copy_expert(raw_dml_query, file)    
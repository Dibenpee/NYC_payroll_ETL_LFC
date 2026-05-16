from src.utils.sql_loader import read_sql_files


def init_final_layer(cur):
    final_ddl_query = read_sql_files("sql/ddl/03_create_final_tables.sql")
    cur.execute(final_ddl_query)
    cur.execute("TRUNCATE TABLE final.nyc_payroll;")

def load_final_layer(cur):
    dim_employee_query  = read_sql_files("sql/dml/03_load_dim_employees.sql")
    dim_agency_query    = read_sql_files("sql/dml/03_load_dim_agency.sql")
    dim_location_query  = read_sql_files("sql/dml/03_load_dim_location.sql")
    dim_title_query     = read_sql_files("sql/dml/03_load_dim_titles.sql")
    fact_payroll_query  = read_sql_files("sql/dml/03_load_fact_payroll.sql")

    cur.execute("SET work_mem = '256MB';")
    cur.execute("SET maintenance_work_mem = '512MB';")
    

    cur.execute(dim_employee_query)
    print("dim_employee loaded successfully")

    cur.execute(dim_agency_query)
    print("dim_agency loaded successfully")

    cur.execute(dim_location_query)
    print("dim_location loaded successfully")

    cur.execute(dim_title_query)
    print("dim_title loaded successfully")

    cur.execute(fact_payroll_query)
    print("fact_payroll loaded successfully")

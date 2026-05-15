import psycopg2

def get_connection():
    conn = psycopg2.connect(
        host="localhost",
        database="ProjectDB",
        user="postgres",
        password="4695"
    )
    print("db connected successfully")
    return conn
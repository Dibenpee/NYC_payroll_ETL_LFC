from database import get_postgresql_connction

from ETL.raw.load_raw import (init_raw_layer, load_raw_layer)

from ETL.staging.load_staging import (init_stg_layer, load_stg_layer)

from ETL.final.load_final import (init_final_layer, load_final_layer)

def exe():
    conn = get_postgresql_connction()
    cur = conn.cursor()
    
    #init raw layer
    init_raw_layer(cur)
    #load raw layer
    load_raw_layer(cur)
    conn.commit()
    print("raw layer connected successfully")

    #init staging layer
    init_stg_layer(cur)
    #load staging layer          
    load_stg_layer(cur)   
    conn.commit()
    print("staging layer connected successfully")

    # init final layer
    init_final_layer(cur)
    #load final layer
    load_final_layer(cur)
    conn.commit()
    print("final layer loaded successfully")

    conn.close()

if __name__ == "__main__":
    try:
        exe()
    except Exception as e:
        print(f"Error: {e}")
        raise
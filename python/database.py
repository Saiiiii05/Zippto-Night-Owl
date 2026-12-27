import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

load_dotenv()

def get_engine():
    connection_url = URL.create(
        drivername="postgresql+psycopg2",
        username=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        host=os.getenv("DB_HOST", "localhost"),
        port=int(os.getenv("DB_PORT", "5432")),
        database=os.getenv("DB_NAME")
    )

    return create_engine(connection_url)

def test_connection():
    try:
        engine = get_engine()

        with engine.connect() as connection:
            result = connection.execute(text("SELECT version()"))
            print("PostgreSQL connected successfully!")
            print(result.fetchone()[0])

        return True

    except Exception as error:
        print("Database connection failed:", error)
        return False
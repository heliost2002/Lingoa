from sqlalchemy import create_engine
from sqlalchemy import text

from ..config import settings

engine = create_engine(settings.database_url, future=True)


def ping_db() -> bool:
    with engine.connect() as connection:
        connection.execute(text("SELECT 1"))
    return True

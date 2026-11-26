FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD ["sh", "-c", "until python -c \"import os, MySQLdb; MySQLdb.connect(host=os.environ.get('MYSQL_HOST','db'), user=os.environ.get('MYSQL_USER','root'), passwd=os.environ.get('MYSQL_PASSWORD',''), db=os.environ.get('MYSQL_DATABASE','django_api'), port=int(os.environ.get('MYSQL_PORT',3306)))\"; do echo 'Esperando a MySQL...'; sleep 2; done && python manage.py migrate --noinput && python manage.py runserver 0.0.0.0:8000"]

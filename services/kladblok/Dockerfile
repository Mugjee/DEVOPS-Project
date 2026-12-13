FROM python:3.14.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .
COPY templates/ templates/

ENV DATABASE=/data/notities.db
RUN mkdir /data

EXPOSE 8000

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--threads", "4", "app:app"]
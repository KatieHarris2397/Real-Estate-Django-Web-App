FROM mirror.gcr.io/library/python:3.9-slim

# Install system dependencies for Pillow and other Python C extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev gcc libjpeg-dev zlib1g-dev && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Use builder pattern for cleaner final image
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Pre-collect static files for production
RUN python manage.py collectstatic --noinput 2>/dev/null || true

ENV PYTHONUNBUFFERED=1
ENV DJANGO_SETTINGS_MODULE=realestate.settings
ENV PYTHONPATH=/app

EXPOSE 8000

# Combined command to run migrations and start gunicorn
CMD ["sh", "-c", "python manage.py migrate --noinput && gunicorn realestate.wsgi:application --bind 0.0.0.0:8000 --workers 4"]"]
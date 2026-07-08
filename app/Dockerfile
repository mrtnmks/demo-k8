FROM python:3.12-slim

WORKDIR /app
RUN pip install --no-cache-dir flask==3.0.3

COPY app.py .

# APP_VERSION/APP_COLOR are overridden per-deployment to show rollouts.
ENV APP_VERSION=v1 \
    APP_COLOR=#1C7293

EXPOSE 8080
CMD ["python", "app.py"]

FROM python:3.12-slim
WORKDIR /app
# OTel 패키지를 이미지에 넣지 않는다. Operator의 init container가 Pod 시작 때 넣어 준다.
RUN pip install --no-cache-dir flask==3.1.0 requests==2.32.3
COPY app.py .
CMD ["python", "app.py"]

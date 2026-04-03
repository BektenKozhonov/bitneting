# Сборка
FROM ubuntu:22.04 AS builder
RUN apt-get update && apt-get install -y \
    build-essential cmake git python3 python3-pip clang libcurl4-openssl-dev
WORKDIR /app
COPY . .
# Собираем под Linux (внутри Docker всегда Linux)
RUN python3 setup_env.py --build

# Финальный образ
FROM ubuntu:22.04
WORKDIR /app
# Копируем только скомпилированный сервер
COPY --from=builder /app/build/bin/llama-server /app/
# Папку с моделями будем пробрасывать через volume, чтобы не раздувать образ
VOLUME /app/models
EXPOSE 8080

ENTRYPOINT ["./llama-server"]
CMD ["-m", "/app/models/Falcon3-10B-Instruct-1.58bit-i1-GGUF.gguf", "--host", "0.0.0.0", "--port", "8080", "-t", "8", "-c", "2048"]
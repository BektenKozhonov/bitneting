FROM ubuntu:22.04 AS builder
RUN apt-get update && apt-get install -y \
    build-essential cmake git python3 python3-pip clang libcurl4-openssl-dev

WORKDIR /app
COPY . .

# Вот это ключевое — подтягиваем llama.cpp
RUN git submodule update --init --recursive

RUN mkdir build && cd build && \
    cmake .. -DBUILD_SHARED_LIBS=OFF && \
    cmake --build . --config Release

# Финальный образ
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y libgomp1 libcurl4-openssl-dev && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=builder /app/build /app/build

# Регистрируем .so на случай динамической линковки
RUN find /app/build -name "*.so*" -exec dirname {} \; | sort -u > /etc/ld.so.conf.d/bitnet.conf && ldconfig

ENV LC_ALL=C.UTF-8
VOLUME /app/models
EXPOSE 8080

ENTRYPOINT ["/app/build/bin/llama-server"]
CMD ["-m", "/app/models/ggml-model-i2_s.gguf", "--host", "0.0.0.0", "--port", "8080", "-t", "8", "-c", "2048"]
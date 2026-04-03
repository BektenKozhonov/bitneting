# BitNeting 🚀

**Windows-оптимизированный форк [Microsoft BitNet](https://github.com/microsoft/BitNet) с Docker API сервером**

Запуск 10B+ моделей на обычном CPU со скоростью ~5 токенов/сек благодаря 1.58-битному квантованию. Полностью OpenAI-совместимый API из коробки.

---

## Что умеет

- **Локальный LLM на CPU** — никаких GPU, облаков и API-ключей
- **OpenAI-совместимый API** — `http://localhost:8080/v1/chat/completions`
- **Docker за 1 команду** — `docker compose up --build`
- **Tool Calling через промпт** — модель корректно возвращает JSON для вызова функций
- **Windows-фиксы из коробки** — исправлены ошибки clang-cl, chrono, SWA assert

---

## Системные требования

### Нативная сборка (Windows)
- **ОС:** Windows 10/11 (x64)
- **Компилятор:** [Visual Studio 2022](https://visualstudio.microsoft.com/ru/downloads/) с компонентом "Разработка классических приложений на C++"
- **Инструменты:** CMake 3.20+, Git, Python 3.10+
- **Терминал:** **x64 Native Tools Command Prompt для VS 2022** (критично!)

### Docker
- Docker Desktop
- ~2 GB свободного места (образ + модель)

---

## Быстрый старт

### Вариант 1: Docker (рекомендуется)

```bash
git clone --recursive https://github.com/BektenKozhonov/bitneting.git
cd bitneting
```

Скачайте модель в папку `models/`:
- [Falcon 3 10B Instruct 1.58bit GGUF](https://huggingface.co/tiiuae/Falcon3-10B-Instruct-1.58bit-GGUF) — рекомендуется
- [Microsoft BitNet 3B](https://huggingface.co/microsoft/BitNet-b1.58-3B) — легче, быстрее

Запуск:

```bash
docker compose up --build -d
```

Проверка:

```bash
curl http://localhost:8080/health
```

### Вариант 2: Нативная сборка (Windows)

```powershell
git clone --recursive https://github.com/BektenKozhonov/bitneting.git
cd bitneting
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
```

Откройте **x64 Native Tools Command Prompt** и выполните:

```powershell
python setup_env.py
```

Запуск инференса:

```powershell
python run_inference.py -m models/your_model.gguf -p "<|user|>\nYour question here\n<|assistant|>\n" -n 512 -t 8
```

---

## Использование API

### Chat Completions

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [{"role": "user", "content": "Explain quantum computing in 3 sentences"}],
    "temperature": 0.7
  }'
```

### Python (OpenAI SDK)

```python
from openai import OpenAI

client = OpenAI(
    base_url="http://localhost:8080/v1",
    api_key="not-needed"
)

response = client.chat.completions.create(
    model="bitnet",
    messages=[{"role": "user", "content": "Привет!"}]
)
print(response.choices[0].message.content)
```

### Tool Calling (через System Prompt)

Нативный `tools` параметр не поддерживается сервером, но модель отлично следует инструкциям через system prompt:

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {"role": "system", "content": "You have access to functions. When you need to call one, respond ONLY with JSON: {\"function\": \"name\", \"arguments\": {\"key\": \"value\"}}. Available functions: get_weather(city: string) - returns weather for a city."},
      {"role": "user", "content": "What is the weather in Bishkek?"}
    ],
    "temperature": 0.1
  }'
```

Ответ модели:
```json
{"function": "get_weather", "arguments": {"city": "Bishkek"}}
```

Это позволяет строить полноценные агентные пайплайны: получить JSON → вызвать функцию → результат обратно → финальный ответ.

---

## Docker Compose

```yaml
services:
  bitnet-api:
    build: .
    ports:
      - "8080:8080"
    volumes:
      - ./models:/app/models
    restart: always
    deploy:
      resources:
        limits:
          cpus: '8'
```

---

## Исправленные баги (Windows)

Этот форк содержит фиксы, без которых сборка на Windows падает:

| Проблема | Файл | Решение |
|----------|------|---------|
| Строгая типизация clang-cl | `ggml-bitnet-mad.cpp:811` | Явное приведение `(int8_t *)` |
| `no type named 'system_clock'` | `3rdparty/llama.cpp/common.cpp:445` | Добавлен `#include <chrono>`, полные имена `std::chrono::system_clock` |
| SWA Assert crash (Falcon/Phi-4) | `llama.cpp:10539` | Закомментирован `GGML_ASSERT(hparams.n_swa > 0)` |

---

## Заметки

- **Скорость:** ~3–6 токенов/сек на 10B моделях, 8 потоков CPU
- **Математика:** 1.58-бит модели слабы в точных вычислениях — лучше для чата, логики, классификации
- **Мультимодальность:** только текст, картинки не поддерживаются
- **Совместимость:** работает с любым инструментом, который поддерживает OpenAI API — Open WebUI, LangChain, собственные агенты

---

## Рекомендуемые модели

| Модель | Размер | Скорость | Качество |
|--------|--------|----------|----------|
| [Falcon 3 10B Instruct 1.58bit](https://huggingface.co/tiiuae/Falcon3-10B-Instruct-1.58bit-GGUF) | ~2 GB | ~5 tok/s | Хорошее |
| [Microsoft BitNet 3B](https://huggingface.co/microsoft/BitNet-b1.58-3B) | ~0.4 GB | ~15 tok/s | Базовое |

---

## Автор

[Bekten Kozhonov](https://github.com/BektenKozhonov)

Форк [Microsoft BitNet](https://github.com/microsoft/BitNet) с исправлениями для Windows и Docker-деплоем.

> AI tools were used during development and documentation.
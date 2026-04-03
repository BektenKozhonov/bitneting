# BitNeting 🚀

**Windows-optimized fork of [Microsoft BitNet](https://github.com/microsoft/BitNet) with a Docker API server**

Run 10B+ models on a regular CPU at ~5 tokens/sec thanks to 1.58-bit quantization. Fully OpenAI-compatible API out of the box.

---

## Features

- **Local LLM on CPU** — no GPU, no cloud, no API keys
- **OpenAI-compatible API** — `http://localhost:8080/v1/chat/completions`
- **Docker in 1 command** — `docker compose up --build`
- **Tool Calling via prompt** — model correctly returns JSON for function calls
- **Windows fixes included** — resolved clang-cl, chrono, and SWA assert errors

---

## System Requirements

### Native Build (Windows)
- **OS:** Windows 10/11 (x64)
- **Compiler:** [Visual Studio 2022](https://visualstudio.microsoft.com/downloads/) with "Desktop development with C++" workload
- **Tools:** CMake 3.20+, Git, Python 3.10+
- **Terminal:** **x64 Native Tools Command Prompt for VS 2022** (critical!)

### Docker
- Docker Desktop
- ~2 GB free disk space (image + model)

---

## Quick Start

### Option 1: Docker (recommended)

```bash
git clone --recursive https://github.com/BektenKozhonov/bitneting.git
cd bitneting
```

Download a model into the `models/` folder:
- [Falcon 3 10B Instruct 1.58bit GGUF](https://huggingface.co/tiiuae/Falcon3-10B-Instruct-1.58bit-GGUF) — recommended
- [Microsoft BitNet 3B](https://huggingface.co/microsoft/BitNet-b1.58-3B) — lighter, faster

Run:

```bash
docker compose up --build -d
```

Verify:

```bash
curl http://localhost:8080/health
```

### Option 2: Native Build (Windows)

```powershell
git clone --recursive https://github.com/BektenKozhonov/bitneting.git
cd bitneting
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
```

Open **x64 Native Tools Command Prompt** and run:

```powershell
python setup_env.py
```

Run inference:

```powershell
python run_inference.py -m models/your_model.gguf -p "<|user|>\nYour question here\n<|assistant|>\n" -n 512 -t 8
```

---

## API Usage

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
    messages=[{"role": "user", "content": "Hello!"}]
)
print(response.choices[0].message.content)
```

### Tool Calling (via System Prompt)

The native `tools` parameter is not supported by the server, but the model follows instructions well through the system prompt:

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

Model response:
```json
{"function": "get_weather", "arguments": {"city": "Bishkek"}}
```

This enables building full agent pipelines: get JSON → call function → feed result back → get final response.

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

## Bug Fixes (Windows)

This fork includes fixes without which the build fails on Windows:

| Issue | File | Fix |
|-------|------|-----|
| Strict clang-cl type casting | `ggml-bitnet-mad.cpp:811` | Explicit `(int8_t *)` cast |
| `no type named 'system_clock'` | `3rdparty/llama.cpp/common.cpp:445` | Added `#include <chrono>`, fully qualified `std::chrono::system_clock` |
| SWA Assert crash (Falcon/Phi-4) | `llama.cpp:10539` | Commented out `GGML_ASSERT(hparams.n_swa > 0)` |

---

## Notes

- **Speed:** ~3–6 tokens/sec on 10B models with 8 CPU threads
- **Math:** 1.58-bit models are weak at precise calculations — best for chat, reasoning, and classification
- **Multimodal:** text only, no image support
- **Compatibility:** works with any tool that supports the OpenAI API — Open WebUI, LangChain, custom agents

---

## Recommended Models

| Model | Size | Speed | Quality |
|-------|------|-------|---------|
| [Falcon 3 10B Instruct 1.58bit](https://huggingface.co/tiiuae/Falcon3-10B-Instruct-1.58bit-GGUF) | ~2 GB | ~5 tok/s | Good |
| [Microsoft BitNet 3B](https://huggingface.co/microsoft/BitNet-b1.58-3B) | ~0.4 GB | ~15 tok/s | Basic |

---

## Author

[Bekten Kozhonov](https://github.com/BektenKozhonov)

Fork of [Microsoft BitNet](https://github.com/microsoft/BitNet) with Windows fixes and Docker deployment.

> AI tools were used during development and documentation.
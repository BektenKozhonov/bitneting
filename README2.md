# BitNeting 🚀 (Windows Optimized Fork)

Этот репозиторий — форк официального [Microsoft BitNet](https://github.com/microsoft/BitNet), адаптированный для стабильной работы на **Windows 10/11** с использованием архитектур **Falcon 3** и **Llama 3**.

Основная фишка: запуск 10B+ моделей на обычном CPU со скоростью \~5 токенов/сек благодаря 1.58-битному квантованию.

-----

## 🛠 Системные требования

  * **ОС:** Windows 10/11 (x64)
  * **Компилятор:** [Visual Studio 2022](https://visualstudio.microsoft.com/ru/downloads/) (обязательно с компонентом "Разработка классических приложений на C++")
  * **Инструменты:** CMake (3.20+), Git, Python 3.10+
  * **Терминал:** Используйте **x64 Native Tools Command Prompt для VS 2022** (это критично\!).

-----

## 🚀 Быстрый старт (Windows)

### 1\. Клонирование

```powershell
git clone --recursive https://github.com/BektenKozhonov/bitneting.git
cd bitneting
```

### 2\. Подготовка окружения

```powershell
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
```

-----

## ⚠️ Критические исправления (Fix List)

При сборке на Windows стандартными средствами Clang/MSVC возникают ошибки. Мы их уже пофиксили в этом форке, но вот что нужно знать, если что-то пойдет не так:

### 1\. Ошибка типов в `ggml-bitnet-mad.cpp` (Строка 811)

Компилятор Clang на Windows строже к типам. Мы добавили явное приведение:
`int8_t * ptr = (int8_t *) ...` вместо прямого присваивания `const`.

### 2\. Конфликт имен в `common.cpp` (Строка 445)

В папке `3rdparty/llama.cpp` возникает ошибка `no type named 'system_clock'`. Это конфликт с функцией `clock()` из Windows SDK.

  * **Решение:** В начало файла добавлен `#include <chrono>`, а вызовы заменены на полные: `std::chrono::system_clock`.

### 3\. Падение Phi-4 / Falcon (SWA Assert)

В файле `llama.cpp` на строке **10539** стоит проверка: `GGML_ASSERT(hparams.n_swa > 0)`.
Многие современные модели (включая Falcon 1.58bit) имеют этот параметр равным 0 в GGUF, что вызывает краш. Мы закомментировали эту проверку для стабильности.

-----

## 🏗 Сборка

Откройте **x64 Native Tools Command Prompt** и выполните:

```powershell
python setup_env.py
```

Если вы меняете модель (например, переходите с 8B на 10B), рекомендуется удалить папку `build` и запустить сборку заново, чтобы перегенерировать ядра под нужную размерность матриц.

-----

## 🤖 Запуск моделей

### Рекомендуемые модели:

  * **Falcon 3 10B Instruct (1.58bit):** [Скачать GGUF](https://huggingface.co/tiiuae/Falcon3-10B-Instruct-1.58bit-GGUF)
  * **Microsoft 3B (Official):** [Скачать GGUF](https://www.google.com/search?q=https://huggingface.co/microsoft/BitNet-b1.58-3B)

### Команда запуска:

Для адекватных ответов **всегда** используйте структурные теги:

```powershell
python run_inference.py -m models/your_model.gguf -p "<|user|>\nYour question here\n<|assistant|>\n" -n 512 -t 8
```

-----

## 🐳 Docker (Experimental)

Если не хотите возиться с компиляторами:

1.  Отредактируйте путь к моделям в `.env`.
2.  Запустите:

<!-- end list -->

```powershell
docker-compose up --build
```

Сервис будет доступен по адресу `http://localhost:8080` с OpenAI-совместимым API.

-----

## 📝 Заметки для Data Scientist

  * **Математика:** Модели 1.58-бит плохо справляются с точными вычислениями. Используйте их для логики, чата и классификации.
  * **Скорость:** Ожидайте \~3-6 токенов/сек на 10B моделях при 8 потоках CPU.

-----

### 💬 Контакты

Автор форка: [Bekten Kozhonov](https://www.google.com/search?q=https://github.com/BektenKozhonov)

Thanks Gemini PRO for helping!

-----
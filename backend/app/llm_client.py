import os
import requests


YANDEX_API_KEY = os.getenv("YANDEX_API_KEY")
YANDEX_FOLDER_ID = os.getenv("YANDEX_FOLDER_ID")
YANDEX_MODEL_URI = os.getenv("YANDEX_MODEL_URI")


def _fallback_answer(messages: list[dict]) -> str:
    user_content = messages[-1]["content"] if messages else ""

    if "ФАКТЫ ИССЛЕДОВАНИЙ:" not in user_content:
        return (
            "LLM не настроена. Это fallback-ответ: я получил вопрос, "
            "но не нашёл переданный контекст фактов."
        )

    facts_part = user_content.split("ФАКТЫ ИССЛЕДОВАНИЙ:", 1)[-1]
    facts_part = facts_part.split("Вопрос исследователя:", 1)[0].strip()

    facts = [
        line.strip("- ").strip()
        for line in facts_part.splitlines()
        if line.strip().startswith("-")
    ]

    if not facts:
        return "В базе знаний нет фактов под выбранный сегмент и категорию."

    return (
        "На основе найденных фактов можно сказать следующее: "
        + " ".join(facts[:5])
    )


def generate_answer(messages: list[dict]) -> str:
    """
    Если настроены YandexGPT env-переменные — идём в YandexGPT.
    Если нет — возвращаем fallback, чтобы проект работал локально и на GitHub.
    """

    if not YANDEX_API_KEY or not YANDEX_FOLDER_ID:
        return _fallback_answer(messages)

    model_uri = YANDEX_MODEL_URI or f"gpt://{YANDEX_FOLDER_ID}/yandexgpt-lite"

    url = "https://llm.api.cloud.yandex.net/foundationModels/v1/completion"

    payload = {
        "modelUri": model_uri,
        "completionOptions": {
            "stream": False,
            "temperature": 0.3,
            "maxTokens": 1000,
        },
        "messages": messages,
    }

    headers = {
        "Authorization": f"Api-Key {YANDEX_API_KEY}",
        "Content-Type": "application/json",
    }

    response = requests.post(url, json=payload, headers=headers, timeout=60)
    response.raise_for_status()

    data = response.json()
    alternatives = data.get("result", {}).get("alternatives", [])

    if not alternatives:
        return "Модель не вернула ответ."

    return alternatives[0]["message"]["text"]
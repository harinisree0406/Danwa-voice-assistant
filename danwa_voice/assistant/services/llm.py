import json
import requests
from django.conf import settings

BASE_PROMPT = """You are the intent parser for the Danwa shopping app.
Reply ONLY with JSON: {"intent": "...", "category": null, "item": null, "shop": null}
Allowed intents: nearby_shops, show_menu, search_item, offers, order_status, greeting, unknown.

Rules:
- show_menu: the user asks for a menu, dishes, or what a shop/restaurant has.
  Put the shop name in "shop". If the user says "its", "this", "that" or "the shop" instead of a name, set "shop" to null.
- nearby_shops: category examples are restaurant, grocery.
- search_item: the user asks for one specific food or product, put it in "item".
Do not add any other text."""


def parse_intent(user_text: str, context: dict | None = None) -> dict:
    prompt = BASE_PROMPT
    if context and context.get("last_shop_name"):
        prompt += f'\nThe user was last talking about the shop "{context["last_shop_name"]}".'

    payload = {
        "model": settings.OLLAMA_MODEL,
        "stream": False,
        "format": "json",
        "messages": [
            {"role": "system", "content": prompt},
            {"role": "user", "content": user_text},
        ],
    }
    try:
        r = requests.post(settings.OLLAMA_URL, json=payload, timeout=60)
        return json.loads(r.json()["message"]["content"])
    except Exception:
        return {"intent": "unknown"}
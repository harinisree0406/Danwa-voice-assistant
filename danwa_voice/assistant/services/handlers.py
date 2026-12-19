from .danwa_client import DanwaClient


def handle(intent_data: dict, lat=None, lng=None, context=None) -> dict:
    context = context or {}
    client = DanwaClient()
    intent = intent_data.get("intent")

    if intent == "nearby_shops":
        shops = client.nearby_shops(lat, lng, intent_data.get("category"))[:3]
        if not shops:
            return {"reply": "I couldn't find any shops nearby.", "cards": [], "context": context}
        names = ", ".join(s["name"] for s in shops)
        # Remember the closest shop so "show its menu" works next
        new_context = {"last_shop_id": shops[0]["id"], "last_shop_name": shops[0]["name"]}
        return {
            "reply": f"I found {len(shops)} places near you: {names}. The closest is {shops[0]['name']}. Want to see its menu?",
            "cards": shops,
            "context": new_context,
        }

    if intent == "show_menu":
        shop = None
        spoken_name = intent_data.get("shop")

        if spoken_name:
            shop = client.find_shop(spoken_name)
            if not shop:
                return {"reply": f"I couldn't find a shop called {spoken_name}.", "cards": [], "context": context}
        elif context.get("last_shop_id"):
            shop = client.get_shop(context["last_shop_id"])

        if not shop:
            return {
                "reply": "Which shop's menu would you like? You can say 'find nearby restaurants' first.",
                "cards": [],
                "context": context,
            }

        items = client.shop_menu(shop["id"])
        new_context = {"last_shop_id": shop["id"], "last_shop_name": shop["name"]}
        if not items:
            return {"reply": f"{shop['name']} has no items listed right now.", "cards": [], "context": new_context}

        top = items[:4]
        spoken = ", ".join(f"{i['name']} for ₹{i['price']}" for i in top)
        more = f" and {len(items) - 4} more" if len(items) > 4 else ""
        return {
            "reply": f"Here's the menu at {shop['name']}: {spoken}{more}.",
            "cards": items,
            "context": new_context,
        }

    if intent == "search_item":
        items = client.search_items(intent_data.get("item") or "")
        if not items:
            return {"reply": "I couldn't find that item.", "cards": [], "context": context}
        first = items[0]
        return {"reply": f"{first['name']} is available for ₹{first['price']}. Shall I add it to your cart?",
                "cards": items, "context": context}

    if intent == "greeting":
        return {"reply": "Hi! You can ask me to find nearby shops, show a menu, or search for food.",
                "cards": [], "context": context}

    return {"reply": "Sorry, I didn't get that. Try 'find nearby restaurants'.", "cards": [], "context": context}
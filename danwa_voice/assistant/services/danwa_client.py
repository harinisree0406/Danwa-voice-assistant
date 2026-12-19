import difflib
import requests
from django.conf import settings

MOCK_SHOPS = [
    {"id": 1, "name": "Maruthi Veg Restaurant", "category": "restaurant", "distance_km": 3.2, "rating": 4.6},
    {"id": 2, "name": "Vasantha Bhavan", "category": "restaurant", "distance_km": 7.5, "rating": 4.2},
    {"id": 3, "name": "ABC Mart", "category": "grocery", "distance_km": 1.1, "rating": 4.0},
]

MOCK_ITEMS = [
    {"id": 10, "shop_id": 1, "name": "Veg Cheese Fingers", "price": 70, "veg": True},
    {"id": 11, "shop_id": 1, "name": "Paalkova Bun", "price": 45, "veg": True},
    {"id": 12, "shop_id": 1, "name": "Butter Kulcha", "price": 50, "veg": True},
    {"id": 13, "shop_id": 1, "name": "Brownie", "price": 75, "veg": True},
    {"id": 20, "shop_id": 2, "name": "Masala Dosa", "price": 90, "veg": True},
    {"id": 21, "shop_id": 2, "name": "Chicken Biryani", "price": 180, "veg": False},
    {"id": 22, "shop_id": 2, "name": "Filter Coffee", "price": 30, "veg": True},
    {"id": 30, "shop_id": 3, "name": "Milk 1L", "price": 60, "veg": True},
    {"id": 31, "shop_id": 3, "name": "Brown Bread", "price": 45, "veg": True},
]


class DanwaClient:
    """All calls to Danwa's REST API live here, so the rest of the code never changes."""

    def __init__(self, token=None):
        self.base = settings.DANWA_API_BASE_URL
        self.mock = settings.DANWA_USE_MOCK
        self.headers = {"Authorization": f"Bearer {token}"} if token else {}

    def nearby_shops(self, lat, lng, category=None):
        if self.mock:
            shops = [s for s in MOCK_SHOPS if not category or s["category"] == category]
            return sorted(shops, key=lambda s: s["distance_km"])
        # TODO: replace with the real endpoint once you have the API docs
        r = requests.get(f"{self.base}/shops/nearby", params={"lat": lat, "lng": lng, "category": category},
                         headers=self.headers, timeout=10)
        r.raise_for_status()
        return r.json()

    def find_shop(self, name):
        """Find a shop by spoken name. Speech-to-text can misspell, so match loosely."""
        if self.mock:
            q = name.lower().strip()
            names = {s["name"].lower(): s for s in MOCK_SHOPS}
            for n, shop in names.items():
                if q in n or n in q:
                    return shop
            close = difflib.get_close_matches(q, names.keys(), n=1, cutoff=0.5)
            return names[close[0]] if close else None
        # TODO: real shop search endpoint
        r = requests.get(f"{self.base}/shops/search", params={"q": name}, headers=self.headers, timeout=10)
        r.raise_for_status()
        results = r.json()
        return results[0] if results else None

    def get_shop(self, shop_id):
        if self.mock:
            return next((s for s in MOCK_SHOPS if s["id"] == shop_id), None)
        # TODO: real shop detail endpoint
        r = requests.get(f"{self.base}/shops/{shop_id}", headers=self.headers, timeout=10)
        r.raise_for_status()
        return r.json()

    def shop_menu(self, shop_id):
        if self.mock:
            return [i for i in MOCK_ITEMS if i["shop_id"] == shop_id]
        # TODO: real menu endpoint
        r = requests.get(f"{self.base}/shops/{shop_id}/menu", headers=self.headers, timeout=10)
        r.raise_for_status()
        return r.json()

    def search_items(self, query):
        if self.mock:
            return [i for i in MOCK_ITEMS if query.lower() in i["name"].lower()]
        r = requests.get(f"{self.base}/items/search", params={"q": query}, headers=self.headers, timeout=10)
        r.raise_for_status()
        return r.json()
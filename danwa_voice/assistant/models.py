from django.db import models

# Create your models here.
from django.db import models


class ChatLog(models.Model):
    session_id = models.CharField(max_length=64, db_index=True)
    user_text = models.TextField()
    intent = models.CharField(max_length=50, blank=True)
    reply = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.session_id}: {self.user_text[:40]}"


class Cart(models.Model):
    STATUS_CHOICES = [("open", "Open"), ("ordered", "Ordered")]

    session_id = models.CharField(max_length=64, db_index=True)
    shop_id = models.IntegerField(null=True, blank=True)  # Danwa's shop id
    status = models.CharField(max_length=10, choices=STATUS_CHOICES, default="open")
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Cart {self.id} ({self.status})"


class CartItem(models.Model):
    cart = models.ForeignKey(Cart, related_name="items", on_delete=models.CASCADE)
    item_id = models.IntegerField()  # Danwa's item id
    name = models.CharField(max_length=120)  # saved copy, so the cart still reads fine later
    price = models.DecimalField(max_digits=8, decimal_places=2)
    quantity = models.PositiveIntegerField(default=1)

    def __str__(self):
        return f"{self.quantity} x {self.name}"
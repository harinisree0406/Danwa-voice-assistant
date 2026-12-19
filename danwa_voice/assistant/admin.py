from django.contrib import admin

# Register your models here.
from django.contrib import admin
from .models import ChatLog, Cart, CartItem

admin.site.register(ChatLog)
admin.site.register(Cart)
admin.site.register(CartItem)
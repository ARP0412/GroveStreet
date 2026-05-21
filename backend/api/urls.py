from django.urls import path, include
from . import views

urlpatterns = [
    # productos
    path('products/', views.product_list),
    path('products/<int:product_id>/images/',views.product_images),

    # usuarios
    path('register/', views.register_user),
    path('login/', views.login_user),
    #path('update_user/', views.update_user),

    # carrito
    path('cart/<int:user_id>/', views.get_cart),
    path('add-to-cart/', views.add_to_cart),
    path('update-cart-item/', views.update_cart_item),
    path('remove-cart-item/<int:item_id>/', views.remove_cart_item),
    path('checkout/', views.checkout),
]

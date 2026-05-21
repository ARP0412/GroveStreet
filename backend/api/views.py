from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from django.shortcuts import get_object_or_404
from django.db import transaction
from django.http import JsonResponse
from .supabase_client import supabase

from django.contrib.auth.models import User
from .models import Product, Cart, CartItem
from .serializers import ProductSerializer, CartSerializer, CartItemSerializer, AddCartItemSerializer, UpdateCartItemSerializer

# Productos 
@api_view(['GET'])
def product_list(request):

    try:
        response = supabase.table(
            'products'
        ).select('*').execute()

        if response.data is None:

            return Response(
                {
                 "error":
                 "No se pudieron obtener productos"
                },
                status=500
            )

        return Response(response.data)

    except Exception as e:

        return Response(
            {"error":str(e)},
            status=500
        )




@api_view(['GET'])
def product_images(request, product_id):

    try:

        response = (
            supabase
            .table('product_images')
            .select('*')
            .eq('product_id', product_id)
            .execute()
        )

        return Response(response.data)

    except Exception as e:
        return Response(
            {"error": str(e)},
            status=500)




# Obtener carrito del usuario 
@api_view(['GET'])
def get_cart(request, user_id):
    user = get_object_or_404(User, id=user_id)
    cart, _ = Cart.objects.get_or_create(user=user)
    serializer = CartSerializer(cart)
    return Response(serializer.data)

# Agregar al carrito 
@api_view(['POST'])
def add_to_cart(request):
    user_id = request.data.get('user_id')
    product_id = request.data.get('product_id')
    quantity = int(request.data.get('quantity', 1))

    if not user_id or not product_id:
        return Response({'error': 'user_id y product_id son requeridos'}, status=status.HTTP_400_BAD_REQUEST)

    user = get_object_or_404(User, id=user_id)
    product = get_object_or_404(Product, id=product_id)

    if product.stock < quantity:
        return Response({'error': 'Stock insuficiente', 'available': product.stock}, status=status.HTTP_400_BAD_REQUEST)

    cart, _ = Cart.objects.get_or_create(user=user)

    # Si el item ya existe, sumamos la cantidad (sin exceder stock)
    cart_item, created = CartItem.objects.get_or_create(cart=cart, product=product)
    new_qty = cart_item.quantity + quantity if not created else quantity
    if new_qty > product.stock:
        return Response({'error': 'Stock insuficiente para la cantidad solicitada', 'available': product.stock}, status=status.HTTP_400_BAD_REQUEST)

    cart_item.quantity = new_qty
    cart_item.save()

    return Response({'message': 'Producto agregado al carrito'}, status=status.HTTP_200_OK)

# Actualizar cantidad de un item del carrito
@api_view(['PUT'])
def update_cart_item(request):
    """
    body: { "item_id": 5, "quantity": 2 }  (setea cantidad; si quantity = 0 => borra)
    """
    serializer = UpdateCartItemSerializer(data=request.data)
    if not serializer.is_valid():
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    item_id = serializer.validated_data['item_id']
    quantity = serializer.validated_data['quantity']

    cart_item = get_object_or_404(CartItem, id=item_id)
    product = cart_item.product

    if quantity == 0:
        cart_item.delete()
        return Response({'message': 'Item eliminado del carrito'}, status=status.HTTP_200_OK)

    if quantity > product.stock:
        return Response({'error': 'Stock insuficiente', 'available': product.stock}, status=status.HTTP_400_BAD_REQUEST)

    cart_item.quantity = quantity
    cart_item.save()
    return Response({'message': 'Cantidad actualizada'}, status=status.HTTP_200_OK)

# Eliminar item 
@api_view(['DELETE'])
def remove_cart_item(request, item_id):
    item = get_object_or_404(CartItem, id=item_id)
    item.delete()
    return Response({'message': 'Item eliminado'}, status=status.HTTP_200_OK)

# descontar stock y vaciar carrito
@api_view(['POST'])
def checkout(request):
    items = request.data.get('items', [])
    if not items:
        return Response({'error': 'No hay productos para procesar'}, status=status.HTTP_400_BAD_REQUEST)

    updated = []

    for item in items:
        product_id = item.get('product_id')
        quantity = int(item.get('quantity', 1))

        product = supabase.table("products").select("*").eq("id", product_id).execute()
        if not product.data:
            continue  # omite si no existe

        stock = product.data[0]['stock']
        if stock >= quantity:
            new_stock = stock - quantity
            supabase.table("products").update({"stock": new_stock}).eq("id", product_id).execute()
            updated.append({'product_id': product_id, 'new_stock': new_stock})

    return Response({'message': 'Pago procesado', 'updated': updated}, status=status.HTTP_200_OK)


# Autenticación con Supabase 
from django.views.decorators.csrf import csrf_exempt
import json

@csrf_exempt
@api_view(['POST'])
def register_user(request):
    try:
        data = json.loads(request.body)
        name = data.get("name")
        email = data.get("email")
        password = data.get("password")

        # Validar campos obligatorios
        if not name or not email or not password:
            return JsonResponse({"detail": "Faltan datos"}, status=400)

        # Verificar si el usuario ya existe
        existing = supabase.table("users").select("*").eq("email", email).execute()
        if existing.data:
            return JsonResponse({"detail": "El usuario ya existe"}, status=400)

        # Crear usuario en Supabase
        response = supabase.table("users").insert({
            "name": name,
            "email": email,
            "password": password
        }).execute()

        user = response.data[0]

        # Devuelve respuesta con Flutter
        return JsonResponse({
            "status": 200,
            "message": "Usuario registrado exitosamente",
            "user": {
                "id": user.get("id"),
                "name": user.get("name"),
                "email": user.get("email")
            }
        }, status=200)

    except Exception as e:
        print(" Error en register_user:", e)
        return JsonResponse({"detail": str(e)}, status=500)


@csrf_exempt
@api_view(['POST'])
def login_user(request):
    try:
        data = json.loads(request.body)
        email = data.get("email")
        password = data.get("password")

        # Validar datos
        if not email or not password:
            return JsonResponse({"detail": "Faltan datos"}, status=400)

        # Buscar usuario en Supabase
        response = supabase.table("users").select("*").eq("email", email).eq("password", password).execute()

        if not response.data:
            return JsonResponse({"detail": "Credenciales inválidas"}, status=401)

        user = response.data[0]

        # Enviar información completa al cliente
        return JsonResponse({
            "status": 200,
            "message": "Inicio de sesión exitoso",
            "user": {
                "id": user.get("id"),
                "name": user.get("name"),
                "email": user.get("email")
            }
        }, status=200)

    except Exception as e:
        print(" Error en login_user:", e)
        return JsonResponse({"detail": str(e)}, status=500)
















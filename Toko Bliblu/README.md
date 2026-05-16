# Toko Toko Bliblu 🛍️

Aplikasi toko online Flutter — Latihan Responsi IF-D

## 🔐 Login
- **Username**: bebas 
- **Password**: 123230187
- Session disimpan di SharedPreferences 

## ✨ Fitur
| Fitur | Status |
|-------|--------|
| Login (username bebas, password = NIM) | ✅ |
| Session persist (tidak perlu login ulang) | ✅ |
| Bottom Nav: Home & Profile | ✅ |
| List produk dari dummyjson API | ✅ |
| Search produk | ✅ |
| Detail produk (foto, info, qty control) | ✅ |
| Add to Cart (Hive, per username) | ✅ |
| Cart berbeda per user | ✅ |
| Hapus item dari cart | ✅ |
| Profile page + Logout | ✅ |

## 📁 Struktur Folder

```
lib/
├── main.dart                   # Entry point + Splash Screen
├── theme.dart                  # Tema warna & font (Poppins)
│
├── models/
│   ├── product.dart            # Model Product + @HiveType
│   ├── product.g.dart          # Hive adapter (pre-generated)
│   ├── cart_item.dart          # Model CartItem + @HiveType
│   └── cart_item.g.dart        # Hive adapter (pre-generated)
│
├── services/
│   ├── auth_service.dart       # Login/Logout via SharedPreferences
│   ├── product_service.dart    # Fetch produk dari dummyjson API
│   └── cart_service.dart       # CRUD cart per username via Hive
│
└── pages/
    ├── login_page.dart         # Halaman login
    ├── main_page.dart          # Wrapper BottomNavigationBar
    ├── home_page.dart          # List produk + search + cart button
    ├── detail_page.dart        # Detail produk + qty + add to cart
    ├── cart_page.dart          # Keranjang belanja per user
    └── profile_page.dart       # Info user + logout
```

## 🌐 API
- Base URL: `https://dummyjson.com/products`
- `GET /products?limit=50` → semua produk
- `GET /products/:id` → detail produk
- `GET /products/search?q={query}` → cari produk

## 🚀 Setup

```bash
# 1. Ganti NIM di lib/services/auth_service.dart
#    static const String _nimPassword = 'ISI_NIM_KAMU_DISINI';

# 2. Install dependencies
flutter pub get

# 3. Jalankan
flutter run
```

## 📦 Dependencies
```yaml
shared_preferences: ^2.2.2   # Session login
hive + hive_flutter: ^2.2.3  # Local DB cart
http: ^1.1.0                  # API request
cached_network_image: ^3.3.0  # Load gambar
google_fonts: ^6.1.0          # Font Poppins
```

# 💎 GUL JEWELS – Premium Jewellery Shopping App

<p align="center">
  A luxury-inspired jewellery shopping application built with Flutter and Firebase.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Dart-blue?logo=flutter" />
  <img src="https://img.shields.io/badge/Firebase-Backend-orange?logo=firebase" />
  <img src="https://img.shields.io/badge/Platform-Android-green?logo=android" />
  <img src="https://img.shields.io/badge/Status-In%20Development-yellow" />
</p>

---

## 📖 About the Project

**GUL JEWELS** is a premium jewellery e-commerce mobile application developed using Flutter and Firebase. The application is designed to provide customers with an elegant and convenient way to explore jewellery collections, discover products, manage wishlists and shopping carts, and place orders.

The application features a dedicated customer experience along with an administrative dashboard that allows administrators to manage products, orders, customers, promotional offers, and homepage banners.

The design combines a luxury-inspired visual identity with a user-friendly interface, using elegant typography, refined layouts, and gold-accented styling.

## ✨ Key Features

### 👤 1. Customer Authentication & Account

- Customer registration using email and password.
- Secure login with Firebase Authentication.
- Firebase-based user account management.
- Customer profile information storage.
- Email, phone number, and address collection during registration.
- Password visibility toggle.
- Forgot password and password update functionality.
- Role-based navigation for customers and administrators.
- Firebase authentication error handling.

### 🏠 2. Home Screen & Product Discovery

- Premium jewellery shopping homepage.
- Personalized welcome message.
- Elegant promotional and collection banners.
- Automatic promotional banner rotation.
- Dynamic product loading from Firebase Firestore.
- Jewellery category selection.
- Product search functionality.
- Product collection display.
- Product pricing and discount badges.
- Quick access to cart and wishlist.
- Locally saved cart and wishlist selections.

### 💍 3. Jewellery Product Management & Browsing

- Dynamic jewellery product catalogue.
- Product categories such as:
  - Rings
  - Necklaces
  - Earrings
  - Bracelets
  - Bangles
- Product images and descriptions.
- Metal type and weight information.
- Original price and offer price display.
- Automatic discount percentage calculation.
- Product details screen.
- Product quantity selection.
- Product sharing functionality.
- Add-to-cart option.
- Add-to-wishlist option.

### ❤️ 4. Wishlist Management

- Add products to wishlist.
- Remove products from wishlist.
- Dedicated wishlist screen.
- Save wishlist selections locally.
- Synchronize customer wishlist information with Firebase.
- View saved products and their prices.
- Easy access to wishlisted products.

### 🛒 5. Shopping Cart

- Dedicated shopping cart screen.
- Add and remove jewellery products.
- Increase or decrease product quantity.
- Search products within the cart.
- Original price and discounted price display.
- Automatic subtotal calculation.
- Delivery charge calculation.
- Free delivery eligibility calculation.
- Free delivery progress indicator.
- Move between cart and checkout.
- Undo support for applicable cart removal actions.

### 💳 6. Checkout & Order Placement

- Dedicated checkout screen.
- Customer email, phone number, and address.
- Load saved customer information from Firebase.
- Order item and quantity summary.
- Automatic subtotal calculation.
- GST calculation.
- Delivery charge calculation.
- Final order total calculation.
- Cash on Delivery payment option.
- UPI QR-based payment option.
- Order placement through Firebase Firestore.
- Save order details and payment information.
- Initial order status tracking.

**Payment note:** The UPI QR flow is a demonstration flow. The application does not automatically verify UPI transactions.

### 📦 7. My Orders & Order Tracking

- Dedicated order history screen.
- Retrieve customer orders from Firebase.
- Search orders by order ID, status, or city.
- Filter orders by status.
- Display order information.
- View individual order details.
- Order status badges.
- Visual order progress timeline.
- Support for statuses such as:
  - Pending
  - Confirmed
  - Processing
  - Shipped
  - Delivered
  - Cancelled

### 🧾 8. Invoice Generation

- Generate PDF invoices for orders.
- A4 invoice layout.
- Invoice number generation.
- Order and customer information.
- Product and quantity details.
- Payment method information.
- Download or print invoice using the printing package.

---

## 🛠️ Admin Panel Features

GUL JEWELS includes a separate administrative dashboard for managing the jewellery shopping application.

### 📊 9. Admin Dashboard

- Dedicated administrator dashboard.
- Role-based admin access.
- Centralized management interface.
- Quick navigation to management sections.
- Product management.
- Order management.
- Customer management.
- Wishlist overview.
- Promotional offer management.
- Homepage banner management.
- Application settings section.

### 💎 10. Product & Inventory Management

- Add new jewellery products.
- View existing products.
- Edit product information.
- Delete products.
- Store product information in Firebase Firestore.
- Upload and manage product information.
- Select jewellery category.
- Select metal type (Gold or Silver).
- Enter product weight.
- Enter metal rate.
- Calculate product price using weight and metal rate.
- Set product offer pricing.
- Display product collection information.

### 📋 11. Order Management

- View customer orders.
- Retrieve orders from Firebase Firestore.
- Filter orders by status.
- View individual order information.
- Monitor total orders and order value.
- Update order status.
- Manage the order lifecycle.

### 👥 12. Customer Management

- View registered customers.
- Retrieve customer information from Firebase.
- Search customers by name.
- Search by email.
- Search by customer ID.
- View customer account information.
- Display customer directory.

### ❤️ 13. Admin Wishlist Overview

- View customer wishlist information.
- Monitor users with wishlists.
- View total wishlist items.
- Display customer wishlist products.
- View product categories and prices.

### 🎯 14. Offers & Banner Management

- Dedicated promotional offer management section.
- Homepage promotional banner management.
- Manage banners displayed in the customer home screen.

### ⚙️ 15. Admin Settings

- Dedicated application settings section in the admin dashboard.

---

## 🎨 UI & Design

The application follows a luxury jewellery brand aesthetic.

- Premium and elegant interface.
- Gold-accented design elements.
- Refined typography.
- Carefully structured product cards.
- Jewellery-focused visual presentation.
- Consistent styling across customer and admin screens.
- Responsive Flutter layouts.

## 🧰 Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Firebase Storage | Firebase storage integration |
| Shared Preferences | Local cart and wishlist persistence |
| Image Picker | Image selection |
| PDF | Invoice generation |
| Printing | Invoice printing and sharing |
| Share Plus | Product sharing |

## 📂 Project Structure

```text
GUL-Jewells/
│
├── android/
├── assets/
│   └── Jewellery images and banners
│
├── ios/
├── lib/
│   ├── main.dart
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   ├── home_screen(3).dart
│   │
│   ├── product_details_screen.dart
│   ├── wishlist_screen.dart
│   ├── cart_screen.dart
│   ├── checkout_screen.dart
│   │
│   ├── my_orders_screen.dart
│   ├── order_details_screen.dart
│   │
│   ├── admin_dashboard_screen.dart
│   ├── admin_products_screen.dart
│   ├── admin_orders_screen.dart
│   ├── admin_customers_screen.dart
│   └── admin_wishlist_screen.dart
│
├── firebase.json
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## 🚀 Getting Started

Follow these steps to run the project locally.

### Prerequisites

Install the following tools:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Git
- Firebase account

### 1. Clone the Repository

```bash
git clone https://github.com/umarsaiyed001/GUL-Jewells.git
```

### 2. Navigate to the Project

```bash
cd GUL-Jewells
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

This project uses Firebase Authentication and

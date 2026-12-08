# Fake Shopping App

A Flutter project in development.

## Description

Welcome to the Fake Shopping App! This application is designed to make it easy to purchase a variety of products. With a friendly and intuitive interface, you can explore our catalog, select your favorite products, and place orders directly through the app.

## Features

- **Authentication**: Provides authentication through the project's own REST API, including login with email and password, logout, new user registration and automatic session renewal with refresh tokens.

- **Product Listing**: Display a responsive, paginated product catalog, fetched from the Flutter API Products Demo backend.

- **Product Search**: Integrates a real-time, keyword-based search functionality to help users quickly locate products.

- **Cart Management**: Enables adding and removing items from the shopping cart, with instant visual feedback on item quantities and subtotal calculations.

- **Credit Card Payment Formt**: Provides a credit card payment form with validation.

- **Bottom Navigation Bar**: A responsive navigation bar, enabling quick access to core sections like Home, Cart, and Profile..

- **Profile Drawer**: A simple customizable profile drawer with account details and logout.

- **Languagues**: Dynamic language switching support for English, French, and Portuguese.

## Technical informations

Fetch Datas from free Api: https://fakestoreapi.com,
REST API with JWT authentication,
Internationalizing,
Custom Wigets,
Layout,
State Management with Hook,
Cubit,
Navigation,
Test Units,

## Running against the API

Start the backend (`npm start` in Flutter_API_Products_Demo; it listens on port 3430), then run the app pointing at it:

```
flutter run --dart-define=API_BASE_URL=http://localhost:3430/apiDemo
```

`localhost` works on iOS simulator, macOS and desktop. On the Android emulator use `http://10.0.2.2:3430/apiDemo`; on a physical device use your machine's LAN IP. Plain HTTP is allowed only for Android debug builds and for local addresses on iOS.

API routes used by the app:

| Route | Use |
| --- | --- |
| `POST /auth/signin` | Login |
| `POST /auth/signup` | Create account (then signs in) |
| `POST /auth/refresh` | Renew the session when the access token expires |
| `GET /user/:id` | Signed-in user's profile (drawer) |
| `GET/POST /products`, `GET/PUT/DELETE /products/:id` | Products (create/update: admin or manager; delete: admin) |
| `GET/POST /users`, `PUT/DELETE /user/:id` | User management (`UsersRepository`; admin) |

Password recovery is not available in the API yet: the page shows an error.

## Pictures

<table>
  <tr>
    <td><img src="lib/src/core/assets/prints/login.png" alt="Login" width="300" height="300"/></td>
    <td><img src="lib/src/core/assets/prints/home.png" alt="Home"  width="150" height="300"/></td>
    <td><img src="lib/src/core/assets/prints/search.png" alt="Search"  width="150" height="300"/></td>
  </tr>
  <tr>
    <td><img src="lib/src/core/assets/prints/product_details.png" alt="Product Details"  width="300" height="300"/></td>
    <td><img src="lib/src/core/assets/prints/purchase.png" alt="Purchase"  width="150" height="300"/></td>
    <td><img  src="lib/src/core/assets/prints/form.png" alt="form"  width="150" height="300"/></td>
  </tr>
</table>

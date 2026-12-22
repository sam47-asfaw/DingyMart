# DingyMart

A shopping app built with Flutter and Firebase. Browse ten departments, search, keep a
wishlist, fill a cart and check out. It runs on phones and on the web.

| Home | Product | Cart | Order |
| --- | --- | --- | --- |
| ![Home](docs/home.png) | ![Product](docs/product.png) | ![Cart](docs/cart.png) | ![Order](docs/order.png) |

## Run the demo

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer.

```sh
cd dingy_mart
flutter pub get
flutter run -d chrome
```

This uses 30 made-up products and keeps everything on your device. Any email and password
sign you in, and no order is sent to anyone.

## Run it on Firebase

```sh
flutter run --dart-define=USE_FIREBASE=true
```

Only the Android app is registered in Firebase so far. For the web or iOS, run
`flutterfire configure`, which rewrites `lib/firebase_options.dart`.

The Firebase project needs:

- **Authentication** with the email and password provider turned on.
- **Firestore** with the rules in `dingy_mart/firestore.rules`.
- A `products` collection. Each document has these fields:

| Field | Type | Notes |
| --- | --- | --- |
| `name`, `description` | string | |
| `category` | string | `mobiles`, `electronics`, `bottomWear`, `footWear`, `innerWear`, `topWear`, `sportsWear`, `winterWear`, `accessories` or `home` |
| `price` | number | In dollars |
| `oldPrice` | number | Optional, shown crossed out when `isOnSale` is true |
| `quantity` | number | How many are in stock |
| `imgUrl` | string | An `https://` picture |
| `isOnSale`, `isTopRated`, `isRecommended` | boolean | Which rows on the home page show it |

Orders are saved in `users/{uid}/orders`. Payment is on delivery. The app never asks for card
details. Prices and stock are checked in the app only, so a real shop should confirm each order
on a server before shipping it.

## How the code is laid out

```
dingy_mart/lib
├── models/   products, orders, money
├── data/     the demo backend, the Firebase backend, saving on the device
├── state/    catalogue, cart, wishlist, orders, sign-in
└── ui/       screens and the widgets they share
```

## Test

```sh
cd dingy_mart
flutter analyze
flutter test
```

The Poppins font is bundled under the SIL Open Font License (`dingy_mart/assets/fonts/OFL.txt`).

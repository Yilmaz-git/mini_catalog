# Mini Catalog

A small product catalog app I made with Flutter for my mobile development course.

The app has three screens:

- Home page: product list in a grid, search bar, category filter and a banner
- Product detail: image, description, specs and an "Add to Cart" button
- Cart: list of added products with quantities, total price and a checkout button

The checkout is only a simulation, no real payment is made.

Product data comes from https://wantapi.com/products.php. If the app can't
reach the internet, it reads the data from a local JSON file
(`assets/data/products.json`) instead. I didn't use any extra packages.

## Flutter version

- Flutter 3.50.1
- Dart 3.14.0

## How to run

```bash
git clone https://github.com/Yilmaz-git/mini_catalog.git
cd mini_catalog
flutter pub get
flutter run
```

You need an Android emulator or a connected phone. Tests can be run with
`flutter test`.

## Screenshots

| Home | Detail | Cart |
|:---:|:---:|:---:|
| ![](screenshots/01_home.png) | ![](screenshots/02_product_detail.png) | ![](screenshots/03_cart.png) |

| Empty cart | Checkout | Filter |
|:---:|:---:|:---:|
| ![](screenshots/04_empty_cart.png) | ![](screenshots/05_order_placed.png) | ![](screenshots/06_filter.png) |

## Folder structure

```
lib/
  main.dart      app entry point and routes
  app/           theme and route names
  data/          loading products (API / local JSON)
  models/        Product model
  state/         cart
  screens/       home, detail and cart pages
  widgets/       product card, banner, cart icon etc.
assets/          images and products.json
test/            tests
```
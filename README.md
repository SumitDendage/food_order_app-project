# Food Order App (Flutter + BLoC)

A Flutter app that walks through one complete food-ordering flow — browse restaurants, pick dishes, manage the cart, check out and get an order confirmation — built to show clean **BLoC** state management, SOLID structure and unit-tested business logic.

<!-- live:start -->
[![Live demo](https://img.shields.io/badge/Live%20demo-sumitdendage--projects.netlify.app%2Ffood--order-00C7B7?style=for-the-badge&logo=netlify&logoColor=white)](https://sumitdendage-projects.netlify.app/food-order/)
[![CI](https://github.com/SumitDendage/food_order_app-project/actions/workflows/ci.yml/badge.svg)](https://github.com/SumitDendage/food_order_app-project/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Live demo: [sumitdendage-projects.netlify.app/food-order](https://sumitdendage-projects.netlify.app/food-order/)**

[![Screenshot of the live site](docs/screenshot.jpg)](https://sumitdendage-projects.netlify.app/food-order/)
<!-- live:end -->

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-555)
![BLoC](https://img.shields.io/badge/state-flutter__bloc-6A1B9A)

## The flow

```text
Restaurants ──select──> Menu + cart ──checkout──> Address & payment ──place order──> Confirmation
     ▲                                                                                   │
     └──────────────────────────────── reset order ─────────────────────────────────────┘
```

- Nearby restaurants load from a repository (mocked with simulated network latency).
- Add and remove items; line totals, item count and the order total update live.
- Checkout with an address and a payment option (mocked).
- Confirmation screen with simulated order tracking.
- Loading and error states are handled throughout (error screen with a retry button).
- Responsive: on wide screens (web/desktop) the phone layout is centred.

## Architecture

```text
lib/
├── main.dart                    # app setup, BlocProvider
├── bloc/                        # OrderBloc, events, state
├── models/                      # Restaurant, MenuItem, Order/OrderItem
├── repository/
│   ├── repository.dart          # Repository interface (dependency inversion)
│   └── mock_repository.dart     # in-memory data with simulated latency
├── screens/flow_screen.dart     # one screen that renders each step from state
└── widgets/simple_error_widget.dart
test/order_bloc_test.dart        # BLoC unit tests (bloc_test + mocktail)
web/                             # Flutter web shell (deployed to Netlify)
```

`OrderBloc` handles `LoadRestaurants`, `SelectRestaurant`, `AddItem`, `RemoveItem`, `StartCheckout`, `PlaceOrder` and `ResetOrder` and emits immutable `OrderState` snapshots; the domain models (`Restaurant`, `MenuItem`, `Order`) use Equatable value equality. The UI depends only on the `Repository` interface, so the mock can be swapped for a real API client without touching the BLoC or the screens.

## Run it

```bash
git clone https://github.com/SumitDendage/food_order_app-project.git
cd food_order_app-project
flutter create . --platforms android,ios   # optional: generate mobile platform folders
flutter pub get
flutter run -d chrome   # or an emulator / device
flutter test            # BLoC unit tests
flutter analyze
```

## Tests

`test/order_bloc_test.dart` covers the whole state machine with `bloc_test` and a `mocktail` repository:

- restaurants load (loading → loaded) and repository errors surface in state,
- adding / removing items keeps quantities and the total in sync,
- checkout with an empty cart fails early,
- placing an order moves to *confirmed* with the id returned by the repository.

## Deployment

The web build is hosted on Netlify (`netlify.toml` publishes `build/web`):

```bash
flutter build web --release --no-web-resources-cdn
netlify deploy --prod --dir build/web
```

`--no-web-resources-cdn` bundles CanvasKit with the app instead of loading it from Google's CDN. GitHub Actions (`.github/workflows/ci.yml`) runs `analyze`, `test` and a web build on every push and pull request.

## Author

**Sumit Dendage** · [GitHub](https://github.com/SumitDendage) · [LinkedIn](https://www.linkedin.com/in/sumit-dendage-636a50201) · [Medium](https://dendagesumitbalkrishna123.medium.com)

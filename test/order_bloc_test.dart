import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:food_order_app/bloc/order_bloc.dart';
import 'package:food_order_app/repository/repository.dart';
import 'package:food_order_app/models/restaurant.dart';
import 'package:food_order_app/models/menu_item.dart';
import 'package:food_order_app/models/order.dart';

class MockRepo extends Mock implements Repository {}

const burger = MenuItem(id: 'm1', name: 'Burger', description: '', price: 5.0);
const fries = MenuItem(id: 'm2', name: 'Fries', description: '', price: 2.5);
final restaurant = Restaurant(id: 'r1', name: 'R', description: 'D', menu: const [burger, fries]);

void main() {
  late MockRepo repo;

  setUpAll(() => registerFallbackValue(Order()));
  setUp(() => repo = MockRepo());

  test('initial state is empty', () {
    final bloc = OrderBloc(repository: repo);
    expect(bloc.state.restaurants, isEmpty);
    expect(bloc.state.order.items, isEmpty);
    expect(bloc.state.loadingRestaurants, isFalse);
  });

  blocTest<OrderBloc, OrderState>(
    'LoadRestaurants emits loading, then the restaurants',
    build: () {
      when(() => repo.fetchRestaurants()).thenAnswer((_) async => [restaurant]);
      return OrderBloc(repository: repo);
    },
    act: (b) => b.add(LoadRestaurants()),
    expect: () => [
      isA<OrderState>().having((s) => s.loadingRestaurants, 'loading', true),
      isA<OrderState>()
          .having((s) => s.loadingRestaurants, 'loading', false)
          .having((s) => s.restaurants, 'restaurants', [restaurant]),
    ],
    verify: (_) => verify(() => repo.fetchRestaurants()).called(1),
  );

  blocTest<OrderBloc, OrderState>(
    'LoadRestaurants surfaces repository errors',
    build: () {
      when(() => repo.fetchRestaurants()).thenThrow(Exception('offline'));
      return OrderBloc(repository: repo);
    },
    act: (b) => b.add(LoadRestaurants()),
    expect: () => [
      isA<OrderState>().having((s) => s.loadingRestaurants, 'loading', true),
      isA<OrderState>().having((s) => s.error, 'error', contains('offline')),
    ],
  );

  blocTest<OrderBloc, OrderState>(
    'AddItem / RemoveItem keep quantities and total in sync',
    build: () => OrderBloc(repository: repo),
    act: (b) => b
      ..add(SelectRestaurant(restaurant))
      ..add(AddItem(burger))
      ..add(AddItem(burger))
      ..add(AddItem(fries))
      ..add(RemoveItem(burger)),
    skip: 4,
    expect: () => [
      isA<OrderState>()
          .having((s) => s.order.items.length, 'lines', 2)
          .having((s) => s.order.items.first.qty, 'burger qty', 1)
          .having((s) => s.order.total, 'total', 7.5),
    ],
  );

  blocTest<OrderBloc, OrderState>(
    'checkout with an empty cart fails early',
    build: () => OrderBloc(repository: repo),
    act: (b) => b.add(StartCheckout(address: 'addr', paymentMethod: 'Card')),
    expect: () => [
      isA<OrderState>().having((s) => s.order.status, 'status', OrderStatus.failed),
    ],
  );

  blocTest<OrderBloc, OrderState>(
    'PlaceOrder confirms the order with the id from the repository',
    build: () {
      when(() => repo.placeOrder(any())).thenAnswer((_) async => 'ORDER-123');
      return OrderBloc(repository: repo);
    },
    seed: () => OrderState.initial().copyWith(
      order: Order(items: [OrderItem(item: burger, qty: 1)]),
    ),
    act: (b) => b.add(PlaceOrder(address: 'home', paymentMethod: 'Card')),
    expect: () => [
      isA<OrderState>().having((s) => s.placing, 'placing', true),
      isA<OrderState>()
          .having((s) => s.placing, 'placing', false)
          .having((s) => s.order.status, 'status', OrderStatus.confirmed)
          .having((s) => s.order.id, 'id', 'ORDER-123'),
    ],
    verify: (_) => verify(() => repo.placeOrder(any())).called(1),
  );
}

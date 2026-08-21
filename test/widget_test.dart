import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:foodplease/main.dart';

void main() {
  Future<void> useMobileViewport(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets('muestra la selección de rol de FoodPlease', (tester) async {
    await useMobileViewport(tester);
    await tester.pumpWidget(const FoodPleaseApp());

    expect(find.text('FoodPlease'), findsOneWidget);
    expect(find.text('Soy Cliente'), findsOneWidget);
    expect(find.text('Soy Repartidor'), findsOneWidget);
    expect(find.text('Modo demostración'), findsOneWidget);
  });

  testWidgets('permite ingresar al inicio de cliente', (tester) async {
    await useMobileViewport(tester);
    await tester.pumpWidget(const FoodPleaseApp());

    await tester.tap(find.text('Soy Cliente'));
    await tester.pumpAndSettle();

    expect(find.text('¿Qué quieres comer hoy?'), findsOneWidget);
    expect(find.text('Restaurantes populares'), findsOneWidget);
    expect(find.text('Urban Burger'), findsOneWidget);
  });

  testWidgets('completa el flujo principal del cliente', (tester) async {
    await useMobileViewport(tester);
    await tester.pumpWidget(const FoodPleaseApp());

    await tester.tap(find.text('Soy Cliente'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Urban Burger'));
    await tester.tap(find.text('Urban Burger'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-classic-burger')));
    await tester.pump();
    expect(find.text('Ver pedido (1)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('view-order-button')));
    await tester.pumpAndSettle();
    expect(find.text('Tu pedido'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirm-order-button')));
    await tester.pumpAndSettle();
    expect(find.text('Tu pedido está en camino'), findsOneWidget);
    expect(find.text('Seguimiento simulado'), findsOneWidget);
  });

  testWidgets('abre el historial y el seguimiento del cliente', (tester) async {
    await useMobileViewport(tester);
    await tester.pumpWidget(const FoodPleaseApp());

    await tester.tap(find.text('Soy Cliente'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pedidos'));
    await tester.pumpAndSettle();

    expect(find.text('Mis pedidos'), findsOneWidget);
    expect(find.text('Pedido #FP1024'), findsOneWidget);
    await tester.tap(find.text('Ver seguimiento'));
    await tester.pumpAndSettle();
    expect(find.text('Tu pedido está en camino'), findsOneWidget);
  });

  testWidgets('actualiza el pedido del repartidor hasta entregarlo', (
    tester,
  ) async {
    await useMobileViewport(tester);
    await tester.pumpWidget(const FoodPleaseApp());

    await tester.tap(find.text('Soy Repartidor'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Carlos 🛵'), findsOneWidget);

    await tester.tap(find.text('Ver pedido'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido retirado'), findsWidgets);

    await tester.tap(find.text('Iniciar entrega'));
    await tester.pump();
    expect(find.text('Confirmar entrega'), findsOneWidget);

    await tester.tap(find.text('Confirmar entrega'));
    await tester.pump();
    expect(find.text('Entrega completada'), findsOneWidget);
    expect(find.text('Pedido entregado correctamente'), findsOneWidget);
  });
}

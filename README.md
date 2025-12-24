# Flutter Shopping Cart MVVM

Desafio de carrinho de compras em Flutter seguindo MVVM com ChangeNotifier.

## Requisitos
- Flutter 3.x
- Dart 3.x

## Como rodar
```bash
flutter pub get
flutter run
```

## Como testar
```bash
flutter test
```

## Arquitetura
Clean Architecture + MVVM:

```
Presentation (screens/widgets/viewmodels/stores)
        |   ^
        v   |
Domain (entities, repositories, usecases)
        |   ^
        v   |
Data (datasources, DTOs, repositories impl)
```

### Pastas principais
- `lib/app`: rotas, escopos e injeção de dependências
- `lib/core`: Command/Result
- `lib/domain`: entidades, contratos e casos de uso
- `lib/data`: datasources, DTOs e repositorios
- `lib/presentation`: telas, widgets, viewmodels e stores

## Decisoes
- `CartStore` eh global e persistido em memoria via `InheritedNotifier`.
- Regra de negocio: maximo de 10 produtos diferentes no carrinho (usecases).
- `CartRemoteDataSource.removeItem` falha na primeira tentativa para simular erro.
- `CheckoutRemoteDataSource` e `CartRemoteDataSource` usam delay para simular latencia.
- Navegacao com rotas nomeadas.
- Injecao de dependencias com `get_it` via `lib/app/service_locator.dart`.

## Observacoes
- O frete e simulado com valor fixo de 12.0 no checkout.
- O resumo do pedido eh gerado antes de limpar o carrinho.

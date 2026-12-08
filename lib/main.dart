  import 'package:flutter/material.dart';
  import 'package:flutter_bloc/flutter_bloc.dart';
  import 'package:flutter_products_demo/src/core/config/app_config_cubit.dart';
import 'package:flutter_products_demo/src/core/config/app_config_state.dart';
  import 'package:flutter_products_demo/src/core/l10n/app_localizations.dart';
  import 'package:flutter_products_demo/src/core/factories/cubit_factories.dart';
  import 'package:flutter_products_demo/src/features/authentication/presentations/components/business_components/authentication_cubit.dart';
  import 'package:flutter_products_demo/src/features/authentication/presentations/user_interfaces/create_account_page_ui.dart';
  import 'package:flutter_products_demo/src/features/authentication/presentations/user_interfaces/login_page_ui.dart';
  import 'package:flutter_products_demo/src/features/authentication/presentations/user_interfaces/recover_password_page_ui.dart';
  import 'package:flutter_products_demo/src/features/products/domain/models/product_model.dart';
  import 'package:flutter_products_demo/src/features/products/presentations/user_interfaces/product_details_ui.dart';
  import 'package:flutter_products_demo/src/features/products/presentations/bussiness_components/products_cubit.dart';
  import 'package:flutter_products_demo/src/features/products/presentations/user_interfaces/products_pages_ui.dart';
  import 'package:go_router/go_router.dart';

  void main() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const MyApp());
  }

  const _publicLocations = {'/', '/createAccountPage', '/recoverPasswordPage'};

  final GoRouter _router = GoRouter(
    redirect: (BuildContext context, GoRouterState state) async {
      final isAuthenticated = await CubitFactories.storage.loadSession() != null;
      final location = state.matchedLocation;

      if (!isAuthenticated && !_publicLocations.contains(location)) return '/';
      if (isAuthenticated && location == '/') return '/productsPage';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) {
          return const LoginPageUi();
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'productDetails',
            builder: (BuildContext context, GoRouterState state) {
              final productModel = state.extra! as ProductModel;
              return ProductDetailsUI(
                productModel: productModel,
              );
            },
          ),
          GoRoute(
            path: 'productsPage',
            builder: (BuildContext context, GoRouterState state) {
              return ProductsPagesUI();
            },
          ),
          GoRoute(
            path: 'createAccountPage',
            builder: (BuildContext context, GoRouterState state) {
              return const CreateAccountPageUI();
            },
          ),
          GoRoute(
            path: 'recoverPasswordPage',
            builder: (BuildContext context, GoRouterState state) {
              return const RecoverPasswordPageUi();
            },
          ),
        ],
      ),
    ],
  );

  class MyApp extends StatelessWidget {
    const MyApp({super.key});
    @override
    Widget build(BuildContext context) {
      return MultiBlocProvider(
        providers: [
          BlocProvider<AppConfigCubit>(
            create: (context) => CubitFactories.appConfigCubit,
          ),
          BlocProvider<ProductsCubit>(
            create: (context) => CubitFactories.productsCubit,
          ),
          BlocProvider<AuthenticationCubit>(
            create: (context) => CubitFactories.authenticationCubit,
          ),
        ],
        child: BlocBuilder<AppConfigCubit, AppConfigState>(
          builder: (context, state) {
            return MaterialApp.router(
              title: 'Flutter Demo',
              debugShowCheckedModeBanner: false,
              locale: state.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
                useMaterial3: true,
              ),
              routerConfig: _router,
            );
          }
        ),
      );
    }
  }

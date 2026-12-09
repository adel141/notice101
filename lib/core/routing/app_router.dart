import 'package:go_router/go_router.dart';

GoRouter buildAppRouter({required GoRouterWidgetBuilder homeBuilder}) =>
    GoRouter(
      routes: <RouteBase>[GoRoute(path: '/', builder: homeBuilder)],
    );

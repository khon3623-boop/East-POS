import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sellappp/core/app_theme.dart';
import 'package:sellappp/providers/cart_provider.dart';
import 'package:sellappp/providers/category_provider.dart';
import 'package:sellappp/providers/product_provider.dart';
import 'package:sellappp/providers/sale_provider.dart';
import 'package:sellappp/screens/home/home_screen.dart';
import 'package:sellappp/screens/splash/splash_screen.dart';
import 'package:sellappp/services/ad_service.dart';
import 'package:sellappp/services/hive_service.dart';
import 'package:sellappp/services/pin_service.dart';
import 'package:sellappp/services/shop_service.dart';
import 'package:sellappp/services/printer_service.dart';
import 'package:sellappp/providers/theme_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ໂຫຼດ Hive database ແລະ Pre-load ໂຄສະນາ AdMob ພ້ອມກັນ
  // ເຮັດໃຫ້ໂຄສະນາໂຫຼດຕອນ Splash => ເຂົ້າໜ້າຫຼັກເຫັນໂຄສະນາທັນທີ
  await Future.wait([
    HiveService.init(),
    AdService.instance.init(),
  ]);

  final pinService = await PinService.init();
  final shopService = await ShopService.init();
  final printerService = await PrinterService.init();
  final themeProvider = await ThemeProvider.init();

  await SentryFlutter.init(
    (options) {
      options.dsn = 'https://62a7e1ee8921d5e9cce795dcdd57777a@o4511091696926720.ingest.us.sentry.io/4511091705577472';
      // Set tracesSampleRate to 1.0 to capture 100% of transactions for tracing.
      // We recommend adjusting this value in production.
      options.tracesSampleRate = 1.0;
      // The sampling rate for profiling is relative to tracesSampleRate
      // Setting to 1.0 will profile 100% of sampled transactions:
      options.profilesSampleRate = 1.0;
    },
    appRunner: () => runApp(SentryWidget(child: EasyPOSApp(
      pinService: pinService, 
      shopService: shopService, 
      printerService: printerService,
      themeProvider: themeProvider,
    ))),
  );
  // TODO: Remove this line after sending the first sample event to sentry.
  // await Sentry.captureException(Exception('This is a sample exception.'));
}

class EasyPOSApp extends StatelessWidget {
  final PinService pinService;
  final ShopService shopService;
  final PrinterService printerService;
  final ThemeProvider themeProvider;

  const EasyPOSApp({
    super.key, 
    required this.pinService, 
    required this.shopService, 
    required this.printerService,
    required this.themeProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PinService>.value(value: pinService),
        ChangeNotifierProvider<ShopService>.value(value: shopService),
        ChangeNotifierProvider<PrinterService>.value(value: printerService),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => SaleProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, child) {
          return MaterialApp(
            title: 'EasyPOS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme, // this rebuilds when theme changes colors
            initialRoute: '/',
            routes: {
              '/': (_) => const SplashScreen(),
              '/home': (_) => const HomeScreen(),
            },
          );
        },
      ),
    );
  }
}

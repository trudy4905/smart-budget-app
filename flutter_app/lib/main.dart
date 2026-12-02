import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:flutter_app/features/categories/view_models/category_view_model.dart';
import 'package:flutter_app/features/drawer/accounts/view_models/account_view_model.dart';
import 'package:flutter_app/features/home/add_transaction/view_models/transaction_view_model.dart';
import 'package:flutter_app/features/drawer/recurring/view_models/recurring_view_model.dart';
import 'package:flutter_app/features/drawer/dashboard/view_models/dashboard_view_model.dart';
import 'package:flutter_app/features/home/views/home_screen.dart';
import 'package:flutter_app/core/theme/app_theme.dart';
import 'package:flutter_app/core/providers/ui_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // 웹/모바일 첫 프레임에서 한글이 깨지지 않도록 NotoSansKR 주요 굵기를 미리 로드합니다.
  try {
    await GoogleFonts.pendingFonts([
      GoogleFonts.notoSansKr(fontWeight: FontWeight.w400),
      GoogleFonts.notoSansKr(fontWeight: FontWeight.w500),
      GoogleFonts.notoSansKr(fontWeight: FontWeight.w600),
      GoogleFonts.notoSansKr(fontWeight: FontWeight.w700),
    ]).timeout(const Duration(seconds: 4));
  } catch (_) {
    // 오프라인이거나 타임아웃 시 기본 폴백으로 앱 진입을 막지 않습니다.
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UiViewModel()..init()),
        ChangeNotifierProvider(create: (_) => AccountViewModel()..init()),
        ChangeNotifierProvider(create: (_) => TransactionViewModel()..init()),
        ChangeNotifierProvider(create: (_) => CategoryViewModel()..init()),
        ChangeNotifierProvider(
          create: (context) => RecurringViewModel(
            context.read<TransactionViewModel>(),
            context.read<AccountViewModel>(),
            context.read<UiViewModel>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => DashboardViewModel(
            context.read<AccountViewModel>(),
            context.read<TransactionViewModel>(),
            context.read<UiViewModel>(),
          ),
        ),
      ],
      child: const SmartBudgetApp(),
    ),
  );
}

// ============================================================
// APP ROOT
// ============================================================
class SmartBudgetApp extends StatelessWidget {
  const SmartBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Budget',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ko', 'KR'),
        Locale('en', 'US'),
      ],
      home: const HomeScreen(),
    );
  }
}

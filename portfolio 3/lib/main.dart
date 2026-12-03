import 'package:flutter/material.dart';
import 'core/config/env.dart';
import 'core/config/site_config.dart';
import 'core/theme/app_theme.dart';
import 'features/booking/data/manual_booking_repository.dart';
import 'features/booking/data/supabase_booking_repository.dart';
import 'features/booking/domain/booking.dart';
import 'features/portfolio/presentation/home_page.dart';
import 'features/portfolio/presentation/widgets/loader.dart';

void main() {
  final BookingRepository bookings = Env.hasBackend
      ? const SupabaseBookingRepository(Env.supabaseUrl, Env.supabaseAnonKey)
      : const ManualBookingRepository();
  runApp(PortfolioApp(bookings: bookings));
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key, required this.bookings});

  final BookingRepository bookings;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '${SiteConfig.name} — ${SiteConfig.role}',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: IntroLoader(child: HomePage(bookings: bookings)),
  );
}
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../../core/widgets/ui.dart';
import '../../booking/domain/booking.dart';
import '../../booking/presentation/booking_dialog.dart';
import 'widgets/about_section.dart';
import 'widgets/contact_section.dart';
import 'widgets/faq_section.dart';
import 'widgets/hero_section.dart';
import 'widgets/navbar.dart';
import 'widgets/process_section.dart';
import 'widgets/products_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.bookings});

  final BookingRepository bookings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _about = GlobalKey();
  final _work = GlobalKey();
  final _process = GlobalKey();
  // Only the navbar rebuilds when this changes, never the whole page.
  final _nav = ValueNotifier<NavStyle>((compact: false, dark: false));

  void _book() => showBookingDialog(context, widget.bookings);

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    var compact = _nav.value.compact;
    if (n.metrics.pixels < 120) {
      compact = false;
    } else if (n is UserScrollNotification) {
      if (n.direction == ScrollDirection.reverse) compact = true;
      if (n.direction == ScrollDirection.forward) compact = false;
    }
    _nav.value = (compact: compact, dark: _isOverWork());
    return false;
  }

  bool _isOverWork() {
    final box = _work.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    return top < 48 && top + box.size.height > 48;
  }

  void _goTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    _nav.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final links = {
      'About': () => _goTo(_about),
      'Work': () => _goTo(_work),
      'Process': () => _goTo(_process),
    };
    return Scaffold(
      body: Stack(
        children: [
          // A Column (not a lazy list) so every section can be jumped to.
          // RepaintBoundary keeps each section's repaints to itself.
          Positioned.fill(
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: Scrollbar(
                controller: _scroll,
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RepaintBoundary(
                        child: Framed(child: HeroSection(onBook: _book)),
                      ),
                      RepaintBoundary(child: AboutSection(key: _about)),
                      RepaintBoundary(child: ProductsSection(key: _work)),
                      RepaintBoundary(
                        child: ProcessSection(key: _process, onStart: _book),
                      ),
                      const RepaintBoundary(child: FaqSection()),
                      RepaintBoundary(child: ContactSection(onConnect: _book)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<NavStyle>(
              valueListenable: _nav,
              builder: (_, style, __) => NavBar(
                style: style,
                links: links,
                onStart: _book,
                onExpand: () => _nav.value = (compact: false, dark: style.dark),
                onHome: () => _scroll.animateTo(
                  0,
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeInOutCubic,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
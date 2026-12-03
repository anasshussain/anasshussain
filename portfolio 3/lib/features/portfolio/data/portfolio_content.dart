import '../domain/entities.dart';

abstract final class PortfolioContent {
  static const products = [
    Product(
      name: 'The Book Lounge',
      tagline: 'Discover, track and organise your books.',
      tech: ['Swift', 'SwiftUI', 'MVVM'],
      tags: ['iOS', 'Books'],
      facts: [
        Fact('Native', 'iOS app'),
        Fact('MVVM', 'Pattern'),
        Fact('Layered', 'Architecture'),
      ],
      accent: 0xFFF25C1F,
      logo: 'assets/products/logo_book_lounge.webp',
      screens: [
        'assets/products/book_lounge_1.webp',
        'assets/products/book_lounge_2.webp',
        'assets/products/book_lounge_3.webp',
      ],
      repoUrl: 'https://github.com/anasshussain/The-Book-Lounge',
      problem:
          'Readers need one calm place to find new books and keep track '
          'of the ones they care about.',
      solution:
          'A native iOS app that brings discovery and a personal '
          'library together, with data, domain and feature layers kept apart.',
      delivered: [
        'Onboarding and a home feed',
        'Discovery by category and search',
        'Book details, favourites and a personal library',
      ],
    ),
    Product(
      name: 'Furnish Living',
      tagline: 'A furniture e-commerce app.',
      tech: ['Flutter', 'Provider', 'go_router'],
      tags: ['iOS', 'Android', 'E-commerce'],
      facts: [
        Fact('6', 'Categories'),
        Fact('4', 'Product views'),
        Fact('Offline', 'Works without net'),
      ],
      accent: 0xFFC9955C,
      logo: 'assets/products/logo_furnish.webp',
      screens: [
        'assets/products/furnish_1.webp',
        'assets/products/furnish_2.webp',
      ],
      repoUrl: 'https://github.com/anasshussain/Furnish-Living',
      problem:
          'Shoppers want to browse furniture, compare colours and angles, '
          'and build a cart without friction.',
      solution:
          'A Flutter storefront with a clean light interface, a floating '
          'glass navigation bar and furniture illustrations drawn in code.',
      delivered: [
        'Categories, live search and sorting',
        'Product views with a colour picker',
        'Cart and favourites saved on the device',
      ],
    ),
    Product(
      name: 'T-Shirt Store',
      tagline: 'A bold dark storefront for fashion.',
      tags: ['iOS', 'E-commerce'],
      facts: [
        Fact('Dark', 'Interface'),
        Fact('Top Sales', 'Home'),
        Fact('Filters', 'Browse'),
      ],
      accent: 0xFFFFC20E,
      logo: 'assets/products/logo_tshirt.webp',
      screens: [
        'assets/products/tshirt_1.webp',
        'assets/products/tshirt_2.webp',
      ],
      problem:
          'Shoppers want to discover new collections and best sellers '
          'at a glance.',
      solution:
          'A dark, image-led storefront with a promo hero, a Top Sales '
          'grid, filter chips and favourites.',
      delivered: [
        'Promo hero with a Shop now action',
        'Top Sales grid with prices and favourites',
        'Sort and category filters',
      ],
    ),
    Product(
      name: 'Velora',
      tagline: 'A marketplace app.',
      accent: 0xFF6B4DF0,
      logo: 'assets/products/logo_velora.webp',
    ),
    Product(
      name: 'News App',
      tagline: 'Headlines by source and category.',
      tech: ['Flutter', 'REST API', 'NewsAPI'],
      tags: ['iOS', 'Android', 'News'],
      facts: [
        Fact('5', 'News sources'),
        Fact('Live', 'Headlines'),
        Fact('REST', 'API'),
      ],
      accent: 0xFF3D8BFF,
      logo: 'assets/products/logo_news.webp',
      mock: MockKind.news,
      repoUrl: 'https://github.com/anasshussain/News-App',
      problem:
          'Readers want headlines from several outlets without jumping '
          'between apps and websites.',
      solution:
          'A Flutter app that loads live headlines from NewsAPI, with a '
          'source switcher and category browsing.',
      delivered: [
        'Top headlines with a source menu',
        'Category browsing',
        'Splash screen, image caching and loading states',
      ],
    ),
    // Real Estate app: add here later.
    Product(),
  ];

  /// Screens shown in the hero phone (iOS native app first).
  static const heroScreens = [
    ('assets/products/book_lounge_2.webp', 'The Book Lounge home'),
    ('assets/products/furnish_2.webp', 'Furnish Living product page'),
    ('assets/products/tshirt_1.webp', 'T-Shirt Store home'),
    ('assets/products/book_lounge_3.webp', 'The Book Lounge discover'),
  ];

  static const steps = [
    ProcessStep(
      'Discover & Define',
      'I nail down your users, core features, and what "done" looks like — '
          'before a single line of code gets written.',
    ),
    ProcessStep(
      'Design & Prototype',
      'You see real screens before development starts. Flows get validated '
          'early so nothing gets built twice.',
    ),
    ProcessStep(
      'Build & Ship',
      'Clean, scalable code. Tested on real devices and deployed to the Play '
          'Store or App Store.',
    ),
  ];

  /// Check that every answer matches how you really work.
  static const faqs = [
    Faq(
      'How long does it take to build the app?',
      'It depends on scope. A focused first version usually takes a few weeks; '
          'larger products take longer. You get a clear timeline after the '
          'discovery call, before development starts.',
    ),
    Faq(
      'Can you start right away?',
      'That depends on my current workload. Tell me your preferred timeline on '
          'the call and I\'ll give you a realistic start date.',
    ),
    Faq(
      'Will I own the code?',
      'Yes. The source code is handed over to you when the project is complete '
          'and paid for.',
    ),
    Faq(
      'Do you provide support after launch?',
      'Yes. We can agree on bug fixes, updates and new features after your app '
          'goes live.',
    ),
    Faq(
      'What do you need to start working together?',
      'Your app idea, the main features you have in mind, and your goals. We '
          'shape the rest together on a short call.',
    ),
  ];
}
import "dart:convert";
import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_stripe/flutter_stripe.dart" hide Card;
import "package:google_sign_in/google_sign_in.dart";
import "package:http/http.dart" as http;
import "package:shared_preferences/shared_preferences.dart";
import "package:url_launcher/url_launcher.dart";

import "google_sign_in_button_stub.dart"
    if (dart.library.js_interop) "google_sign_in_button_web.dart";

void main() {
  runApp(const PongalPaanaiApp());
}

const Color cream = Color(0xFFFFF8EE);
const Color terracotta = Color(0xFFB64A24);
const Color deepBrown = Color(0xFF3B2118);
const Color turmeric = Color(0xFFF2B705);
const Color leafGreen = Color(0xFF2E7D4F);
const Color softGold = Color(0xFFE8C476);

enum AppLanguage { english, tamil, telugu }

String tr(AppLanguage language, String english, String tamil, String telugu) {
  switch (language) {
    case AppLanguage.tamil:
      return tamil;
    case AppLanguage.telugu:
      return telugu;
    case AppLanguage.english:
      return english;
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.tamilName,
    required this.teluguName,
    required this.description,
    required this.price,
    required this.badge,
    required this.icon,
    required this.colors,
    this.imagePath = "",
    this.imageUrl = "",
    this.stock = 999,
    this.active = true,
    this.category = "Pots",
    this.sortOrder = 0,
    this.isKitPot = false,
    this.isKitExtra = false,
  });

  final String id;
  final String name;
  final String tamilName;
  final String teluguName;
  final String description;
  final double price;
  final String badge;
  final IconData icon;
  final List<Color> colors;
  final String imagePath;
  final String imageUrl;
  final int stock;
  final bool active;
  final String category;
  final int sortOrder;
  final bool isKitPot;
  final bool isKitExtra;

  String localizedName(AppLanguage language) =>
      tr(language, name, tamilName, teluguName);
}

const List<Product> products = <Product>[
  Product(
    id: "clay-lid",
    name: "Natural Clay Paanai with Lid",
    tamilName: "மண் பானை + மூடி",
    teluguName: "మట్టి కుండ + మూత",
    description: "Unglazed terracotta with fitted clay lid. Serves 4-6.",
    price: 29.99,
    badge: "Best Seller",
    icon: Icons.soup_kitchen_outlined,
    colors: <Color>[Color(0xFFD96C3D), Color(0xFF8F3517)],
    imagePath: "assets/images/clay-paanai-lid.webp",
  ),
  Product(
    id: "clay-small",
    name: "Decorated Clay Paanai - 1.5L",
    tamilName: "அலங்கார பானை",
    teluguName: "అలంకరించిన మట్టి కుండ",
    description: "Hand-painted white kolam swirls. Serves 2-4.",
    price: 24.99,
    badge: "Hand-painted",
    icon: Icons.soup_kitchen_outlined,
    colors: <Color>[Color(0xFFC75B32), Color(0xFF6E2A15)],
    imagePath: "assets/images/decorated-clay-paanai.jpg",
  ),
  Product(
    id: "clay-large",
    name: "Hand-Painted Family Paanai - 5L",
    tamilName: "குடும்ப பானை",
    teluguName: "కుటుంబ మట్టి కుండ",
    description: "Wide handi shape with cream leaf band. Serves 6-10.",
    price: 39.99,
    badge: "Family Size",
    icon: Icons.kitchen_outlined,
    colors: <Color>[Color(0xFFB64A24), Color(0xFF6E2A15)],
    imagePath: "assets/images/family-clay-paanai.jpg",
  ),
  Product(
    id: "family-kit",
    name: "Family Pongal Kit - Complete Box",
    tamilName: "முழு பொங்கல் கிட்",
    teluguName: "పూర్తి పొంగల్ కిట్",
    description: "Clay paanai, ingredients, turmeric, kolam sticker and bilingual recipe card.",
    price: 49.99,
    badge: "Everything Included",
    icon: Icons.redeem_outlined,
    colors: <Color>[Color(0xFFF2B705), Color(0xFFB64A24)],
    imagePath: "assets/images/pongal-feast-kit.jpg",
  ),
  Product(
    id: "sankranti-kit",
    name: "Makara Sankranti Family Kit - Complete Box",
    tamilName: "மகர சங்கராந்தி கிட்",
    teluguName: "మకర సంక్రాంతి కిట్",
    description: "For Andhra Pradesh and Telangana families: clay pot, pongali ingredients, sesame and jaggery, turmeric, kumkum and muggu sticker.",
    price: 49.99,
    badge: "Sankranti Special",
    icon: Icons.celebration_outlined,
    colors: <Color>[Color(0xFF2E7D4F), Color(0xFFF2B705)],
    imagePath: "assets/images/pongal-feast-kit.jpg",
  ),
  Product(
    id: "bronze",
    name: "Vengala Paanai - Bronze 2.5L",
    tamilName: "வெண்கலப் பானை",
    teluguName: "కంచు కుండ",
    description: "Heavy heirloom bronze. Pre-order only. Serves 4-6.",
    price: 149.00,
    badge: "Pre-order Premium",
    icon: Icons.workspace_premium_outlined,
    colors: <Color>[Color(0xFFE8C476), Color(0xFF9A6A1F)],
    imagePath: "assets/images/bronze-vengala-paanai.jpg",
  ),
  Product(
    id: "uruli",
    name: "Bronze Uruli - Serving & Decor",
    tamilName: "வெண்கல உருளி",
    teluguName: "కంచు ఉర్లి",
    description: "Polished bronze serving bowl and festive decor.",
    price: 89.00,
    badge: "Premium",
    icon: Icons.local_florist_outlined,
    colors: <Color>[Color(0xFFD97706), Color(0xFF78350F)],
    imagePath: "assets/images/bronze-uruli.webp",
  ),
  Product(
    id: "diffuser",
    name: "Induction Diffuser Plate",
    tamilName: "இண்டக்ஷன் தட்டு",
    teluguName: "ఇండక్షన్ ప్లేట్",
    description: "Helps use a clay pot on an induction cooktop.",
    price: 19.99,
    badge: "Induction Fix",
    icon: Icons.radio_button_checked,
    colors: <Color>[Color(0xFF6B7280), Color(0xFF1F2937)],
    imagePath: "assets/images/induction-diffuser.jpg",
  ),
  Product(
    id: "ingredient-pack",
    name: "Sakkarai Pongal Ingredient Pack",
    tamilName: "பொங்கல் பொருட்கள்",
    teluguName: "పొంగలి పదార్థాలు",
    description: "Raw rice, jaggery, moong dal, ghee, cardamom, cashew and raisin.",
    price: 18.00,
    badge: "Add-on",
    icon: Icons.shopping_basket_outlined,
    colors: <Color>[Color(0xFF2E7D4F), Color(0xFF14532D)],
    imagePath: "assets/images/pongal-feast-kit.jpg",
  ),
  Product(
    id: "free-vilaku",
    name: "Free Vilaku - Clay Oil Lamp",
    tamilName: "இலவச விளக்கு",
    teluguName: "ఉచిత దీపం",
    description: "Free gift with any paid order. Limit 1 per order.",
    price: 0,
    badge: "FREE GIFT",
    icon: Icons.local_fire_department_outlined,
    colors: <Color>[Color(0xFFF2B705), Color(0xFFB64A24)],
    imagePath: "assets/images/free-vilaku.jpg",
    stock: 100,
    category: "Free Gifts",
    sortOrder: 90,
  ),
  Product(
    id: "free-camphor",
    name: "Free Camphor Pack",
    tamilName: "இலவச கற்பூரம்",
    teluguName: "ఉచిత కర్పూరం",
    description: "Free pooja camphor with any paid order. Limit 1 per order.",
    price: 0,
    badge: "FREE GIFT",
    icon: Icons.local_fire_department_outlined,
    colors: <Color>[Color(0xFFE8C476), Color(0xFF9A6A1F)],
    imagePath: "assets/images/free-camphor.jpg",
    stock: 100,
    category: "Free Gifts",
    sortOrder: 91,
  ),
  Product(
    id: "free-turmeric-kumkum",
    name: "Free Turmeric & Kumkum Pack",
    tamilName: "இலவச மஞ்சள் குங்குமம்",
    teluguName: "ఉచిత పసుపు కుంకుమ",
    description: "Free pooja pack with any paid order. Limit 1 per order.",
    price: 0,
    badge: "FREE GIFT",
    icon: Icons.spa_outlined,
    colors: <Color>[Color(0xFFF2B705), Color(0xFFB91C1C)],
    imagePath: "assets/images/free-turmeric-kumkum.jpg",
    stock: 100,
    category: "Free Gifts",
    sortOrder: 92,
  ),
];

const List<Product> kitExtras = <Product>[
  Product(
    id: "turmeric-kolam-set",
    name: "Turmeric, Kumkum & Kolam Set",
    tamilName: "மஞ்சள் குங்குமம் கோலம்",
    teluguName: "పసుపు కుంకుమ ముగ్గు",
    description: "Turmeric, kumkum and kolam sticker set.",
    price: 7.00,
    badge: "Kit extra",
    icon: Icons.celebration_outlined,
    colors: <Color>[Color(0xFFF2B705), Color(0xFFB64A24)],
    imagePath: "assets/images/pongal-feast-kit.jpg",
  ),
  Product(
    id: "decor-set",
    name: "Sugarcane Decor & Banana Leaf Mat",
    tamilName: "கரும்பு அலங்காரம்",
    teluguName: "చెరకు అలంకరణ",
    description: "Sugarcane-style decor and banana leaf mat.",
    price: 9.00,
    badge: "Kit extra",
    icon: Icons.eco_outlined,
    colors: <Color>[Color(0xFF2E7D4F), Color(0xFF14532D)],
    imagePath: "assets/images/pongal-feast-kit.jpg",
  ),
];

const List<Product> allProducts = <Product>[...products, ...kitExtras];

class PongalPaanaiApp extends StatelessWidget {
  const PongalPaanaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Pongal Paanai AU",
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: terracotta,
          primary: terracotta,
          secondary: leafGreen,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: deepBrown,
          elevation: 0,
          centerTitle: false,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: terracotta,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFF0DFC8)),
          ),
        ),
      ),
      home: const ShopShell(),
    );
  }
}

class ShopShell extends StatefulWidget {
  const ShopShell({super.key});

  @override
  State<ShopShell> createState() => _ShopShellState();
}

class _ShopShellState extends State<ShopShell> {
  int _tab = 0;
  List<Product> _catalog = allProducts;
  double _deliveryFee = 9.95;
  double _freeDeliveryThreshold = 79;
  String _announcement = "";

  List<Product> get _shopProducts => _catalog
      .where((Product product) => product.active && !product.isKitExtra)
      .toList();

  @override
  void initState() {
    super.initState();
    final String path = Uri.base.path;
    if (path.contains("shop")) {
      _tab = 1;
    } else if (path.contains("kit")) {
      _tab = 2;
    } else if (path.contains("cart")) {
      _tab = 3;
    } else if (path.contains("account")) {
      _tab = 4;
    }
    AuthService.userNotifier.addListener(_handleAuthChanged);
    unawaited(AuthService.initialize());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !kIsWeb) {
        return;
      }
      final String? checkout = Uri.base.queryParameters["checkout"];
      if (checkout == "success") {
        unawaited(
          _handleWebCheckoutSuccess(Uri.base.queryParameters["session_id"]),
        );
      } else if (checkout == "cancelled") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Checkout cancelled - your cart is still here")),
        );
      }
    });
  }

  void _handleAuthChanged() {
    if (mounted) {
      setState(() => _user = AuthService.userNotifier.value);
    }
  }

  @override
  void dispose() {
    AuthService.userNotifier.removeListener(_handleAuthChanged);
    super.dispose();
  }
  AppLanguage _language = AppLanguage.english;
  AppUser? _user;
  final Map<String, int> _cart = <String, int>{};

  int get _cartCount => _cart.values.fold(0, (sum, qty) => sum + qty);

  double get _subtotal {
    double total = 0;
    for (final Product product in _catalog) {
      total += product.price * (_cart[product.id] ?? 0);
    }
    return total;
  }

  void _addToCart(Product product) {
    if (product.price == 0 && (_cart[product.id] ?? 0) >= 1) {
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Free gift limit: 1 per order"),
          duration: Duration(milliseconds: 1000),
        ),
      );
      return;
    }
    if (product.stock <= (_cart[product.id] ?? 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sorry, this item is out of stock.")),
      );
      return;
    }
    setState(() {
      _cart[product.id] = (_cart[product.id] ?? 0) + 1;
    });
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text("${product.name} added to cart"),
        duration: const Duration(milliseconds: 1000),
        persist: false,
        action: SnackBarAction(
          label: "View cart",
          onPressed: () {
            messenger.hideCurrentSnackBar();
            setState(() => _tab = 3);
          },
        ),
      ),
    );
  }

  void _addItemsToCart(List<Product> items) {
    setState(() {
      for (final Product item in items) {
        _cart[item.id] = (_cart[item.id] ?? 0) + 1;
      }
      _tab = 3;
    });
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(
        content: Text("Kit added to cart"),
        duration: Duration(milliseconds: 1000),
      ),
    );
  }

  void _changeQty(Product product, int change) {
    final int current = _cart[product.id] ?? 0;
    if (change > 0 && product.price == 0 && current >= 1) {
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Free gift limit: 1 per order"),
          duration: Duration(milliseconds: 1000),
        ),
      );
      return;
    }
    setState(() {
      final int next = current + change;
      if (next <= 0) {
        _cart.remove(product.id);
      } else if (next <= product.stock) {
        _cart[product.id] = next;
      }
    });
  }

  void _reorder(Map<String, int> quantities) {
    setState(() {
      quantities.forEach((String id, int qty) {
        Product? product;
        for (final Product item in _catalog) {
          if (item.id == id) product = item;
        }
        if (product == null) return;
        final int wanted = product.price == 0 ? 1 : qty;
        final int next = (_cart[id] ?? 0) + wanted;
        _cart[id] = next > product.stock ? product.stock : next;
      });
      _tab = 3;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Items added to cart for reorder"),
        duration: Duration(milliseconds: 1200),
        persist: false,
      ),
    );
  }

  Future<void> _handleWebCheckoutSuccess(String? sessionId) async {
    setState(_cart.clear);
    if (sessionId == null || sessionId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment successful - Pongalo Pongal!")),
      );
      return;
    }
    try {
      final Map<String, dynamic> order =
          await PaymentService.fetchOrderDetails(sessionId);
      await OrderHistory.save(order);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text("Order confirmed - Pongalo Pongal!"),
            content: SingleChildScrollView(
              child: Text(orderSummaryText(order)),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _reorder(reorderQuantities(order));
                },
                child: const Text("Reorder"),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment successful - Pongalo Pongal!")),
      );
    }
  }

  String _t(String english, String tamil, String telugu) =>
      tr(_language, english, tamil, telugu);

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      HomePage(
        language: _language,
        products: _shopProducts,
        announcement: _announcement,
        onShop: () => setState(() => _tab = 1),
        onAdd: _addToCart,
      ),
      ShopPage(language: _language, products: _shopProducts, onAdd: _addToCart),
      KitPage(language: _language, products: _catalog, onAddKit: _addItemsToCart),
      CartPage(
        language: _language,
        cart: _cart,
        subtotal: _subtotal,
        onChangeQty: _changeQty,
        onShop: () => setState(() => _tab = 1),
        onPaymentSuccess: () => setState(_cart.clear),
        userEmail: _user?.email ?? "",
        catalog: _catalog,
        deliveryFee: _deliveryFee,
        freeDeliveryThreshold: _freeDeliveryThreshold,
      ),
      AccountPage(
        language: _language,
        user: _user,
        onUserChanged: (AppUser? user) => setState(() => _user = user),
        onReorder: _reorder,
      ),
    ];

    final bool isDesktop = MediaQuery.sizeOf(context).width >= 900;
    final List<NavigationDestination> destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home),
        label: _t("Home", "முகப்பு", "హోమ్"),
      ),
      NavigationDestination(
        icon: const Icon(Icons.storefront_outlined),
        selectedIcon: const Icon(Icons.storefront),
        label: _t("Shop", "கடை", "షాప్"),
      ),
      NavigationDestination(
        icon: const Icon(Icons.redeem_outlined),
        selectedIcon: const Icon(Icons.redeem),
        label: _t("Kit", "தொகுப்பு", "కిట్"),
      ),
      NavigationDestination(
        icon: const Icon(Icons.shopping_bag_outlined),
        selectedIcon: const Icon(Icons.shopping_bag),
        label: _t("Cart", "கூடை", "కార్ట్"),
      ),
      NavigationDestination(
        icon: const Icon(Icons.person_outline),
        selectedIcon: const Icon(Icons.person),
        label: _t("Account", "கணக்கு", "ఖాతా"),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              "Pongal Paanai AU",
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
            Text(
              _t("Thai Pongal & Makara Sankranti, delivered in Australia", "பொங்கலோ பொங்கல்", "మకర సంక్రాంతి శుభాకాంక్షలు"),
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
        actions: <Widget>[
          PopupMenuButton<AppLanguage>(
            tooltip: "Language / மொழி / భాష",
            initialValue: _language,
            onSelected: (AppLanguage value) => setState(() => _language = value),
            itemBuilder: (BuildContext context) => const <PopupMenuEntry<AppLanguage>>[
              PopupMenuItem<AppLanguage>(value: AppLanguage.english, child: Text("English")),
              PopupMenuItem<AppLanguage>(value: AppLanguage.tamil, child: Text("தமிழ்")),
              PopupMenuItem<AppLanguage>(value: AppLanguage.telugu, child: Text("తెలుగు")),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                tr(_language, "EN", "தமிழ்", "తెలుగు"),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _tab = 4),
            icon: _user?.photoUrl == null
                ? const Icon(Icons.account_circle_outlined)
                : CircleAvatar(
                    radius: 15,
                    backgroundImage: NetworkImage(_user!.photoUrl!),
                  ),
          ),
          IconButton(
            onPressed: () => setState(() => _tab = 3),
            icon: Badge(
              isLabelVisible: _cartCount > 0,
              label: Text("$_cartCount"),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ],
      ),
      body: Row(
        children: <Widget>[
          if (isDesktop)
            NavigationRail(
              selectedIndex: _tab,
              onDestinationSelected: (int index) => setState(() => _tab = index),
              labelType: NavigationRailLabelType.all,
              destinations: destinations
                  .map(
                    (NavigationDestination destination) =>
                        NavigationRailDestination(
                      icon: destination.icon,
                      selectedIcon: destination.selectedIcon,
                      label: Text(destination.label),
                    ),
                  )
                  .toList(),
            ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: pages[_tab],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (int index) => setState(() => _tab = index),
              destinations: destinations,
            ),
    );
  }
}



class AppUser {
  const AppUser({
    required this.provider,
    required this.name,
    required this.email,
    this.photoUrl,
    this.idToken,
  });

  final String provider;
  final String name;
  final String email;
  final String? photoUrl;
  final String? idToken;
}

class AuthService {
  static final ValueNotifier<AppUser?> userNotifier =
      ValueNotifier<AppUser?>(null);
  static Future<void>? _googleInitialization;

  static Future<void> initialize() => _initializeGoogle();

  static Future<void> _initializeGoogle() {
    // Cache the Future itself, not only a success flag. If the first call
    // fails because Google is not configured yet, tapping again must not
    // call initialize() a second time in the same app run.
    return _googleInitialization ??= _doInitializeGoogle();
  }

  static Future<void> _doInitializeGoogle() async {
    const String serverClientId =
        String.fromEnvironment("GOOGLE_SERVER_CLIENT_ID");
    const String webClientId = String.fromEnvironment("GOOGLE_WEB_CLIENT_ID");
    const String iosClientId = String.fromEnvironment("GOOGLE_IOS_CLIENT_ID");
    final String effectiveWebClientId =
        webClientId.isNotEmpty ? webClientId : serverClientId;

    if (kIsWeb && effectiveWebClientId.isEmpty) {
      // Google sign-in is optional for guest browsing/checkout. Do not call
      // the web plugin without a client ID, because it asserts in debug.
      return;
    }

    try {
      await GoogleSignIn.instance.initialize(
        clientId: kIsWeb
            ? (effectiveWebClientId.isEmpty ? null : effectiveWebClientId)
            : (iosClientId.isEmpty ? null : iosClientId),
        serverClientId: serverClientId.isEmpty ? null : serverClientId,
      );
      GoogleSignIn.instance.authenticationEvents.listen(
        (GoogleSignInAuthenticationEvent event) {
          if (event is GoogleSignInAuthenticationEventSignIn) {
            userNotifier.value = _appUser(event.user);
          } else if (event is GoogleSignInAuthenticationEventSignOut) {
            userNotifier.value = null;
          }
        },
        onError: (Object _) {
          // Guest browsing and checkout remain available if Google is not
          // configured for this platform yet.
        },
      );
      unawaited(
        GoogleSignIn.instance.attemptLightweightAuthentication() ??
            Future<GoogleSignInAccount?>.value(null),
      );
    } on StateError catch (error) {
      // Hot restart can leave the plugin initialized while Dart statics are
      // reset. In that case the existing initialization is the correct one.
      if (!error.message.contains("already been called")) {
        return;
      }
    } catch (_) {
      // Keep guest browsing and checkout available if Google sign-in is not
      // configured yet on this platform.
      return;
    }
  }

  static AppUser _appUser(GoogleSignInAccount account) {
    return AppUser(
      provider: "Google",
      name: account.displayName ?? "Google user",
      email: account.email,
      photoUrl: account.photoUrl,
      idToken: account.authentication.idToken,
    );
  }

  static Future<AppUser> signInWithGoogle() async {
    await _initializeGoogle();
    if (kIsWeb || !GoogleSignIn.instance.supportsAuthenticate()) {
      throw Exception(
        "Use the Google button shown on this page to sign in on web.",
      );
    }
    final GoogleSignInAccount account =
        await GoogleSignIn.instance.authenticate();
    final AppUser user = _appUser(account);
    userNotifier.value = user;
    return user;
  }

  static Future<void> signOut() async {
    try {
      if (_googleInitialization != null) {
        await _googleInitialization;
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {
      // Ignore sign-out errors and clear the local account state.
    }
    userNotifier.value = null;
  }
}


class OrderHistory {
  static const String _key = "pongal_order_history";

  static Future<List<Map<String, dynamic>>> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = prefs.getString(_key) ?? "[]";
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((dynamic e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  static Future<void> save(Map<String, dynamic> order) async {
    final List<Map<String, dynamic>> orders = await load();
    orders.removeWhere(
      (Map<String, dynamic> o) => o["id"] == order["id"],
    );
    orders.insert(0, order);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(orders.take(50).toList()));
  }
}

String orderSummaryText(Map<String, dynamic> order) {
  final int totalCents = (order["totalCents"] as num?)?.toInt() ?? 0;
  final List<String> lines = <String>[
    "Order: ${order["id"]}",
    if ((order["customerName"] ?? "").toString().isNotEmpty)
      "Name: ${order["customerName"]}",
    if ((order["email"] ?? "").toString().isNotEmpty)
      "Email: ${order["email"]}",
    if ((order["phone"] ?? "").toString().isNotEmpty)
      "Phone: ${order["phone"]}",
    if ((order["address"] ?? "").toString().isNotEmpty)
      "Deliver to: ${order["address"]}",
    "Items: ${order["itemsText"] ?? ""}",
    "Total paid: ${order["currency"] ?? "AUD"} \$${(totalCents / 100).toStringAsFixed(2)}",
    "",
    "A receipt email is sent by Stripe to your email address.",
  ];
  return lines.join("\n");
}

Map<String, int> reorderQuantities(Map<String, dynamic> order) {
  final Map<String, int> result = <String, int>{};
  final dynamic items = order["items"];
  if (items is List) {
    for (final dynamic raw in items) {
      final Map<String, dynamic> item = Map<String, dynamic>.from(raw as Map);
      result[item["id"] as String] = (item["quantity"] as num).toInt();
    }
  }
  final dynamic itemIds = order["itemIds"];
  if (itemIds is Map) {
    itemIds.forEach((dynamic id, dynamic qty) {
      result[id as String] = (qty as num).toInt();
    });
  }
  return result;
}

class PaymentService {
  static String get _baseUrl {
    const String configured = String.fromEnvironment("STRIPE_API_BASE_URL");
    if (configured.isNotEmpty) {
      return configured;
    }
    if (kIsWeb) {
      // Same-origin Vercel API in production.
      return "/api";
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return "http://10.0.2.2:4243";
    }
    return "http://localhost:4243";
  }

  static Future<List<dynamic>> fetchOrders(String token) async {
    final http.Response response = await http.get(
      Uri.parse("$_baseUrl/orders"),
      headers: <String, String>{"Authorization": "Bearer $token"},
    );
    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(data["error"] ?? "Could not load orders");
    }
    return data["orders"] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> fetchOrderDetails(String sessionId) async {
    final http.Response response = await http.get(
      Uri.parse("$_baseUrl/order-details?session_id=$sessionId"),
    );
    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(data["error"] ?? "Could not load order details");
    }
    return Map<String, dynamic>.from(data["order"] as Map);
  }

  static Future<Map<String, dynamic>> fetchMyOrders(String idToken) async {
    final http.Response response = await http.get(
      Uri.parse("$_baseUrl/my-orders"),
      headers: <String, String>{"Authorization": "Bearer $idToken"},
    );
    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(data["error"] ?? "Could not load your orders");
    }
    return data;
  }

  static Future<bool> pay({
    required Map<String, int> cart,
    required String email,
  }) async {
    final List<Map<String, Object>> items = cart.entries
        .map(
          (MapEntry<String, int> entry) => <String, Object>{
            "id": entry.key,
            "quantity": entry.value,
          },
        )
        .toList();

    if (kIsWeb) {
      final http.Response checkoutResponse = await http
          .post(
            Uri.parse("$_baseUrl/create-checkout-session"),
            headers: <String, String>{"Content-Type": "application/json"},
            body: jsonEncode(<String, Object>{
              "items": items,
              "email": email.trim(),
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (checkoutResponse.statusCode != 200) {
        throw Exception("Could not start Stripe Checkout. Please try again.");
      }
      final Map<String, dynamic> checkoutData =
          jsonDecode(checkoutResponse.body) as Map<String, dynamic>;
      final String checkoutUrl = checkoutData["url"] as String? ?? "";
      if (checkoutUrl.isEmpty) {
        throw Exception("Stripe did not return a checkout URL.");
      }
      final bool launched = await launchUrl(
        Uri.parse(checkoutUrl),
        webOnlyWindowName: "_self",
      );
      if (!launched) {
        throw Exception("Could not open Stripe Checkout.");
      }
      return false;
    }

    final http.Response configResponse = await http
        .get(Uri.parse("$_baseUrl/config"))
        .timeout(const Duration(seconds: 15));
    if (configResponse.statusCode != 200) {
      throw Exception("Payment server is not ready. Check the server and try again.");
    }

    final Map<String, dynamic> config =
        jsonDecode(configResponse.body) as Map<String, dynamic>;
    final String publishableKey = config["publishableKey"] as String? ?? "";
    if (publishableKey.isEmpty) {
      throw Exception("Stripe publishable key is missing on the server.");
    }

    Stripe.publishableKey = publishableKey;
    const String applePayMerchantId = String.fromEnvironment(
      "APPLE_PAY_MERCHANT_ID",
      defaultValue: "merchant.au.com.pongalpaanai.app",
    );
    Stripe.merchantIdentifier = applePayMerchantId;
    await Stripe.instance.applySettings();

    final http.Response response = await http
        .post(
          Uri.parse("$_baseUrl/create-payment-sheet"),
          headers: <String, String>{"Content-Type": "application/json"},
          body: jsonEncode(<String, Object>{
            "items": items,
            "email": email.trim(),
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception("Could not start payment. Please try again.");
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    final String clientSecret = data["paymentIntent"] as String? ?? "";
    if (clientSecret.isEmpty) {
      throw Exception("Stripe did not return a payment secret.");
    }

    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: "Pongal Paanai AU",
        style: ThemeMode.light,
        applePay: const PaymentSheetApplePay(
          merchantCountryCode: "AU",
        ),
        googlePay: PaymentSheetGooglePay(
          merchantCountryCode: "AU",
          currencyCode: "AUD",
          testEnv: publishableKey.startsWith("pk_test_"),
        ),
        billingDetails: email.trim().isEmpty
            ? null
            : BillingDetails(email: email.trim()),
      ),
    );

    await Stripe.instance.presentPaymentSheet();
    return true;
  }
}

class FestivalCountdown extends StatefulWidget {
  const FestivalCountdown({super.key, required this.language});

  final AppLanguage language;

  @override
  State<FestivalCountdown> createState() => _FestivalCountdownState();
}

class _FestivalCountdownState extends State<FestivalCountdown> {
  Timer? _timer;
  late Duration _remaining;

  static final DateTime _festival = DateTime(2027, 1, 15);

  @override
  void initState() {
    super.initState();
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(_update);
      }
    });
  }

  void _update() {
    final Duration diff = _festival.difference(DateTime.now());
    _remaining = diff.isNegative ? Duration.zero : diff;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int days = _remaining.inDays;
    final int hours = _remaining.inHours.remainder(24);
    final int minutes = _remaining.inMinutes.remainder(60);
    final int seconds = _remaining.inSeconds.remainder(60);
    final List<List<String>> units = <List<String>>[
      <String>["$days", tr(widget.language, "Days", "நாட்கள்", "రోజులు")],
      <String>["$hours", tr(widget.language, "Hours", "மணி", "గంటలు")],
      <String>["$minutes", tr(widget.language, "Mins", "நிமிடம்", "నిమిషాలు")],
      <String>["$seconds", tr(widget.language, "Secs", "விநாடி", "సెకన్లు")],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          tr(
            widget.language,
            "Festival countdown - order early for delivery",
            "பண்டிகைக்கு இன்னும் - முன்கூட்டியே ஆர்டர் செய்யுங்கள்",
            "పండుగ కౌంట్‌డౌన్ - ముందే ఆర్డర్ చేయండి",
          ),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Row(
          children: units
              .map(
                (List<String> unit) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          unit[0].padLeft(2, "0"),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          unit[1],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _HeroTradition extends StatelessWidget {
  const _HeroTradition({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(
            text,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: 12, height: 1.3),
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.language,
    required this.products,
    required this.announcement,
    required this.onShop,
    required this.onAdd,
  });

  final AppLanguage language;
  final List<Product> products;
  final String announcement;
  final VoidCallback onShop;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context) {
    final DateTime pongal = DateTime(2027, 1, 15);
    final int days = pongal.difference(DateTime.now()).inDays;

    return ListView(
      key: const ValueKey<String>("home"),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        if (announcement.trim().isNotEmpty) ...<Widget>[
          Card(
            color: const Color(0xFFFFF1D6),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.campaign_outlined, color: terracotta),
                  const SizedBox(width: 12),
                  Expanded(child: Text(announcement, style: const TextStyle(fontWeight: FontWeight.w700))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: Image.asset(
                  "assets/images/clay-paanai-lid.webp",
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        const Color(0xFF2A150D).withValues(alpha: 0.88),
                        const Color(0xFF7A2E14).withValues(alpha: 0.68),
                        const Color(0xFFF2B705).withValues(alpha: 0.18),
                      ],
                      stops: const <double>[0, 0.58, 1],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool desktop = constraints.maxWidth >= 900;
                    final Widget mainPanel = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                          ),
                          child: Text(
                            tr(language, "Thai Pongal & Makara Sankranti • 15 Jan 2027", "தைப் பொங்கல் • 15 ஜனவரி 2027", "మకర సంక్రాంతి • 15 జనవరి 2027"),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          tr(language, "Pongal & Sankranti pots,\nbeautifully delivered.", "பொங்கல் பானை\nஆஸ்திரேலியாவில்", "సంక్రాంతి కుండలు\nఆస్ట్రేలియాలో"),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                            shadows: <Shadow>[Shadow(color: Colors.black45, blurRadius: 12, offset: Offset(0, 2))],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          days > 0
                              ? "$days days to Thai Pongal and Makara Sankranti. Order early for delivery before the festival."
                              : "Pongalo Pongal! Happy Makara Sankranti! Celebrate the harvest with family.",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FestivalCountdown(language: language),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: onShop,
                          icon: const Icon(Icons.arrow_forward),
                          label: Text(tr(language, "Shop festival pots", "இப்போது வாங்க", "ఇప్పుడే కొనండి")),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: deepBrown,
                          ),
                        ),
                      ],
                    );
                    final Widget sidePanel = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            _HeroChip(icon: Icons.local_shipping_outlined, label: "Australia-wide delivery"),
                            _HeroChip(icon: Icons.verified_outlined, label: "Breakage promise"),
                            _HeroChip(icon: Icons.translate, label: "Tamil + Telugu"),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (desktop) ...<Widget>[
                          const _HeroTradition(
                            icon: Icons.soup_kitchen_outlined,
                            title: "Thai Pongal",
                            text: "தைப் பொங்கல் - Tamil harvest celebration",
                          ),
                          const SizedBox(height: 10),
                          const _HeroTradition(
                            icon: Icons.celebration_outlined,
                            title: "Makara Sankranti",
                            text: "మకర సంక్రాంతి - Andhra Pradesh & Telangana",
                          ),
                        ] else
                          const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: _HeroTradition(
                                  icon: Icons.soup_kitchen_outlined,
                                  title: "Thai Pongal",
                                  text: "தைப் பொங்கல் - Tamil harvest celebration",
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: _HeroTradition(
                                  icon: Icons.celebration_outlined,
                                  title: "Makara Sankranti",
                                  text: "మకర సంక్రాంతి - Andhra Pradesh & Telangana",
                                ),
                              ),
                            ],
                          ),
                      ],
                    );
                    if (!desktop) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          mainPanel,
                          const SizedBox(height: 16),
                          sidePanel,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: mainPanel),
                        const SizedBox(width: 28),
                        SizedBox(width: 330, child: sidePanel),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionTitle(
          title: tr(language, "Festival favourites", "சிறப்பு தேர்வுகள்", "పండుగ ప్రత్యేకాలు"),
          subtitle: "Sample prototype prices in AUD",
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 365,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length < 4 ? products.length : 4,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int index) {
              return SizedBox(
                width: 245,
                child: ProductCard(product: products[index], language: language, onAdd: onAdd),
              );
            },
          ),
        ),
        const SizedBox(height: 28),
        const CooktopGuide(),
        const SizedBox(height: 20),
        const PostcodeChecker(),
        const SizedBox(height: 28),
        const SectionTitle(
          title: "Questions, answered",
          subtitle: "Pongal, Sankranti, ordering, breakage and cooktops",
        ),
        const SizedBox(height: 14),
        const FaqSection(),
      ],
    );
  }
}

class FaqSection extends StatelessWidget {
  const FaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    const List<List<String>> faqs = <List<String>>[
      <String>[
        "When should I order for Pongal 2027?",
        "Thai Pongal is Friday, 15 January 2027. Order regional delivery by 8 January and Melbourne metro by 12 January.",
      ],
      <String>[
        "Do you cater for Makara Sankranti families?",
        "Yes. Alongside Thai Pongal for Tamil families, we offer a Makara Sankranti Family Kit for Andhra Pradesh, Telangana and other Sankranti communities. In Australia, both festivals are observed on Friday, 15 January 2027.",
      ],
      <String>[
        "What if my clay pot arrives broken?",
        "Take a photo within 48 hours of delivery and contact us for a replacement or refund for that pot.",
      ],
      <String>[
        "Can I use the clay pot every week?",
        "Yes, for sambar, rasam, rice and curries on gas or electric. Keep it seasoned and dry it fully before storing.",
      ],
      <String>[
        "Do you help in Tamil and Telugu?",
        "Use the language menu for English, தமிழ் and తెలుగు labels. Product cards show Tamil and Telugu names, and the kit recipe card is planned in English, Tamil and Telugu.",
      ],
    ];
    return Column(
      children: faqs
          .map(
            (List<String> faq) => Card(
              child: ExpansionTile(
                title: Text(faq[0], style: const TextStyle(fontWeight: FontWeight.w800)),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(faq[1]),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class TrustCard extends StatelessWidget {
  const TrustCard({super.key, required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: terracotta),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 4),
            Text(text, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: deepBrown)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.language,
    required this.onAdd,
  });

  final Product product;
  final AppLanguage language;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool compact = constraints.maxWidth < 230 || constraints.maxHeight < 350;
        final double imageHeight = compact ? 118 : 150;
        final double padding = compact ? 12 : 16;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                height: imageHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: product.colors),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (product.imageUrl.isNotEmpty)
                      Image.network(product.imageUrl, fit: BoxFit.cover)
                    else if (product.imagePath.isNotEmpty)
                      Image.asset(product.imagePath, fit: BoxFit.cover)
                    else
                      Center(
                        child: Icon(product.icon, color: Colors.white, size: 58),
                      ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          product.badge,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        product.localizedName(language),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 15 : 17,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "${product.tamilName}  •  ${product.teluguName}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: terracotta, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        product.description,
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.black54, height: 1.25),
                      ),
                      const Spacer(),
                      Row(
                        children: <Widget>[
                          Text(
                            product.price == 0
                                ? tr(language, "FREE", "இலவசம்", "ఉచితం")
                                : "A\$${product.price.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: product.price == 0 ? leafGreen : terracotta,
                            ),
                          ),
                          const Spacer(),
                          Flexible(
                            child: Text(
                              product.stock <= 0
                                  ? tr(language, "Out of stock", "இருப்பு இல்லை", "స్టాక్ లేదు")
                                  : product.stock <= 5
                                      ? tr(language, "Only ${product.stock} left", "${product.stock} மட்டும்", "${product.stock} మాత్రమే")
                                      : tr(language, "In stock", "இருப்பு உள்ளது", "స్టాక్ ఉంది"),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: product.stock <= 0 ? Colors.red : leafGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: FilledButton.icon(
                          onPressed: product.stock > 0 ? () => onAdd(product) : null,
                          icon: const Icon(Icons.add_shopping_cart, size: 19),
                          label: Text(
                            product.stock > 0
                                ? product.price == 0
                                    ? tr(language, "Add Free Gift", "இலவச பரிசைச் சேர்", "ఉచిత బహుమతి చేర్చు")
                                    : tr(language, "Add to Cart", "கூடையில் சேர்", "కార్ట్‌లో చేర్చు")
                                : tr(language, "Out of Stock", "இருப்பு இல்லை", "స్టాక్ లేదు"),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ShopPage extends StatelessWidget {
  const ShopPage({
    super.key,
    required this.language,
    required this.products,
    required this.onAdd,
  });

  final AppLanguage language;
  final List<Product> products;
  final ValueChanged<Product> onAdd;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey<String>("shop"),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        SectionTitle(
          title: tr(language, "Shop Pongal & Sankranti", "பொங்கல் கடை", "సంక్రాంతి షాప్"),
          subtitle: "Clay, bronze, kits, festive essentials and free gifts",
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int columns = constraints.maxWidth >= 1050
                ? 4
                : constraints.maxWidth >= 760
                    ? 3
                    : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: columns >= 3 ? 0.72 : 0.52,
              ),
              itemBuilder: (BuildContext context, int index) {
                return ProductCard(product: products[index], language: language, onAdd: onAdd);
              },
            );
          },
        ),
      ],
    );
  }
}

class KitPage extends StatefulWidget {
  const KitPage({
    super.key,
    required this.language,
    required this.products,
    required this.onAddKit,
  });

  final AppLanguage language;
  final List<Product> products;
  final ValueChanged<List<Product>> onAddKit;

  @override
  State<KitPage> createState() => _KitPageState();
}

class _KitPageState extends State<KitPage> {
  String _selectedPotId = "clay-small";
  final Set<String> _selectedExtraIds = <String>{
    "ingredient-pack",
    "turmeric-kolam-set",
  };

  List<Product> get _potOptions => widget.products
      .where(
        (Product product) =>
            product.active &&
            (product.isKitPot ||
                <String>{"clay-small", "clay-large", "bronze"}
                    .contains(product.id)),
      )
      .toList();

  List<Product> get _extraOptions => widget.products
      .where(
        (Product product) =>
            product.active &&
            (product.isKitExtra ||
                <String>{
                  "ingredient-pack",
                  "turmeric-kolam-set",
                  "decor-set",
                  "diffuser",
                }.contains(product.id)),
      )
      .toList();

  Product get _selectedPot => _potOptions.firstWhere(
        (Product product) => product.id == _selectedPotId,
        orElse: () => _potOptions.first,
      );

  List<Product> get _selectedItems => <Product>[
        _selectedPot,
        ..._extraOptions.where(
          (Product product) => _selectedExtraIds.contains(product.id),
        ),
      ];

  double get _total => _selectedItems.fold(
        0,
        (double total, Product product) => total + product.price,
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey<String>("kit"),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        SectionTitle(
          title: tr(widget.language, "Build your festival kit", "உங்கள் தொகுப்பை உருவாக்குங்கள்", "మీ పండుగ కిట్ తయారుచేయండి"),
          subtitle: "Choose a pot, then add the same essentials as the website.",
        ),
        const SizedBox(height: 18),
        const Text("1 - Choose your pot", style: TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        RadioGroup<String>(
          groupValue: _selectedPotId,
          onChanged: (String? value) {
            if (value != null) {
              setState(() => _selectedPotId = value);
            }
          },
          child: Column(
            children: _potOptions.map((Product product) {
              return Card(
                child: RadioListTile<String>(
                  value: product.id,
                  activeColor: terracotta,
                  selected: product.id == _selectedPotId,
                  title: Text(product.localizedName(widget.language), style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(product.description),
                  secondary: Text(
                    "A\$${product.price.toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),
        const Text("2 - Add the essentials", style: TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        ..._extraOptions.map((Product product) {
          final bool selected = _selectedExtraIds.contains(product.id);
          return Card(
            child: CheckboxListTile(
              value: selected,
              activeColor: leafGreen,
              title: Text(product.localizedName(widget.language), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text("Add A\$${product.price.toStringAsFixed(2)}"),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    _selectedExtraIds.add(product.id);
                  } else {
                    _selectedExtraIds.remove(product.id);
                  }
                });
              },
            ),
          );
        }),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: deepBrown,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text("Your kit total", style: TextStyle(color: Colors.white70)),
                  Text(
                    "A\$${_total.toStringAsFixed(2)}",
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => widget.onAddKit(_selectedItems),
                style: FilledButton.styleFrom(backgroundColor: turmeric, foregroundColor: deepBrown),
                child: const Text("Add kit"),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          "Each selected kit item appears separately in the cart, matching the website.",
          style: TextStyle(color: Colors.black54),
        ),
      ],
    );
  }
}

class CartPage extends StatefulWidget {
  const CartPage({
    super.key,
    required this.language,
    required this.cart,
    required this.subtotal,
    required this.onChangeQty,
    required this.onShop,
    required this.onPaymentSuccess,
    required this.userEmail,
    required this.catalog,
    required this.deliveryFee,
    required this.freeDeliveryThreshold,
  });

  final AppLanguage language;
  final Map<String, int> cart;
  final double subtotal;
  final void Function(Product product, int change) onChangeQty;
  final VoidCallback onShop;
  final VoidCallback onPaymentSuccess;
  final String userEmail;
  final List<Product> catalog;
  final double deliveryFee;
  final double freeDeliveryThreshold;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late final TextEditingController _emailController;
  bool _paying = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.userEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _checkout() async {
    if (_paying) {
      return;
    }
    setState(() => _paying = true);
    final Map<String, int> cartSnapshot = Map<String, int>.from(widget.cart);
    try {
      final bool completed = await PaymentService.pay(
        cart: cartSnapshot,
        email: _emailController.text,
      );
      if (!mounted || !completed) {
        return;
      }
      final List<Product> ordered = widget.catalog
          .where((Product item) => (cartSnapshot[item.id] ?? 0) > 0)
          .toList();
      final double delivery = widget.subtotal == 0 ||
              widget.subtotal >= widget.freeDeliveryThreshold
          ? 0
          : widget.deliveryFee;
      final Map<String, dynamic> order = <String, dynamic>{
        "id": "mobile-${DateTime.now().millisecondsSinceEpoch}",
        "created": DateTime.now().millisecondsSinceEpoch ~/ 1000,
        "customerName": "",
        "email": _emailController.text,
        "phone": "",
        "address": "",
        "itemsText": ordered
            .map((Product item) => "${item.name} x ${cartSnapshot[item.id]}")
            .join(", "),
        "itemIds": cartSnapshot,
        "totalCents": ((widget.subtotal + delivery) * 100).round(),
        "currency": "AUD",
      };
      await OrderHistory.save(order);
      widget.onPaymentSuccess();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Order confirmed - Pongalo Pongal!"),
            content: SingleChildScrollView(
              child: Text(orderSummaryText(order)),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } on StripeException catch (error) {
      if (!mounted) {
        return;
      }
      final String message = error.error.localizedMessage ??
          error.error.message ??
          "Payment was cancelled or could not be completed.";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Payment unavailable. Start the payment server, then try again. $error",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _paying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLanguage language = widget.language;
    final Map<String, int> cart = widget.cart;
    final double subtotal = widget.subtotal;
    final void Function(Product product, int change) onChangeQty =
        widget.onChangeQty;
    final VoidCallback onShop = widget.onShop;
    final double delivery = subtotal == 0 || subtotal >= widget.freeDeliveryThreshold ? 0 : widget.deliveryFee;
    final double total = subtotal + delivery;
    final List<Product> items = widget.catalog.where((Product p) => (cart[p.id] ?? 0) > 0).toList();
    final bool hasPaidItem = items.any((Product p) => p.price > 0);

    return ListView(
      key: const ValueKey<String>("cart"),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        SectionTitle(
          title: tr(language, "Your cart", "உங்கள் கூடை", "మీ కార్ట్"),
          subtitle: "Free delivery on orders over A\$${widget.freeDeliveryThreshold.toStringAsFixed(0)}",
        ),
        const SizedBox(height: 18),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: <Widget>[
                  const Icon(Icons.shopping_bag_outlined, size: 54, color: terracotta),
                  const SizedBox(height: 14),
                  const Text("Your cart is empty", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  const Text("Add a Pongal pot or family kit to begin.", textAlign: TextAlign.center),
                  const SizedBox(height: 18),
                  FilledButton(onPressed: onShop, child: const Text("Shop now")),
                ],
              ),
            ),
          )
        else ...<Widget>[
          ...items.map((Product product) {
            final int qty = cart[product.id] ?? 0;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: product.colors.first.withValues(alpha: 0.16),
                      child: Icon(product.icon, color: product.colors.last),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(product.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                          Text(
                            product.price == 0 ? "FREE gift" : "A\$${product.price.toStringAsFixed(2)} each",
                            style: TextStyle(
                              color: product.price == 0 ? leafGreen : Colors.black54,
                              fontWeight: product.price == 0 ? FontWeight.w800 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => onChangeQty(product, -1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text("$qty", style: const TextStyle(fontWeight: FontWeight.w900)),
                    IconButton(
                      onPressed: () => onChangeQty(product, 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  PriceRow(label: "Subtotal", value: subtotal),
                  PriceRow(label: "Delivery", value: delivery),
                  const Divider(height: 28),
                  PriceRow(label: "Total", value: total, bold: true),
                  if (!hasPaidItem) ...<Widget>[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        "Free gifts are included with a paid order. Please add a pot, kit or paid item to checkout.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const <String>[AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: "Email for receipt (optional)",
                      hintText: "you@example.com",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _paying || !hasPaidItem ? null : _checkout,
                      icon: _paying
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.lock_outline),
                      label: Text(
                        _paying
                            ? "Opening secure payment..."
                            : hasPaidItem
                                ? "Pay A\$${total.toStringAsFixed(2)} securely"
                                : "Add a paid item to checkout",
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Card, Apple Pay and Google Pay are handled by Stripe. Card details never touch this app or your server.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        const PostcodeChecker(),
      ],
    );
  }
}

class PriceRow extends StatelessWidget {
  const PriceRow({super.key, required this.label, required this.value, this.bold = false});

  final String label;
  final double value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = TextStyle(
      fontSize: bold ? 19 : 15,
      fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
      color: bold ? deepBrown : Colors.black87,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Text(label, style: style),
          const Spacer(),
          Text(value == 0 ? "FREE" : "A\$${value.toStringAsFixed(2)}", style: style),
        ],
      ),
    );
  }
}

class CooktopGuide extends StatelessWidget {
  const CooktopGuide({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFFF3D6),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.warning_amber_rounded, color: terracotta),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Check your cooktop",
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              "Clay pots suit gas and many electric cooktops. They do not work directly on induction, so add a diffuser plate or choose bronze for induction homes.",
              style: TextStyle(height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

class PostcodeChecker extends StatefulWidget {
  const PostcodeChecker({super.key});

  @override
  State<PostcodeChecker> createState() => _PostcodeCheckerState();
}

class _PostcodeCheckerState extends State<PostcodeChecker> {
  final TextEditingController _controller = TextEditingController();
  String? _message;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    final String postcode = _controller.text.trim();
    setState(() {
      if (!RegExp(r"^\d{4}$").hasMatch(postcode)) {
        _message = "Please enter a 4-digit Australian postcode.";
      } else if (postcode.startsWith("3")) {
        _message = "Melbourne / Victoria ($postcode): 2-3 business days, A\$9.95 standard delivery, free at A\$79+. Order by 12 Jan for Pongal.";
      } else if (postcode.startsWith("2") || postcode.startsWith("4") || postcode.startsWith("5")) {
        _message = "Postcode $postcode: 3-5 business days, A\$9.95 standard delivery, free at A\$79+. Order by 10 Jan for Pongal.";
      } else {
        _message = "Postcode $postcode: 5-7 business days, A\$9.95 standard delivery, free at A\$79+. Order by 8 Jan for Pongal.";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              "Delivery postcode",
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            const Text("Check delivery before Thai Pongal."),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    decoration: const InputDecoration(
                      hintText: "e.g. 3000",
                      counterText: "",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(onPressed: _check, child: const Text("Check")),
              ],
            ),
            if (_message != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(_message!, style: const TextStyle(color: leafGreen, fontWeight: FontWeight.w700)),
            ],
          ],
        ),
      ),
    );
  }
}

class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.language,
    required this.user,
    required this.onUserChanged,
    required this.onReorder,
  });

  final AppLanguage language;
  final AppUser? user;
  final ValueChanged<AppUser?> onUserChanged;
  final ValueChanged<Map<String, int>> onReorder;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  String? _busyProvider;

  Future<void> _signIn() async {
    if (_busyProvider != null) {
      return;
    }
    setState(() => _busyProvider = "Google");
    try {
      final AppUser user = await AuthService.signInWithGoogle();
      if (!mounted) {
        return;
      }
      widget.onUserChanged(user);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Welcome, ${user.name}")),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Google sign-in is not ready yet. Check the app setup in AUTH_SETUP.md, then try again. $error",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busyProvider = null);
      }
    }
  }

  Future<void> _signOut() async {
    setState(() => _busyProvider = "Sign out");
    await AuthService.signOut();
    if (!mounted) {
      return;
    }
    widget.onUserChanged(null);
    setState(() => _busyProvider = null);
  }

  @override
  Widget build(BuildContext context) {
    final AppUser? user = widget.user;

    return ListView(
      key: const ValueKey<String>("account"),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        SectionTitle(
          title: tr(widget.language, "Your account", "உங்கள் கணக்கு", "మీ ఖాతా"),
          subtitle: "Sign in for faster checkout and order updates.",
        ),
        const SizedBox(height: 20),
        if (user != null) ...<Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: <Widget>[
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: const Color(0xFFFFE8D6),
                    backgroundImage:
                        user.photoUrl == null ? null : NetworkImage(user.photoUrl!),
                    child: user.photoUrl == null
                        ? const Icon(Icons.person, size: 42, color: terracotta)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
                  ),
                  if (user.email.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(user.email, style: const TextStyle(color: Colors.black54)),
                  ],
                  const SizedBox(height: 12),
                  Chip(
                    avatar: const Icon(Icons.verified, size: 18),
                    label: Text("Signed in with ${user.provider}"),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: _busyProvider == null ? _signOut : null,
                    icon: const Icon(Icons.logout),
                    label: const Text("Sign out"),
                  ),
                ],
              ),
            ),
          ),
        ] else ...<Widget>[
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: <Color>[deepBrown, terracotta],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.celebration_outlined, color: turmeric, size: 38),
                SizedBox(height: 16),
                Text(
                  "Welcome to Pongal Paanai AU",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Use Google. We only ask for your name, email and profile photo.",
                  style: TextStyle(color: Colors.white70, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (kIsWeb &&
              const String.fromEnvironment("GOOGLE_WEB_CLIENT_ID").isEmpty &&
              const String.fromEnvironment("GOOGLE_SERVER_CLIENT_ID").isEmpty)
            const Text(
              "Google sign-in will appear here after the Google Web Client ID is configured. You can continue as a guest.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            )
          else if (kIsWeb)
            Center(child: googleSignInButton())
          else
            SocialSignInButton(
              label: "Continue with Google",
              mark: "G",
              markColor: const Color(0xFF4285F4),
              busy: _busyProvider == "Google",
              onPressed: _busyProvider == null ? _signIn : null,
            ),
          const SizedBox(height: 16),
          const Text(
            "You can still browse and check out as a guest. Signing in only helps us pre-fill your receipt email and show your orders later.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, height: 1.4),
          ),
        ],
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    MyOrdersPage(user: widget.user, onReorder: widget.onReorder),
              ),
            );
          },
          icon: const Icon(Icons.history),
          label: const Text("My orders"),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const SellerOrdersPage(),
              ),
            );
          },
          icon: const Icon(Icons.receipt_long_outlined),
          label: const Text("Seller orders"),
        ),
      ],
    );
  }
}


class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key, required this.user, required this.onReorder});

  final AppUser? user;
  final ValueChanged<Map<String, int>> onReorder;

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  late final Future<Map<String, dynamic>>? _future =
      (widget.user?.idToken == null)
          ? null
          : PaymentService.fetchMyOrders(widget.user!.idToken!);

  @override
  Widget build(BuildContext context) {
    final AppUser? user = widget.user;
    return Scaffold(
      appBar: AppBar(title: const Text("My orders")),
      body: user == null || user.idToken == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  "Sign in with Google on the Account tab first. Your orders belong to your account email, so you will see every order placed with that email on any device.",
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : FutureBuilder<Map<String, dynamic>>(
              future: _future,
              builder: (BuildContext context,
                  AsyncSnapshot<Map<String, dynamic>> snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        "Could not load orders for ${user.email}. Sign out and sign in again, then retry. ${snapshot.error}",
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final bool isAdmin = snapshot.data!["isAdmin"] == true;
                final List<dynamic> orders =
                    snapshot.data!["orders"] as List<dynamic>;
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: <Widget>[
                    Text(
                      isAdmin
                          ? "Admin account: ${user.email} - showing all customer orders"
                          : "Orders for ${user.email}",
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    if (orders.isEmpty)
                      const Text(
                        "No paid orders for this account yet. Orders appear here when checkout email matches your Google account email.",
                      ),
                    for (final dynamic raw in orders) ...<Widget>[
                      Builder(
                        builder: (BuildContext context) {
                          final Map<String, dynamic> order =
                              Map<String, dynamic>.from(raw as Map);
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(orderSummaryText(order)),
                                  const SizedBox(height: 12),
                                  FilledButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      widget.onReorder(
                                        reorderQuantities(order),
                                      );
                                    },
                                    icon: const Icon(Icons.replay),
                                    label: const Text("Reorder"),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

class SellerOrdersPage extends StatefulWidget {
  const SellerOrdersPage({super.key});

  @override
  State<SellerOrdersPage> createState() => _SellerOrdersPageState();
}

class _SellerOrdersPageState extends State<SellerOrdersPage> {
  final TextEditingController _tokenController = TextEditingController();
  List<dynamic>? _orders;
  String? _error;
  bool _loading = false;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<dynamic> orders =
          await PaymentService.fetchOrders(_tokenController.text.trim());
      if (!mounted) return;
      setState(() => _orders = orders);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = "$error");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Seller orders")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          const Text(
            "Enter your seller token (the ADMIN_TOKEN set in Vercel) to see paid orders: who ordered, items, delivery address and total.",
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _tokenController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: "Seller token",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _loading ? null : _load,
            child: Text(_loading ? "Loading..." : "Show orders"),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 14),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          if (_orders != null) ...<Widget>[
            const SizedBox(height: 20),
            if (_orders!.isEmpty) const Text("No paid orders yet."),
            for (final dynamic raw in _orders!) ...<Widget>[
              Builder(
                builder: (BuildContext context) {
                  final Map<String, dynamic> o =
                      Map<String, dynamic>.from(raw as Map);
                  final DateTime when = DateTime.fromMillisecondsSinceEpoch(
                    (o["created"] as int) * 1000,
                  );
                  final String total =
                      "${o["currency"]} \$${((o["totalCents"] as int) / 100).toStringAsFixed(2)}";
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "$total (${o["source"]})",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text("When: $when"),
                          Text("Customer: ${o["customerName"]}"),
                          Text("Email: ${o["email"]}"),
                          Text("Phone: ${o["phone"]}"),
                          Text("Deliver to: ${o["address"]}"),
                          Text("Items: ${o["items"]}"),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton({
    super.key,
    required this.label,
    required this.mark,
    required this.markColor,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final String mark;
  final Color markColor;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: deepBrown,
          side: const BorderSide(color: Color(0xFFE5D5BE)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (busy)
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Text(
                mark,
                style: TextStyle(
                  color: markColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
            const SizedBox(width: 14),
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

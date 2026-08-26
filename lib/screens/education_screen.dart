import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../constants/whatsapp_constants.dart';

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ── Static education data ──────────────────────────────────────────
  static const List<Map<String, dynamic>> _segregationArticles = [
    {
      'title': 'Why Waste Segregation Matters',
      'category': 'segregation',
      'content':
          'Proper waste segregation at source is the first and most critical step in effective waste management. '
          'When waste is separated into wet, dry, and hazardous categories before collection, it dramatically '
          'reduces landfill burden and makes recycling far more efficient. Studies show that cities with strong '
          'source-segregation programs divert up to 80% of waste from landfills.',
      'items': ['Wet Waste', 'Dry Waste', 'Hazardous', 'E-Waste', 'Biomedical'],
    },
    {
      'title': 'Colour-Coded Bin Guide',
      'category': 'segregation',
      'content':
          'Green bins are for biodegradable / wet waste such as food scraps, fruit peels, and garden clippings. '
          'Blue bins are for dry recyclables like paper, cardboard, glass, and metals. '
          'Red or black bins are designated for reject / non-recyclable waste like sanitary products and soiled packaging. '
          'Always rinse containers before placing them in the dry bin to avoid contamination.',
      'items': ['🟢 Green – Wet', '🔵 Blue – Dry', '🔴 Red – Reject'],
    },
    {
      'title': 'Common Mistakes to Avoid',
      'category': 'segregation',
      'content':
          'Mixing wet and dry waste is the most common mistake and it contaminates entire batches of recyclables. '
          'Never put batteries, paint cans, or electronic items in regular bins — these require special disposal. '
          'Avoid using coloured plastic bags as liners; use newspaper or compostable bags instead. '
          'Tetra-packs look like cardboard but contain plastic and aluminium layers — they go in dry waste, not wet.',
      'items': ['No mixing', 'No batteries in bins', 'Use compostable bags', 'Rinse containers'],
    },
    {
      'title': 'How Segregation Helps the Economy',
      'category': 'segregation',
      'content':
          'The informal recycling sector employs millions of waste pickers who rely on clean, segregated materials. '
          'Properly sorted recyclables fetch higher market prices, directly improving livelihoods. '
          'Municipalities save significant collection and processing costs when residents segregate at source. '
          'Clean recyclables also attract investment in local recycling infrastructure.',
      'items': ['Waste pickers', 'Market value', 'Cost savings', 'Job creation'],
    },
  ];

  static const List<Map<String, dynamic>> _compostingArticles = [
    {
      'title': 'Getting Started with Home Composting',
      'category': 'composting',
      'content':
          'Home composting converts kitchen scraps and garden waste into nutrient-rich humus in 6–8 weeks. '
          'You need a well-ventilated bin or a simple pit in your garden. Layer green materials (nitrogen-rich food scraps) '
          'with brown materials (carbon-rich dry leaves, cardboard) in roughly a 1:2 ratio. '
          'Turn the pile every week and keep it moist like a wrung-out sponge.',
      'items': ['Fruit peels', 'Vegetable scraps', 'Dry leaves', 'Eggshells', 'Coffee grounds'],
    },
    {
      'title': 'Vermicomposting with Earthworms',
      'category': 'composting',
      'content':
          'Vermicomposting uses red wiggler worms to break down organic matter faster than traditional methods. '
          'A small bin under the kitchen sink can process up to 1 kg of food waste per day. '
          'Worm castings (vermicompost) are 5–8× richer in nutrients than regular compost. '
          'Avoid adding citrus, onions, garlic, and dairy products as they harm the worms.',
      'items': ['Red wigglers', 'Worm castings', 'Indoor-friendly', 'Nutrient-dense'],
    },
    {
      'title': 'Troubleshooting Your Compost',
      'category': 'composting',
      'content':
          'Bad smell? Your pile is too wet or has too many greens — add dry leaves, shredded newspaper, or sawdust. '
          'Not decomposing? The pile may be too dry or too small. Add water and ensure the pile is at least 3×3 feet. '
          'Attracting flies? Cover fresh food scraps with a layer of browns. Avoid adding meat, fish, or cooked food. '
          'White fungal growth is normal and indicates healthy aerobic decomposition.',
      'items': ['Balance greens & browns', 'Aerate weekly', 'Monitor moisture', 'Cover food scraps'],
    },
    {
      'title': 'Community Composting Programs',
      'category': 'composting',
      'content':
          'Community composting hubs allow apartment residents and neighbourhoods without gardens to compost collectively. '
          'Many cities now provide subsidised compost bins and free training workshops. '
          'The finished compost can be used in community gardens, parks, or distributed back to participants. '
          'Starting a composting program in your housing society can reduce waste sent to landfills by up to 60%.',
      'items': ['Shared bins', 'Workshops', 'Community gardens', '60% landfill reduction'],
    },
  ];

  static const List<Map<String, dynamic>> _recyclingArticles = [
    {
      'title': 'Understanding Recycling Symbols',
      'category': 'recycling',
      'content':
          'The resin identification codes (♳ to ♹) indicate what type of plastic an item is made of. '
          'PET (1) and HDPE (2) are the most commonly recycled plastics. '
          'PS (6) and Other (7) are rarely accepted by curbside programs. '
          'The triangular arrow symbol does NOT mean the item is recyclable — it only identifies the plastic type.',
      'items': ['♳ PET', '♴ HDPE', '♵ PVC', '♶ LDPE', '♷ PP', '♸ PS', '♹ Other'],
    },
    {
      'title': 'E-Waste: The Growing Challenge',
      'category': 'recycling',
      'content':
          'Electronic waste is the fastest-growing waste stream globally, with over 50 million tonnes generated annually. '
          'Phones, laptops, and tablets contain valuable metals like gold, silver, and palladium that can be recovered. '
          'Improper e-waste disposal leaches lead, mercury, and cadmium into soil and groundwater. '
          'Always drop off e-waste at certified collection centres or manufacturer take-back programs.',
      'items': ['Smartphones', 'Laptops', 'Batteries', 'Cables', 'Appliances'],
    },
    {
      'title': 'Paper & Cardboard Best Practices',
      'category': 'recycling',
      'content':
          'Paper can be recycled 5–7 times before fibres become too short. '
          'Flatten cardboard boxes to save space in collection bins. '
          'Remove tape, staples, and plastic windows from envelopes before recycling. '
          'Wet or greasy paper (like pizza boxes) cannot be recycled — compost them instead. '
          'Shredded paper is harder to recycle; place it in a clear bag before adding to the bin.',
      'items': ['Newspaper', 'Cardboard', 'Office paper', 'Magazines'],
    },
    {
      'title': 'The Circular Economy Vision',
      'category': 'recycling',
      'content':
          'A circular economy designs out waste by keeping materials in use for as long as possible. '
          'Unlike the traditional "take-make-dispose" model, circularity emphasises repair, refurbishment, and remanufacturing. '
          'Companies adopting circular principles see up to 25% cost savings on raw materials. '
          'As consumers, choosing products with recyclable packaging and supporting refill stations drives the transition.',
      'items': ['Reduce', 'Reuse', 'Repair', 'Recycle', 'Refurbish'],
    },
  ];

  // ── Nearby recyclers / scrap collectors ─────────────────────────────
  static const List<Map<String, dynamic>> _nearbyRecyclers = [
    {
      'name': 'Raju Scrap Wala',
      'distance': '0.8 km',
      'rating': 4.6,
      'reviews': 128,
      'phone': '+919820961696', // 'phone': '+919876543210',
      'hours': '8 AM – 7 PM',
      'accepts': ['Newspaper', 'Cardboard', 'Iron', 'Plastic Bottles', 'Old Books'],
      'avatar': '♻️',
      'description': 'Doorstep pickup for all dry scrap. Weighs on digital scale. Pays via UPI.',
    },
    {
      'name': 'GreenKart Recyclers',
      'distance': '1.2 km',
      'rating': 4.8,
      'reviews': 312,
      'phone': '+919820961696', // 'phone': '+919812345678',
      'hours': '9 AM – 8 PM',
      'accepts': ['Old Clothes', 'Shoes', 'Bags', 'Bedsheets', 'Curtains'],
      'avatar': '👕',
      'description': 'Specialises in textile recycling. Donates reusable clothes to NGOs. Free pickup above 5 kg.',
    },
    {
      'name': 'Kabadi Uncle – Sharma Ji',
      'distance': '1.5 km',
      'rating': 4.3,
      'reviews': 87,
      'phone': '+919820961696', // 'phone': '+919998887766',
      'hours': '7 AM – 6 PM',
      'accepts': ['Newspaper', 'Bottles', 'Aluminium', 'Copper Wire', 'Brass'],
      'avatar': '📦',
      'description': 'Old-school kabadiwala with 20+ years experience. Best rates for metals and copper.',
    },
    {
      'name': 'E-Cycle Hub',
      'distance': '2.1 km',
      'rating': 4.7,
      'reviews': 204,
      'phone': '+919820961696', // 'phone': '+919123456789',
      'hours': '10 AM – 7 PM',
      'accepts': ['Phones', 'Laptops', 'Chargers', 'Batteries', 'TVs', 'Printers'],
      'avatar': '🔌',
      'description': 'Certified e-waste recycler. Provides data-wipe certificate for devices. Scheduled free pickup.',
    },
    {
      'name': 'ScrapUncle',
      'distance': '2.8 km',
      'rating': 4.5,
      'reviews': 540,
      'phone': '+919820961696', // 'phone': '+919876501234',
      'hours': '8 AM – 9 PM',
      'accepts': ['Paper', 'Plastic', 'Metal', 'Clothes', 'Appliances', 'Cartons'],
      'avatar': '🚛',
      'description': 'App-based scrap pickup. Real-time pricing. Pays on the spot via UPI or cash.',
    },
    {
      'name': 'Purana Kapda Center',
      'distance': '3.0 km',
      'rating': 4.1,
      'reviews': 65,
      'phone': '+919820961696', // 'phone': '+919988776655',
      'hours': '9 AM – 6 PM',
      'accepts': ['Old Clothes', 'Blankets', 'Towels', 'Jeans', 'Sarees'],
      'avatar': '👗',
      'description': 'Buys used clothing by weight. Good condition items resold; rest sent for fibre recycling.',
    },
    {
      'name': 'Metal King Traders',
      'distance': '3.5 km',
      'rating': 4.4,
      'reviews': 156,
      'phone': '+919820961696', // 'phone': '+919871234567',
      'hours': '8 AM – 5 PM',
      'accepts': ['Iron', 'Steel', 'Aluminium', 'Copper', 'Brass', 'Lead'],
      'avatar': '⚙️',
      'description': 'Industrial & household metal scrap. Offers pickup truck for heavy loads. Same-day payment.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Education Hub",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppTheme.primaryBlue,
          labelColor: AppTheme.primaryBlue,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: "Segregation"),
            Tab(text: "Composting"),
            Tab(text: "Recycling"),
            Tab(text: "Nearby Recyclers"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryTab(_segregationArticles),
          _buildCategoryTab(_compostingArticles),
          _buildCategoryTab(_recyclingArticles),
          _buildRecyclersTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openWhatsApp(WhatsAppConstants.botNumber),
        backgroundColor: const Color(0xFF25D366),
        child: const Icon(LucideIcons.messageCircle, color: Colors.white, size: 28),
      ).animate(onPlay: (controller) => controller.repeat(reverse: true))
       .scale(duration: 1000.ms, begin: const Offset(1, 1), end: const Offset(1.1, 1.1))
       .boxShadow(begin: const BoxShadow(color: Colors.transparent), end: const BoxShadow(color: Color(0x4025D366), blurRadius: 20)),
    );
  }

  Widget _buildCategoryTab(List<Map<String, dynamic>> articles) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: articles.length,
      itemBuilder: (context, index) {
        return _buildArticleCard(articles[index], index);
      },
    );
  }

  Widget _buildArticleCard(Map<String, dynamic> data, int index) {
    final Color themeColor = _getColorForCategory(data['category'] ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05).copyWith(
        border: Border.all(color: themeColor.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_getIconForCategory(data['category'] ?? ''), color: themeColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  data['title'] ?? 'Education Article',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            data['content'] ?? 'No content available.',
            style: const TextStyle(color: Colors.white60, fontSize: 13, height: 1.6),
          ),
          if (data['items'] != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: (data['items'] as List).map((i) => Chip(
                label: Text(i.toString(), style: const TextStyle(fontSize: 10)),
                backgroundColor: themeColor.withOpacity(0.1),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              )).toList(),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1);
  }

  Color _getColorForCategory(String cat) {
    switch (cat.toLowerCase()) {
      case 'segregation': return AppTheme.primaryBlue;
      case 'composting': return AppTheme.accentGreen;
      case 'recycling': return Colors.purpleAccent;
      default: return Colors.amber;
    }
  }

  IconData _getIconForCategory(String cat) {
    switch (cat.toLowerCase()) {
      case 'segregation': return LucideIcons.layers;
      case 'composting': return LucideIcons.leaf;
      default: return LucideIcons.recycle;
    }
  }

  // ── Nearby Recyclers Tab ─────────────────────────────────────────
  Widget _buildRecyclersTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header summary card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.accentGreen.withOpacity(0.15), AppTheme.primaryBlue.withOpacity(0.10)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.accentGreen.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(child: Text('🗺️', style: TextStyle(fontSize: 28))),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_nearbyRecyclers.length} Recyclers Near You',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Scrap dealers, kabadiwala & e-waste collectors in your area',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn().slideY(begin: -0.1),
        const SizedBox(height: 24),
        // Recycler cards
        ...List.generate(_nearbyRecyclers.length, (index) {
          return _buildRecyclerCard(_nearbyRecyclers[index], index);
        }),
      ],
    );
  }

  Widget _buildRecyclerCard(Map<String, dynamic> recycler, int index) {
    final rating = (recycler['rating'] as num).toDouble();
    final Color cardColor = rating >= 4.5 ? AppTheme.accentGreen : AppTheme.primaryBlue;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05).copyWith(
        border: Border.all(color: cardColor.withOpacity(0.15)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: avatar + name + distance
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(recycler['avatar'] ?? '♻️', style: const TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recycler['name'] ?? '',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(LucideIcons.mapPin, size: 12, color: Colors.white38),
                            const SizedBox(width: 4),
                            Text(
                              recycler['distance'] ?? '',
                              style: const TextStyle(color: Colors.white38, fontSize: 12),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(LucideIcons.clock, size: 12, color: Colors.white38),
                            const SizedBox(width: 4),
                            Text(
                              recycler['hours'] ?? '',
                              style: const TextStyle(color: Colors.white38, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Rating badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.star, size: 13, color: cardColor),
                    const SizedBox(width: 4),
                    Text(
                      rating.toString(),
                      style: TextStyle(color: cardColor, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Description
          Text(
            recycler['description'] ?? '',
            style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 14),
          // Accepts chips
          const Text('ACCEPTS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white30, letterSpacing: 1)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: (recycler['accepts'] as List).map((item) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cardColor.withOpacity(0.15)),
              ),
              child: Text(item.toString(), style: TextStyle(fontSize: 10, color: cardColor, fontWeight: FontWeight.w600)),
            )).toList(),
          ),
          const SizedBox(height: 16),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _makeCall(recycler['phone'] ?? ''),
                  icon: const Icon(LucideIcons.phone, size: 14),
                  label: const Text('Call', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cardColor,
                    side: BorderSide(color: cardColor.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openWhatsApp(recycler['phone'] ?? ''),
                  icon: const Icon(LucideIcons.messageCircle, size: 14),
                  label: const Text('WhatsApp', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cardColor.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 80).ms).slideX(begin: 0.08);
  }

  Future<void> _makeCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    try {
      await launchUrl(uri);
    } catch (e) {
      debugPrint('Could not launch $uri: $e');
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    final cleaned = phone.replaceAll('+', '');
    final uri = Uri.parse('https://wa.me/$cleaned');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch WhatsApp: $e');
    }
  }
}

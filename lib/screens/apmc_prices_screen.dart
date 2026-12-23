import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/apmc_price.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/premium_card.dart';

class ApmcPricesScreen extends StatefulWidget {
  const ApmcPricesScreen({super.key});

  @override
  State<ApmcPricesScreen> createState() => _ApmcPricesScreenState();
}

class _ApmcPricesScreenState extends State<ApmcPricesScreen> {
  List<ApmcPrice> prices = [];
  List<String> availableMarkets = [];
  bool isLoading = true;
  bool isSyncing = false;
  bool isLocating = false;

  String? searchMarket;
  String? searchCommodity;
  String? detectedLocation;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMarkets();
    _checkLocationAndLoadData();
  }

  Future<void> _fetchMarkets({bool forceNetwork = false}) async {
    if (forceNetwork) {
      final networkMarkets = await ApiService.getApmcMarkets(fromCache: false);
      if (mounted && networkMarkets.isNotEmpty) {
        setState(() => availableMarkets = networkMarkets);
      }
      return;
    }

    final markets = await ApiService.getApmcMarkets(fromCache: true);
    if (markets.isEmpty) {
      final networkMarkets = await ApiService.getApmcMarkets();
      if (mounted) {
        setState(() => availableMarkets = networkMarkets);
      }
    } else {
      if (mounted) {
        setState(() => availableMarkets = markets);
      }
      // Fetch in background to ensure it's up to date
      final networkMarkets = await ApiService.getApmcMarkets();
      if (mounted && networkMarkets.isNotEmpty) {
        setState(() => availableMarkets = networkMarkets);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _checkLocationAndLoadData() async {
    setState(() => isLocating = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _loadData();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _loadData();
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        _loadData();
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      List<Placemark> placemarks = await Geocoding().placemarkFromCoordinates(
        position.latitude, 
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        // Usually, the APMC markets are named after the SubAdministrativeArea (District) or Locality (City)
        String? locationStr = place.subAdministrativeArea ?? place.locality;
        if (locationStr != null && locationStr.isNotEmpty) {
          detectedLocation = locationStr;
          // Clean up string like "Rajkot District" to just "Rajkot"
          detectedLocation = detectedLocation!.replaceAll(" District", "").trim();
          
          if (searchMarket == null) {
            searchMarket = detectedLocation;
            _searchController.text = detectedLocation!;
          }
        }
      }
    } catch (e) {
      debugPrint("Location error: $e");
    } finally {
      if (mounted) {
        setState(() => isLocating = false);
        _loadData();
      }
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    
    // First instantly try cache
    final cachedData = await ApiService.getApmcPrices(
      market: searchMarket,
      commodity: searchCommodity,
      fromCache: true,
    );
    
    if (cachedData.isNotEmpty) {
      if (mounted) {
        setState(() {
          prices = cachedData;
          isLoading = false;
        });
      }
    }

    // Load from network
    final networkData = await ApiService.getApmcPrices(
      market: searchMarket,
      commodity: searchCommodity,
      fromCache: false,
    );
    
    if (mounted) {
      setState(() {
        prices = networkData;
        isLoading = false;
      });
    }
  }

  Future<void> _syncData() async {
    setState(() => isSyncing = true);
    final result = await ApiService.syncApmcPrices();
    
    if (mounted) {
      setState(() => isSyncing = false);
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('apmc.sync_success'.tr(args: [result["inserted"].toString()]))),
        );
        _fetchMarkets(forceNetwork: true); // Force refresh the market dropdown list
        _loadData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('apmc.sync_failed'.tr())),
        );
      }
    }
  }

  void _onSearchSubmit(String query) {
    setState(() {
      searchMarket = query.trim().isEmpty ? null : query.trim();
    });
    _loadData();
  }

  void _showCommodityFilter() {
    final commodityController = TextEditingController(text: searchCommodity);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          top: 24,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'apmc.filter_by_crop'.tr(),
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: commodityController,
              decoration: InputDecoration(
                labelText: 'apmc.commodity_crop'.tr(),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.grass),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        searchCommodity = null;
                      });
                      Navigator.pop(context);
                      _loadData();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('apmc.clear'.tr()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () {
                      setState(() {
                        searchCommodity = commodityController.text.trim().isEmpty ? null : commodityController.text.trim();
                      });
                      Navigator.pop(context);
                      _loadData();
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('apmc.apply'.tr()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hasCommodityFilter = searchCommodity != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'start.market_prices'.tr(),
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (isSyncing)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.sync),
              onPressed: _syncData,
              tooltip: 'Sync APMC Data',
            ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.filter_alt_outlined),
                if (hasCommodityFilter)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                    ),
                  ),
              ],
            ),
            onPressed: _showCommodityFilter,
            tooltip: 'Filter by Crop',
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return const Iterable<String>.empty();
                }
                return availableMarkets.where((String option) {
                  return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                });
              },
              onSelected: (String selection) {
                _searchController.text = selection;
                _onSearchSubmit(selection);
              },
              fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                // Keep the searchController synced if it was created locally
                if (_searchController.text != controller.text) {
                  controller.text = _searchController.text;
                }
                // When they edit the field, update our search controller
                controller.addListener(() {
                  if (_searchController.text != controller.text) {
                    _searchController.text = controller.text;
                  }
                });
                
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onSubmitted: _onSearchSubmit,
                  onEditingComplete: onEditingComplete,
                  decoration: InputDecoration(
                    hintText: 'apmc.search_market'.tr(),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (controller.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              controller.clear();
                              _searchController.clear();
                              _onSearchSubmit('');
                            },
                          ),
                        if (isLocating)
                          const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: SizedBox(
                              width: 16, 
                              height: 16, 
                              child: CircularProgressIndicator(strokeWidth: 2)
                            ),
                          )
                        else
                          IconButton(
                            icon: const Icon(Icons.my_location, color: Colors.blue),
                            onPressed: _checkLocationAndLoadData,
                            tooltip: 'apmc.find_nearest'.tr(),
                          ),
                      ],
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                );
              },
            ),
          ),
          
          if (detectedLocation != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0).copyWith(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: AppTheme.primaryColor),
                  const SizedBox(width: 4),
                  Text(
                    'apmc.nearest_detected'.tr(args: [detectedLocation!]),
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadData,
              child: isLoading
                  ? _buildLoadingSkeleton()
                  : prices.isEmpty
                      ? _buildEmptyState()
                      : _buildList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: prices.length,
      itemBuilder: (context, index) {
        final price = prices[index];
        
        // Attempt to translate commodity name dynamically
        String transKey = 'crops.${price.commodity.toLowerCase()}';
        String translatedCommodity = transKey.tr();
        if (translatedCommodity == transKey) {
          translatedCommodity = price.commodity; // Fallback to English if translation missing
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PremiumCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          translatedCommodity,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          price.arrivalDate,
                          style: GoogleFonts.outfit(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${price.market}, ${price.district}',
                          style: GoogleFonts.outfit(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildPriceColumn('apmc.min'.tr(), (double.tryParse(price.minPrice) ?? 0) / 5, Colors.red),
                      _buildPriceColumn('apmc.avg'.tr(), (double.tryParse(price.modalPrice) ?? 0) / 5, Colors.blue),
                      _buildPriceColumn('apmc.max'.tr(), (double.tryParse(price.maxPrice) ?? 0) / 5, Colors.green),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'apmc.per_mann'.tr(),
                      style: GoogleFonts.outfit(
                        color: Colors.grey[500],
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriceColumn(String label, double amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        Text(
          '₹${amount.toStringAsFixed(0)}',
          style: GoogleFonts.outfit(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'apmc.no_data'.tr(),
            style: GoogleFonts.outfit(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

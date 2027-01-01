import '../../features/campaigns/data/campaign_models.dart';
import '../../features/history/data/history_models.dart';
import '../../features/notifications/data/notification_models.dart';
import '../../features/recycling_centres/data/centre_models.dart';
import '../../features/reminders/data/reminder_models.dart';
import '../../features/reports/data/report_models.dart';
import '../../features/waste_guide/data/waste_models.dart';

/// Which mock user is "logged in". Mock repositories keep one data set per
/// user id, so a freshly registered user sees real empty states.
class DemoSession {
  static const String demoUserId = 'u1';
  String userId = demoUserId;
  String firstName = 'Alex';
  bool get isDemoUser => userId == demoUserId;
}

/// ILLUSTRATIVE demonstration content only.
/// Disposal guidance, centre addresses, opening hours and collection
/// schedules below are NOT verified against local practice in Sibu and must be
/// replaced by data from the EcoGuide backend / admin panel.
class MockData {
  MockData._();

  static const String demoSource =
      'Demo content — illustrative, pending verification against local practices.';
  static const String demoCentreNote = 'Demonstration facility — not a real location.';

  static final DateTime _updated = DateTime(2026, 11, 1);

  static const List<WasteCategory> categories = [
    WasteCategory(
        id: 'paper',
        name: 'Paper & cardboard',
        description: 'Newspapers, magazines, boxes and clean paper packaging.',
        iconKey: 'paper',
        colourKey: 'powder'),
    WasteCategory(
        id: 'plastic',
        name: 'Plastic',
        description: 'Bottles, containers and packaging made of plastic.',
        iconKey: 'plastic',
        colourKey: 'butter'),
    WasteCategory(
        id: 'glass',
        name: 'Glass',
        description: 'Glass bottles and jars.',
        iconKey: 'glass',
        colourKey: 'softGreen'),
    WasteCategory(
        id: 'metal',
        name: 'Metal',
        description: 'Aluminium and steel cans, tins and metal lids.',
        iconKey: 'metal',
        colourKey: 'steel'),
    WasteCategory(
        id: 'ewaste',
        name: 'Electronic waste',
        description: 'Phones, chargers, cables and small electronics.',
        iconKey: 'ewaste',
        colourKey: 'lavender'),
    WasteCategory(
        id: 'organic',
        name: 'Organic waste',
        description: 'Food scraps and garden waste.',
        iconKey: 'organic',
        colourKey: 'olive'),
    WasteCategory(
        id: 'hazardous',
        name: 'Hazardous waste',
        description: 'Batteries, bulbs, oils and chemicals needing special handling.',
        iconKey: 'hazardous',
        colourKey: 'peach'),
    WasteCategory(
        id: 'textiles',
        name: 'Textiles',
        description: 'Clothes, fabric and linen.',
        iconKey: 'textiles',
        colourKey: 'rose'),
    WasteCategory(
        id: 'general',
        name: 'General waste',
        description: 'Items that cannot be recycled or composted.',
        iconKey: 'general',
        colourKey: 'grey'),
  ];

  static final List<WasteItem> wasteItems = [
    WasteItem(
      id: 'w1',
      name: 'Plastic water bottle',
      categoryId: 'plastic',
      description: 'Single-use PET drinking bottles.',
      disposalStatus: DisposalStatus.conditional,
      disposalInstructions: const [
        'Take it to a recycling point that accepts plastic bottles.',
        'Place it in the plastics bin, not in general waste.',
        'Keep bottles separate from food waste.',
      ],
      preparationSteps: const [
        'Empty any remaining liquid.',
        'Clean the container if it is dirty.',
        'Check local collection requirements.',
        'Take it to an appropriate recycling point.',
      ],
      warnings: const [],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w2',
      name: 'Newspaper',
      categoryId: 'paper',
      description: 'Used newspapers and clean paper sheets.',
      disposalStatus: DisposalStatus.recyclable,
      disposalInstructions: const [
        'Place in the paper recycling bin.',
        'Bundle loose sheets so they do not blow away.',
      ],
      preparationSteps: const [
        'Remove plastic wrapping or rubber bands.',
        'Keep paper dry and free of food stains.',
      ],
      warnings: const ['Wet or greasy paper is usually not accepted for recycling.'],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w3',
      name: 'Cardboard box',
      categoryId: 'paper',
      description: 'Delivery boxes and cardboard packaging.',
      disposalStatus: DisposalStatus.recyclable,
      disposalInstructions: const [
        'Place flattened cardboard in the paper recycling bin.',
        'Take large amounts to a centre that accepts cardboard.',
      ],
      preparationSteps: const [
        'Remove tape, labels and staples where possible.',
        'Flatten the box.',
        'Keep it dry.',
      ],
      warnings: const ['Greasy pizza boxes may need to go in general waste.'],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w4',
      name: 'Aluminium can',
      categoryId: 'metal',
      description: 'Drink cans made of aluminium.',
      disposalStatus: DisposalStatus.recyclable,
      disposalInstructions: const [
        'Place in the metal recycling bin.',
        'Take larger quantities to a centre that accepts metal.',
      ],
      preparationSteps: const ['Empty the can.', 'Rinse quickly if sticky.', 'Crush only if your centre asks you to.'],
      warnings: const [],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w5',
      name: 'Glass jar',
      categoryId: 'glass',
      description: 'Food and drink jars and bottles made of glass.',
      disposalStatus: DisposalStatus.conditional,
      disposalInstructions: const [
        'Take it to a recycling point that accepts glass.',
        'Do not mix with ceramics, mirrors or window glass.',
      ],
      preparationSteps: const ['Empty and rinse the jar.', 'Remove the metal lid and recycle it separately.'],
      warnings: const ['Broken glass: wrap it safely and handle with care.'],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w6',
      name: 'Used battery',
      categoryId: 'hazardous',
      description: 'Household batteries such as AA, AAA and button cells.',
      disposalStatus: DisposalStatus.specialHandling,
      disposalInstructions: const [
        'Do NOT put batteries in general waste or recycling bins.',
        'Take them to a collection point that accepts hazardous waste.',
      ],
      preparationSteps: const [
        'Store used batteries in a dry container.',
        'Tape the terminals of button cells or lithium batteries.',
      ],
      warnings: const [
        'Batteries can leak or catch fire if crushed or damaged.',
        'Keep away from children and heat.',
      ],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w7',
      name: 'Old mobile phone',
      categoryId: 'ewaste',
      description: 'Unused or broken smartphones and feature phones.',
      disposalStatus: DisposalStatus.specialHandling,
      disposalInstructions: const [
        'Take it to an e-waste collection point.',
        'Ask the retailer whether they accept old devices.',
      ],
      preparationSteps: const [
        'Back up and erase your personal data (factory reset).',
        'Remove the SIM and memory cards.',
        'Remove the battery if it is removable.',
      ],
      warnings: const [
        'Contains batteries and materials that should not go in general waste.',
        'Erase personal data before handing the device over.',
      ],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w8',
      name: 'Food leftovers',
      categoryId: 'organic',
      description: 'Vegetable peels, fruit scraps and leftover food.',
      disposalStatus: DisposalStatus.compostable,
      disposalInstructions: const [
        'Compost at home if you can.',
        'Otherwise place in the food/organic waste bin.',
      ],
      preparationSteps: const ['Drain excess liquid.', 'Remove packaging and plastic.'],
      warnings: const ['Avoid putting meat or oily food in a home compost heap.'],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w9',
      name: 'Plastic shopping bag',
      categoryId: 'plastic',
      description: 'Thin carrier bags and plastic film.',
      disposalStatus: DisposalStatus.conditional,
      disposalInstructions: const [
        'Reuse bags where possible.',
        'Check if a nearby point accepts plastic film; otherwise use general waste.',
      ],
      preparationSteps: const ['Shake out crumbs.', 'Keep bags dry and clean.', 'Bundle bags together.'],
      warnings: const [],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w10',
      name: 'Steel food can',
      categoryId: 'metal',
      description: 'Canned food tins.',
      disposalStatus: DisposalStatus.recyclable,
      disposalInstructions: const ['Place in the metal recycling bin.'],
      preparationSteps: const ['Empty and rinse.', 'Press the lid inside the can to avoid sharp edges.'],
      warnings: const ['Edges can be sharp — handle with care.'],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w11',
      name: 'Old T-shirt',
      categoryId: 'textiles',
      description: 'Worn clothing and fabric.',
      disposalStatus: DisposalStatus.conditional,
      disposalInstructions: const [
        'Donate clothes that are still wearable.',
        'Take worn fabric to a textile collection point if available.',
      ],
      preparationSteps: const ['Wash the item.', 'Place it in a clean, dry bag.'],
      warnings: const [],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w12',
      name: 'Fluorescent light bulb',
      categoryId: 'hazardous',
      description: 'Tube lights and compact fluorescent lamps (CFL).',
      disposalStatus: DisposalStatus.specialHandling,
      disposalInstructions: const [
        'Take to a collection point that accepts hazardous waste.',
        'Do not put in general waste or recycling bins.',
      ],
      preparationSteps: const ['Keep the bulb in its original packaging if you still have it.', 'Store upright and safely.'],
      warnings: const [
        'Contains small amounts of mercury.',
        'If it breaks, ventilate the room and avoid touching the pieces with bare hands.',
      ],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w13',
      name: 'Styrofoam food container',
      categoryId: 'general',
      description: 'Foam takeaway boxes and packaging.',
      disposalStatus: DisposalStatus.general,
      disposalInstructions: const [
        'Place in general waste unless a local point states otherwise.',
        'Choose reusable containers next time.',
      ],
      preparationSteps: const ['Scrape off food leftovers.'],
      warnings: const [],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w14',
      name: 'Phone charger & cables',
      categoryId: 'ewaste',
      description: 'Chargers, USB cables and small power adapters.',
      disposalStatus: DisposalStatus.specialHandling,
      disposalInstructions: const ['Take to an e-waste collection point.'],
      preparationSteps: const ['Bundle cables together.', 'Remove any batteries.'],
      warnings: const ['Do not burn or dismantle electronic items.'],
      updatedAt: _updated,
      source: demoSource,
    ),
    WasteItem(
      id: 'w15',
      name: 'Used cooking oil',
      categoryId: 'hazardous',
      description: 'Leftover frying and cooking oil.',
      disposalStatus: DisposalStatus.specialHandling,
      disposalInstructions: const [
        'Take to a collection point that accepts used cooking oil.',
        'Never pour it down the sink or drain.',
      ],
      preparationSteps: const ['Let the oil cool completely.', 'Pour into a sealable bottle or container.'],
      warnings: const ['Hot oil can cause burns. Let it cool first.'],
      updatedAt: _updated,
      source: demoSource,
    ),
  ];

  /// From Tzu Chi's "Recyclable Items" poster, matched to the waste guide categories.
  /// Not 'hazardous': they take car batteries but refuse bulbs, and that category
  /// would send people there with bulbs and cooking oil too.
  static const List<String> tzuChiCategoryIds = ['paper', 'plastic', 'glass', 'metal', 'ewaste', 'textiles'];

  /// Same text as in backend/sql/seed.sql.
  static const String tzuChiItems =
      'Accepted: paper and cardboard, plastic bottles, glass bottles, food tins and aluminium cans, clothes, computers, phones and home appliances, car batteries, drink cartons, CDs and DVDs.\n\n'
      'Not accepted: furniture, mattresses, pillows, dolls, toys, undergarments, styrofoam, ceramics, wood or bamboo products, tyres, shoes, light bulbs and fluorescent tubes.\n\n'
      'Please sort and clean your recyclables before sending them.';

  static final List<RecyclingCentre> centres = [
    RecyclingCentre(
      id: 'c1',
      name: 'Demo Recycling Point — Town Centre',
      address: 'Sample address, Sibu (unverified demo data)',
      latitude: 2.2873,
      longitude: 111.8305,
      acceptedCategoryIds: const ['paper', 'plastic', 'glass', 'metal'],
      operatingHours: 'Sample hours: Mon–Sat, 9:00 AM – 5:00 PM (unverified)',
      contactNumber: null,
      description: '$demoCentreNote Accepts everyday recyclables in this demonstration.',
      updatedAt: _updated,
      isDemo: true,
    ),
    RecyclingCentre(
      id: 'c2',
      name: 'Demo Drop-off — Campus Area',
      address: 'Sample address, Sibu (unverified demo data)',
      latitude: 2.3011,
      longitude: 111.8452,
      acceptedCategoryIds: const ['paper', 'plastic', 'metal'],
      operatingHours: 'Sample hours: Mon–Fri, 8:00 AM – 6:00 PM (unverified)',
      description: '$demoCentreNote A student-friendly drop-off point used for demonstration.',
      updatedAt: _updated,
      isDemo: true,
    ),
    RecyclingCentre(
      id: 'c3',
      name: 'Demo E-waste Collection Point',
      address: 'Sample address, Sibu (unverified demo data)',
      latitude: 2.2765,
      longitude: 111.8189,
      acceptedCategoryIds: const ['ewaste', 'hazardous'],
      operatingHours: 'Sample hours: Tue–Sat, 10:00 AM – 4:00 PM (unverified)',
      contactNumber: '+60 00-000 0000 (placeholder)',
      description: '$demoCentreNote Takes small electronics and batteries in this demonstration.',
      updatedAt: _updated,
      isDemo: true,
    ),
    RecyclingCentre(
      id: 'c4',
      name: 'Demo Hazardous Waste Station',
      address: 'Sample address, Sibu (unverified demo data)',
      latitude: 2.2689,
      longitude: 111.8441,
      acceptedCategoryIds: const ['hazardous', 'ewaste'],
      operatingHours: 'Sample hours: Sat, 9:00 AM – 1:00 PM (unverified)',
      contactNumber: '+60 00-000 0001 (placeholder)',
      description: '$demoCentreNote Handles bulbs, oils and batteries in this demonstration.',
      updatedAt: _updated,
      isDemo: true,
    ),
    RecyclingCentre(
      id: 'c5',
      name: 'Demo Community Bin Hub — Riverside',
      address: 'Sample address, Sibu (unverified demo data)',
      latitude: 2.2931,
      longitude: 111.8217,
      acceptedCategoryIds: const ['paper', 'plastic', 'glass', 'organic', 'textiles'],
      operatingHours: 'Sample hours: Daily, 7:00 AM – 7:00 PM (unverified)',
      description: '$demoCentreNote Community hub with sorted bins and a textile donation box.',
      updatedAt: _updated,
      isDemo: true,
    ),
    RecyclingCentre(
      id: 'c6',
      name: 'Demo Glass & Metal Depot',
      address: 'Sample address, Sibu (unverified demo data)',
      latitude: 2.3102,
      longitude: 111.8133,
      acceptedCategoryIds: const ['glass', 'metal'],
      operatingHours: 'Sample hours: Mon–Fri, 8:30 AM – 4:30 PM (unverified)',
      contactNumber: '+60 00-000 0002 (placeholder)',
      description: '$demoCentreNote Bulk glass and metal drop-off for demonstration purposes.',
      updatedAt: _updated,
      isDemo: true,
    ),
    // Real facility, reported by SMC, The Star and DayakDaily in April 2022.
    // The pin is the middle of Jalan Mantis, not the exact building.
    RecyclingCentre(
      id: 'c7',
      name: 'SMC E-waste Collection Centre — Grand Height',
      address: 'Taman Grand Heights, Jalan Mantis, Sibu',
      latitude: 2.2522,
      longitude: 111.8503,
      acceptedCategoryIds: const ['ewaste'],
      operatingHours: 'Saturdays, 8:00 AM – 12:00 noon (reported in 2022, confirm with SMC before you go)',
      description:
          'E-waste collection centre opened by Sibu Municipal Council in April 2022. The map pin is approximate.',
      updatedAt: DateTime(2026, 12, 23),
    ),
    // Real places. Source: Tzu Chi Malaysia / Tzu Chi Sarawak recycling pages, checked 24 Dec 2026.
    RecyclingCentre(
      id: 'c8',
      name: 'Tzu Chi Recycling Centre — Rejang Park',
      address: 'Lot 1605, Lorong Rejang Park 14, 96000 Sibu',
      latitude: 2.3086,
      longitude: 111.8384,
      acceptedCategoryIds: tzuChiCategoryIds,
      operatingHours: 'Mon–Sat, 9:00 – 11:00 AM (closing time varies by source, confirm first)',
      contactNumber: '084-349 712',
      description:
          'Run by Tzu Chi volunteers.\n\n$tzuChiItems',
      updatedAt: DateTime(2027, 1, 2),
    ),
    RecyclingCentre(
      id: 'c9',
      name: 'Tzu Chi Recycling Centre — Pahlawan Bus Terminal',
      address: 'Lorong Pahlawan 7, 96000 Sibu',
      latitude: 2.3053,
      longitude: 111.8499,
      acceptedCategoryIds: tzuChiCategoryIds,
      operatingHours: 'Sundays, 2:00 – 4:00 PM',
      contactNumber: '084-349 712',
      description:
          'Run by Tzu Chi volunteers. The pin marks the bus terminal, not the exact spot.\n\n$tzuChiItems',
      updatedAt: DateTime(2027, 1, 2),
    ),
    RecyclingCentre(
      id: 'c10',
      name: 'Tzu Chi Recycling Centre — Taman Seduan',
      address: 'Lorong Taman Seduan 8, 96000 Sibu',
      latitude: 2.3121,
      longitude: 111.8452,
      acceptedCategoryIds: tzuChiCategoryIds,
      operatingHours: 'Sundays, 7:00 – 8:00 AM',
      contactNumber: '084-349 712',
      description:
          'Run by Tzu Chi volunteers.\n\n$tzuChiItems',
      updatedAt: DateTime(2027, 1, 2),
    ),
    RecyclingCentre(
      id: 'c11',
      name: 'Tzu Chi Recycling Point — Farley',
      address: 'Farley, Sibu',
      latitude: 2.2656,
      longitude: 111.862,
      acceptedCategoryIds: tzuChiCategoryIds,
      operatingHours: 'Every 3rd Sunday of the month, 8:00 – 11:00 AM (one source says 4th Sunday, confirm first)',
      contactNumber: '084-349 712',
      description:
          'Monthly collection point run by Tzu Chi volunteers.\n\n$tzuChiItems',
      updatedAt: DateTime(2027, 1, 2),
    ),
  ];

  /// Real event: Tzu Chi's Sarawak page lists Farley as "every 3rd Sunday of the
  /// month, 8.00am-11.00am" (checked 30 Dec 2026). Add the 2028 dates here and in
  /// backend/sql/seed.sql when they are due.
  static final List<RecyclingCampaign> realCampaigns = [
    for (final (month, day) in const [
      (1, 17), (2, 21), (3, 21), (4, 18), (5, 16), (6, 20),
      (7, 18), (8, 15), (9, 19), (10, 17), (11, 21), (12, 19),
    ])
      RecyclingCampaign(
        id: 'tzuchi-farley-2027-${month.toString().padLeft(2, '0')}',
        title: 'Tzu Chi Monthly Recycling Collection — Farley',
        description:
            'Tzu Chi volunteers collect recyclables here every 3rd Sunday of the month. The date is not confirmed, so check first.\n\n$tzuChiItems',
        organiser: 'Tzu Chi Sibu',
        locationName: 'Farley, Sibu',
        latitude: 2.2656,
        longitude: 111.8620,
        startsAt: DateTime(2027, month, day, 8),
        endsAt: DateTime(2027, month, day, 11),
        acceptedCategoryIds: tzuChiCategoryIds,
        contactNumber: '084-349 712',
      ),
  ];

  /// Sample campaigns around [now] so the demo always has one ongoing, one
  /// starting soon and one further away. NOT real events.
  static List<RecyclingCampaign> campaigns(DateTime now) => [
        RecyclingCampaign(
          id: 'camp1',
          title: 'Demo E-waste Drive',
          description: 'Sample campaign for demonstration. Bring old phones, chargers and small electronics.',
          organiser: 'Sample organiser',
          locationName: 'Sample venue, Sibu town centre',
          latitude: 2.2905,
          longitude: 111.8288,
          startsAt: now.subtract(const Duration(days: 1)),
          endsAt: now.add(const Duration(days: 2)),
          acceptedCategoryIds: const ['ewaste', 'hazardous'],
          isDemo: true,
        ),
        RecyclingCampaign(
          id: 'camp2',
          title: 'Demo Community Recycling Day',
          description: 'Sample campaign for demonstration. Sort paper, plastic and metal before you come.',
          organiser: 'Sample organiser',
          locationName: 'Sample venue, Sibu riverside',
          latitude: 2.2842,
          longitude: 111.8362,
          startsAt: DateTime(now.year, now.month, now.day + 2, 8),
          endsAt: DateTime(now.year, now.month, now.day + 2, 13),
          acceptedCategoryIds: const ['paper', 'plastic', 'metal'],
          isDemo: true,
        ),
        RecyclingCampaign(
          id: 'camp3',
          title: 'Demo Textile Collection Week',
          description: 'Sample campaign for demonstration. Clean, dry clothes and fabric only.',
          organiser: 'Sample organiser',
          locationName: 'Sample venue, Sibu campus area',
          latitude: 2.3040,
          longitude: 111.8420,
          startsAt: DateTime(now.year, now.month, now.day + 12, 9),
          endsAt: DateTime(now.year, now.month, now.day + 19, 17),
          acceptedCategoryIds: const ['textiles'],
          isDemo: true,
        ),
      ];

  static const List<String> tips = [
    'Rinse bottles and jars quickly before recycling. A clean item is far more likely to be accepted.',
    'Flatten cardboard boxes to save space and make collection easier.',
    'Keep batteries and bulbs out of general waste. Take them to a hazardous-waste collection point.',
    'Not sure about an item? Search the waste guide or scan it before you throw it away.',
    'Bring a reusable bag when you shop to cut down on plastic bags.',
  ];

  static List<AppNotification> notificationsFor({required bool demo, required String firstName}) {
    final now = DateTime.now();
    if (!demo) {
      return [
        AppNotification(
          id: 'n-welcome',
          title: 'Welcome to EcoGuide, $firstName!',
          message: 'Scan an item, browse the waste guide or find a centre to get started.',
          type: NotificationType.announcement,
          isRead: false,
          createdAt: now,
        ),
      ];
    }
    return [
      AppNotification(
        id: 'n1',
        title: 'Report update',
        message: 'Your report "Illegal dumping" is now under review.',
        type: NotificationType.reportUpdate,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
        relatedEntityId: 'r2',
      ),
      AppNotification(
        id: 'n2',
        title: 'Collection reminder',
        message: 'Sample reminder: recyclables collection tomorrow morning.',
        type: NotificationType.collectionReminder,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      AppNotification(
        id: 'n3',
        title: 'Report approved',
        message: 'Your report about an overflowing bin was approved. Thank you for helping!',
        type: NotificationType.reportUpdate,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        relatedEntityId: 'r3',
      ),
      AppNotification(
        id: 'n4',
        title: 'New in EcoGuide',
        message: 'We added new waste guide entries. Explore what is new in the Guide tab.',
        type: NotificationType.announcement,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      AppNotification(
        id: 'n5',
        title: 'Recycling tip',
        message: 'Rinse bottles and jars before recycling — a quick rinse goes a long way.',
        type: NotificationType.announcement,
        isRead: true,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ];
  }

  static List<CollectionReminder> remindersFor({required bool demo}) {
    if (!demo) return [];
    final today = DateTime.now();
    DateTime at(int daysAhead, int hour) =>
        DateTime(today.year, today.month, today.day + daysAhead, hour);
    return [
      CollectionReminder(
        id: 'rem1',
        title: 'Recyclables collection',
        scheduledDateTime: at(1, 8),
        category: 'Recyclables',
        location: 'Your street (sample)',
        isEnabled: true,
        source: ReminderSource.demo,
      ),
      CollectionReminder(
        id: 'rem2',
        title: 'General waste collection',
        scheduledDateTime: at(3, 7),
        category: 'General waste',
        location: 'Your street (sample)',
        isEnabled: true,
        source: ReminderSource.demo,
      ),
      CollectionReminder(
        id: 'rem3',
        title: 'Bulky & e-waste drop-off day',
        scheduledDateTime: at(9, 10),
        category: 'E-waste',
        location: 'Demo E-waste Collection Point',
        isEnabled: false,
        source: ReminderSource.demo,
      ),
    ];
  }

  static List<WasteReport> reportsFor({required bool demo}) {
    if (!demo) return [];
    final now = DateTime.now();
    return [
      WasteReport(
        id: 'r1',
        userId: DemoSession.demoUserId,
        category: ReportCategory.overflowingBin,
        description: 'The public bin near the bus stop has been overflowing for two days.',
        locationDescription: 'Near the bus stop (sample location)',
        status: ReportStatus.submitted,
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now.subtract(const Duration(hours: 6)),
        latitude: 2.2881,
        longitude: 111.8312,
      ),
      WasteReport(
        id: 'r2',
        userId: DemoSession.demoUserId,
        category: ReportCategory.illegalDumping,
        description: 'Bags of household rubbish left beside the drain behind the shops.',
        locationDescription: 'Behind the shop lots (sample location)',
        status: ReportStatus.underReview,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        latitude: 2.2902,
        longitude: 111.8298,
      ),
      WasteReport(
        id: 'r3',
        userId: DemoSession.demoUserId,
        category: ReportCategory.incorrectCentreInfo,
        description: 'The opening hours listed for the drop-off point look outdated.',
        locationDescription: 'Demo Drop-off — Campus Area',
        status: ReportStatus.approved,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 1, hours: 3)),
        adminResponse: 'Thank you! We have updated the listing for this centre.',
      ),
      WasteReport(
        id: 'r4',
        userId: DemoSession.demoUserId,
        category: ReportCategory.other,
        description: 'Please add a glass recycling bin near the market.',
        locationDescription: 'Market area (sample location)',
        status: ReportStatus.rejected,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(days: 12)),
        adminResponse: 'We cannot add new bins through a report, but we have passed your idea on as feedback.',
      ),
    ];
  }

  static List<RecyclingActivity> historyFor({required bool demo}) {
    if (!demo) return [];
    final now = DateTime.now();
    RecyclingActivity a(String id, String item, ActivityType t, Duration ago) => RecyclingActivity(
          id: id,
          userId: DemoSession.demoUserId,
          wasteItemId: item,
          activityType: t,
          createdAt: now.subtract(ago),
        );
    return [
      a('a1', 'w1', ActivityType.scanned, const Duration(hours: 3)),
      a('a2', 'w1', ActivityType.confirmedRecycling, const Duration(hours: 2)),
      a('a3', 'w6', ActivityType.scanned, const Duration(days: 1)),
      a('a4', 'w3', ActivityType.confirmedRecycling, const Duration(days: 2)),
      a('a5', 'w7', ActivityType.scanned, const Duration(days: 4)),
      a('a6', 'w4', ActivityType.confirmedRecycling, const Duration(days: 6)),
    ];
  }

  /// Items the mock "AI" can return, as (item id, name, category name).
  static const List<List<String>> demoScanOutcomes = [
    ['w1', 'Plastic water bottle', 'Plastic'],
    ['w4', 'Aluminium can', 'Metal'],
    ['w3', 'Cardboard box', 'Paper & cardboard'],
    ['w5', 'Glass jar', 'Glass'],
    ['w6', 'Used battery', 'Hazardous waste'],
    ['w7', 'Old mobile phone', 'Electronic waste'],
  ];
}

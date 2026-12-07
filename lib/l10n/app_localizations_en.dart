// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Dalyria';

  @override
  String get navHome => 'Home';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navMap => 'Map';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Profile';

  @override
  String get currentLocation => 'Your current location';

  @override
  String get searchPlacesHint => 'Search for a place or area';

  @override
  String get searchAreaHint => 'Search for an area';

  @override
  String get chooseArea => 'Choose area';

  @override
  String get allAreas => 'All Areas';

  @override
  String get popularAreas => 'Popular Areas';

  @override
  String get otherAreas => 'Other Areas';

  @override
  String get allCategories => 'All';

  @override
  String get noPlacesFound => 'No places match your search';

  @override
  String get noAreasFound => 'No areas match your search';

  @override
  String get loadError => 'Could not load the data';

  @override
  String get retry => 'Try again';

  @override
  String get placeDetails => 'Place details';

  @override
  String get addressLabel => 'Address';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get noRatingsYet => 'No ratings yet';

  @override
  String get browseByCategory => 'Browse by category';

  @override
  String get homeTagline => 'Discover food places in Damascus';

  @override
  String get cityDamascus => 'Damascus';

  @override
  String get featuredPlaces => 'Featured places';
}

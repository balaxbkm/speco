// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Speco';

  @override
  String get tagline => 'Exact exam photo & PDF specs';

  @override
  String get settings => 'Settings';

  @override
  String get searchHint => 'Search SSC, UPSC, IBPS...';

  @override
  String get privacyEyebrow => 'Private by design';

  @override
  String get privacyTitle => 'Your files stay on this phone';

  @override
  String get privacyBody => 'Photos and PDFs are never uploaded';

  @override
  String get privacyDetail =>
      'Speco resizes, cleans and merges your files on this phone. Your photos, signatures and PDFs are never sent anywhere.';

  @override
  String get privacyAds =>
      'The free version shows ads, and those use the internet. The ad service never gets your files.';

  @override
  String get readPolicy => 'Read the privacy policy';

  @override
  String get quickTools => 'Quick tools';

  @override
  String get resizePhoto => 'Resize Photo';

  @override
  String get cleanSignatureTool => 'Clean Signature';

  @override
  String get mergePdf => 'Merge to PDF';

  @override
  String get customSize => 'Custom Size';

  @override
  String get popularExams => 'Popular exams';

  @override
  String get seeAll => 'See all';

  @override
  String get recentExports => 'Recent exports';

  @override
  String get removeAdsForever => 'Remove Ads Forever';

  @override
  String get onePayment => 'One payment, no subscription';

  @override
  String get examPresets => 'Exam presets';

  @override
  String get filterAll => 'All';

  @override
  String get filterPhoto => 'Photo';

  @override
  String get filterSignature => 'Signature';

  @override
  String get filterPdf => 'PDF';

  @override
  String get filterMine => 'Mine';

  @override
  String get checkNotice => 'Check notice';

  @override
  String get portalLive => 'Portal takes photo live';

  @override
  String get clearSearch => 'Clear search';

  @override
  String noResults(String query) {
    return 'No preset for \"$query\"';
  }

  @override
  String get noResultsBody => 'Create one with the sizes from your notice.';

  @override
  String get createPreset => 'Create preset';

  @override
  String get noMine => 'No presets of your own yet';

  @override
  String get disclaimer =>
      'Exam specs may change between recruitment cycles; always verify dimensions and KB limits against the latest official notification before submitting.';

  @override
  String get liveNotice =>
      'This portal usually takes your photo live during the application, so you may not need to upload one.';

  @override
  String get bothNotice => 'You\'ll also take a live photo on the portal.';

  @override
  String get dimensions => 'Dimensions';

  @override
  String get fileSize => 'File size';

  @override
  String get format => 'Format';

  @override
  String get pageSize => 'Page size';

  @override
  String get edited => 'Edited';

  @override
  String get tips => 'Tips';

  @override
  String get changeLimits => 'Change these limits';

  @override
  String get changeLimitsHint => 'If your notice says something different';

  @override
  String get width => 'Width';

  @override
  String get height => 'Height';

  @override
  String get minKb => 'Min KB';

  @override
  String get maxKb => 'Max KB';

  @override
  String get reset => 'Reset';

  @override
  String get saveAsPreset => 'Save as my preset';

  @override
  String presetsUsed(int used, int limit) {
    return '$used of $limit free presets used';
  }

  @override
  String get presetsUnlimited => 'Unlimited presets';

  @override
  String get errMin => 'Minimum must be lower than maximum.';

  @override
  String get errSize => 'Use a size between 16 and 6000 px.';

  @override
  String get errMax => 'Use a limit between 2 and 10,240 KB.';

  @override
  String atDpi(String size, int dpi) {
    return '= $size px at $dpi DPI';
  }

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get addPages => 'Add pages';

  @override
  String get cameraDenied =>
      'Camera access is off. Use Gallery, or allow it in Settings.';

  @override
  String get photosDenied =>
      'Photo access is off. Allow it in Settings to save here.';

  @override
  String lockedSize(String size) {
    return '$size px, locked';
  }

  @override
  String get rotate => 'Rotate 90 degrees';

  @override
  String get adjust => 'Zoom and straighten';

  @override
  String get zoom => 'Zoom';

  @override
  String get straighten => 'Straighten';

  @override
  String get strip => 'Name and date strip';

  @override
  String get stripHint => 'Only if your notice asks for it';

  @override
  String get stripName => 'Name';

  @override
  String get stripDate => 'Photo date (DD-MM-YYYY)';

  @override
  String get stripTooLong =>
      'This name is too long for the strip. Use a shorter form.';

  @override
  String get cleanSignature => 'Clean signature';

  @override
  String get cleanHint => 'Makes ink dark and paper white';

  @override
  String get lighter => 'Lighter';

  @override
  String get darker => 'Darker';

  @override
  String get holdOriginal => 'Hold the image to see the original';

  @override
  String get inkUnclear =>
      'Signature isn\'t clear. Move the slider or retake in better light.';

  @override
  String get choosePreset => 'Choose preset';

  @override
  String get choosePresetHint => 'Sets the size and KB limit';

  @override
  String get createFile => 'Create file';

  @override
  String get working => 'Working';

  @override
  String get decreaseSize => 'Smaller file';

  @override
  String get increaseSize => 'Larger file';

  @override
  String get discardTitle => 'Discard this edit?';

  @override
  String get discardBody => 'Your changes will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get portalReady => 'Portal Ready';

  @override
  String get overLimit => 'Over limit';

  @override
  String get underLimit => 'Under minimum';

  @override
  String get readyTitle => 'Ready to upload';

  @override
  String get notReadyTitle => 'Not ready yet';

  @override
  String matchesPreset(String preset, String range) {
    return 'Matches the $preset preset, $range';
  }

  @override
  String matchesEdited(String range) {
    return 'Fits the limits you chose, $range';
  }

  @override
  String overBy(String amount, String max) {
    return '$amount KB over the $max KB maximum';
  }

  @override
  String underBy(String amount, String min) {
    return '$amount KB under the $min KB minimum';
  }

  @override
  String cantReach(String max) {
    return 'Can\'t reach $max KB at this size. Smaller dimensions or a higher limit will work.';
  }

  @override
  String cantReachPdf(String max) {
    return 'Can\'t fit these pages in $max KB. Remove pages or raise the limit.';
  }

  @override
  String get before => 'Before';

  @override
  String get after => 'After';

  @override
  String get compare => 'Compare before and after';

  @override
  String sizeChange(String before, String after) {
    return '$before to $after';
  }

  @override
  String get exact => 'exact';

  @override
  String get matches => 'matches';

  @override
  String get over => 'over';

  @override
  String get under => 'under';

  @override
  String get near => 'near limit';

  @override
  String padded(String min) {
    return 'Filled to reach the $min KB minimum. Image unchanged.';
  }

  @override
  String paddedPdf(String min) {
    return 'Filled to reach the $min KB minimum. Pages unchanged.';
  }

  @override
  String enlarged(String size) {
    return 'This image is small. It was enlarged to $size px and may look soft.';
  }

  @override
  String get fileName => 'File name';

  @override
  String get rename => 'Rename file';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get share => 'Share';

  @override
  String get addToPdf => 'Add to PDF';

  @override
  String get done => 'Done';

  @override
  String get savedPhotos => 'Saved to Photos';

  @override
  String get savedFile => 'PDF saved';

  @override
  String get cancel => 'Cancel';

  @override
  String get changeLimitsAction => 'Change limits';

  @override
  String get chooseAnother => 'Choose another image';

  @override
  String get cantOpen => 'Can\'t open this image';

  @override
  String get cantOpenBody => 'Try a JPEG, PNG or HEIC.';

  @override
  String get cantOpenPdf =>
      'Can\'t open this PDF. It may be damaged or need a password.';

  @override
  String get noSpace =>
      'Not enough space to save. Free some space, then save again.';

  @override
  String get saveFailed => 'Couldn\'t save the file. Try again.';

  @override
  String get shareFailed => 'Couldn\'t share the file. Try again.';

  @override
  String get somethingWrong => 'Something went wrong. Try again.';

  @override
  String get preview => 'Preview';

  @override
  String pdfPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: 'No pages yet',
    );
    return '$_temp0';
  }

  @override
  String createPdf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create PDF, $count pages',
      one: 'Create PDF, 1 page',
      zero: 'Create PDF',
    );
    return '$_temp0';
  }

  @override
  String get addScans => 'Photos or scans';

  @override
  String get addPdf => 'PDF files';

  @override
  String get reorderHint =>
      'Hold a page to reorder. PDF pages are converted to images so the file fits the KB limit.';

  @override
  String get maxSizeKb => 'Max size, KB';

  @override
  String get otherSize => 'Other';

  @override
  String page(int n) {
    return 'Page $n';
  }

  @override
  String removePage(int n) {
    return 'Remove page $n';
  }

  @override
  String rotatePage(int n) {
    return 'Rotate page $n';
  }

  @override
  String get pageRemoved => 'Page removed';

  @override
  String get undo => 'Undo';

  @override
  String get moveEarlier => 'Move earlier';

  @override
  String get moveLater => 'Move later';

  @override
  String get hardToRead =>
      'Text may be hard to read. Remove pages or raise the limit.';

  @override
  String get previewNote => 'This is exactly how your pages will look.';

  @override
  String portrait(String size) {
    return '$size portrait';
  }

  @override
  String upToKb(String max) {
    return 'up to $max KB';
  }

  @override
  String rangeKb(String range) {
    return '$range KB';
  }

  @override
  String get readingPages => 'Adding pages';

  @override
  String get mergeEmpty => 'Add photos, scans or PDFs to start';

  @override
  String get noPdfPreset => 'Any PDF';

  @override
  String get myPresets => 'My presets';

  @override
  String get newPreset => 'New preset';

  @override
  String get editPreset => 'Edit preset';

  @override
  String get presetName => 'Name';

  @override
  String get presetNameHint => 'As written in your notice';

  @override
  String get type => 'Type';

  @override
  String get typeThumb => 'Thumb';

  @override
  String get typePdf => 'PDF';

  @override
  String get dpiTag => 'DPI tag (optional)';

  @override
  String get dpiError => 'Use a DPI between 50 and 600.';

  @override
  String get pngHint =>
      'PNG can\'t be compressed to an exact size. Use JPEG if your portal has a tight KB limit.';

  @override
  String get nameRequired => 'Give this preset a name.';

  @override
  String get required => 'Enter a value.';

  @override
  String get edit => 'Edit';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get delete => 'Delete';

  @override
  String copyOf(String name) {
    return '$name copy';
  }

  @override
  String get presetDeleted => 'Preset deleted';

  @override
  String get presetSaved => 'Preset saved';

  @override
  String get myPresetsEmpty =>
      'Save sizes you use often. They stay on this phone.';

  @override
  String freeCount(int used, int limit) {
    return '$used of $limit free';
  }

  @override
  String limitReached(int limit) {
    return 'You\'ve used your $limit free presets.';
  }

  @override
  String moreOptions(String name) {
    return 'More options for $name';
  }

  @override
  String get proName => 'Speco Pro';

  @override
  String get proBody =>
      'No ads and unlimited custom presets. One payment, no subscription.';

  @override
  String buy(String price) {
    return 'Remove ads, $price';
  }

  @override
  String get buyNoPrice => 'Remove ads';

  @override
  String get pending => 'Waiting for payment approval';

  @override
  String get owned => 'Ads removed. Thank you.';

  @override
  String get purchaseFailed =>
      'The payment didn\'t go through. You weren\'t charged.';

  @override
  String get storeDown =>
      'Connect to the internet once to buy or restore. After that, Pro works offline.';

  @override
  String get restore => 'Restore Purchases';

  @override
  String get restored => 'Purchase restored';

  @override
  String get notRestored => 'No purchase found on this store account.';

  @override
  String get notNow => 'Not now';

  @override
  String get history => 'Export history';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get hindi => 'Hindi';

  @override
  String get tamil => 'Tamil';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get adPrivacy => 'Ad privacy choices';

  @override
  String get aboutSpecs => 'About exam specs';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get licenses => 'Open-source licences';

  @override
  String get aboutSpecsBody =>
      'Presets are starting points gathered from exam guides. Portals change their rules, sometimes in the middle of a cycle.\n\nItems marked \"Check notice\" had sources that disagree. If your notice gives different numbers, open the preset and change the limits before you make the file.\n\nSpeco is not connected to any exam body or government department.';

  @override
  String get historyEmpty => 'Files you save or share will show here.';

  @override
  String get clearAll => 'Clear all';

  @override
  String get clearAllTitle => 'Clear export history?';

  @override
  String get clearAllBody => 'Copies you saved to your phone are kept.';

  @override
  String get historyDeleted => 'Removed from history. Saved copies are kept.';

  @override
  String get exportAgain => 'Export again';

  @override
  String get fileMissing => 'This file is no longer in history storage.';

  @override
  String get apply => 'Apply';

  @override
  String get search => 'Search';

  @override
  String get openPrivacy => 'How your files are handled';

  @override
  String get back => 'Back';

  @override
  String get closeLabel => 'Close';

  @override
  String kbLimitSemantics(String value, String min, String max) {
    return '$value KB. Allowed $min to $max KB.';
  }

  @override
  String get ad => 'Ad';

  @override
  String get leaveTitle => 'Leave without saving?';

  @override
  String get leaveBody => 'This file isn\'t saved or shared yet.';

  @override
  String get leave => 'Leave';

  @override
  String get stay => 'Stay';

  @override
  String get discardPdfTitle => 'Discard this PDF?';

  @override
  String get discardPdfBody => 'The pages you added will be removed.';

  @override
  String get checkingStore => 'Checking your purchases';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Speco'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Exact exam photo & PDF specs'**
  String get tagline;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search SSC, UPSC, IBPS...'**
  String get searchHint;

  /// No description provided for @privacyEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get privacyEyebrow;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your files stay on this phone'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Photos and PDFs are never uploaded'**
  String get privacyBody;

  /// No description provided for @privacyDetail.
  ///
  /// In en, this message translates to:
  /// **'Speco resizes, cleans and merges your files on this phone. Your photos, signatures and PDFs are never sent anywhere.'**
  String get privacyDetail;

  /// No description provided for @privacyAds.
  ///
  /// In en, this message translates to:
  /// **'The free version shows ads, and those use the internet. The ad service never gets your files.'**
  String get privacyAds;

  /// No description provided for @readPolicy.
  ///
  /// In en, this message translates to:
  /// **'Read the privacy policy'**
  String get readPolicy;

  /// No description provided for @quickTools.
  ///
  /// In en, this message translates to:
  /// **'Quick tools'**
  String get quickTools;

  /// No description provided for @resizePhoto.
  ///
  /// In en, this message translates to:
  /// **'Resize Photo'**
  String get resizePhoto;

  /// No description provided for @cleanSignatureTool.
  ///
  /// In en, this message translates to:
  /// **'Clean Signature'**
  String get cleanSignatureTool;

  /// No description provided for @mergePdf.
  ///
  /// In en, this message translates to:
  /// **'Merge to PDF'**
  String get mergePdf;

  /// No description provided for @customSize.
  ///
  /// In en, this message translates to:
  /// **'Custom Size'**
  String get customSize;

  /// No description provided for @popularExams.
  ///
  /// In en, this message translates to:
  /// **'Popular exams'**
  String get popularExams;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @recentExports.
  ///
  /// In en, this message translates to:
  /// **'Recent exports'**
  String get recentExports;

  /// No description provided for @removeAdsForever.
  ///
  /// In en, this message translates to:
  /// **'Remove Ads Forever'**
  String get removeAdsForever;

  /// No description provided for @onePayment.
  ///
  /// In en, this message translates to:
  /// **'One payment, no subscription'**
  String get onePayment;

  /// No description provided for @examPresets.
  ///
  /// In en, this message translates to:
  /// **'Exam presets'**
  String get examPresets;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get filterPhoto;

  /// No description provided for @filterSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get filterSignature;

  /// No description provided for @filterPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get filterPdf;

  /// No description provided for @filterMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get filterMine;

  /// No description provided for @checkNotice.
  ///
  /// In en, this message translates to:
  /// **'Check notice'**
  String get checkNotice;

  /// No description provided for @portalLive.
  ///
  /// In en, this message translates to:
  /// **'Portal takes photo live'**
  String get portalLive;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No preset for \"{query}\"'**
  String noResults(String query);

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Create one with the sizes from your notice.'**
  String get noResultsBody;

  /// No description provided for @createPreset.
  ///
  /// In en, this message translates to:
  /// **'Create preset'**
  String get createPreset;

  /// No description provided for @noMine.
  ///
  /// In en, this message translates to:
  /// **'No presets of your own yet'**
  String get noMine;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Exam specs may change between recruitment cycles; always verify dimensions and KB limits against the latest official notification before submitting.'**
  String get disclaimer;

  /// No description provided for @liveNotice.
  ///
  /// In en, this message translates to:
  /// **'This portal usually takes your photo live during the application, so you may not need to upload one.'**
  String get liveNotice;

  /// No description provided for @bothNotice.
  ///
  /// In en, this message translates to:
  /// **'You\'ll also take a live photo on the portal.'**
  String get bothNotice;

  /// No description provided for @dimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get dimensions;

  /// No description provided for @fileSize.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get fileSize;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @pageSize.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get pageSize;

  /// No description provided for @edited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get edited;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tips;

  /// No description provided for @changeLimits.
  ///
  /// In en, this message translates to:
  /// **'Change these limits'**
  String get changeLimits;

  /// No description provided for @changeLimitsHint.
  ///
  /// In en, this message translates to:
  /// **'If your notice says something different'**
  String get changeLimitsHint;

  /// No description provided for @width.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get width;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @minKb.
  ///
  /// In en, this message translates to:
  /// **'Min KB'**
  String get minKb;

  /// No description provided for @maxKb.
  ///
  /// In en, this message translates to:
  /// **'Max KB'**
  String get maxKb;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @saveAsPreset.
  ///
  /// In en, this message translates to:
  /// **'Save as my preset'**
  String get saveAsPreset;

  /// No description provided for @presetsUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} free presets used'**
  String presetsUsed(int used, int limit);

  /// No description provided for @presetsUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited presets'**
  String get presetsUnlimited;

  /// No description provided for @errMin.
  ///
  /// In en, this message translates to:
  /// **'Minimum must be lower than maximum.'**
  String get errMin;

  /// No description provided for @errSize.
  ///
  /// In en, this message translates to:
  /// **'Use a size between 16 and 6000 px.'**
  String get errSize;

  /// No description provided for @errMax.
  ///
  /// In en, this message translates to:
  /// **'Use a limit between 2 and 10,240 KB.'**
  String get errMax;

  /// No description provided for @atDpi.
  ///
  /// In en, this message translates to:
  /// **'= {size} px at {dpi} DPI'**
  String atDpi(String size, int dpi);

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @addPages.
  ///
  /// In en, this message translates to:
  /// **'Add pages'**
  String get addPages;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Use Gallery, or allow it in Settings.'**
  String get cameraDenied;

  /// No description provided for @photosDenied.
  ///
  /// In en, this message translates to:
  /// **'Photo access is off. Allow it in Settings to save here.'**
  String get photosDenied;

  /// No description provided for @lockedSize.
  ///
  /// In en, this message translates to:
  /// **'{size} px, locked'**
  String lockedSize(String size);

  /// No description provided for @rotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate 90 degrees'**
  String get rotate;

  /// No description provided for @adjust.
  ///
  /// In en, this message translates to:
  /// **'Zoom and straighten'**
  String get adjust;

  /// No description provided for @zoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get zoom;

  /// No description provided for @straighten.
  ///
  /// In en, this message translates to:
  /// **'Straighten'**
  String get straighten;

  /// No description provided for @strip.
  ///
  /// In en, this message translates to:
  /// **'Name and date strip'**
  String get strip;

  /// No description provided for @stripHint.
  ///
  /// In en, this message translates to:
  /// **'Only if your notice asks for it'**
  String get stripHint;

  /// No description provided for @stripName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get stripName;

  /// No description provided for @stripDate.
  ///
  /// In en, this message translates to:
  /// **'Photo date (DD-MM-YYYY)'**
  String get stripDate;

  /// No description provided for @stripTooLong.
  ///
  /// In en, this message translates to:
  /// **'This name is too long for the strip. Use a shorter form.'**
  String get stripTooLong;

  /// No description provided for @cleanSignature.
  ///
  /// In en, this message translates to:
  /// **'Clean signature'**
  String get cleanSignature;

  /// No description provided for @cleanHint.
  ///
  /// In en, this message translates to:
  /// **'Makes ink dark and paper white'**
  String get cleanHint;

  /// No description provided for @lighter.
  ///
  /// In en, this message translates to:
  /// **'Lighter'**
  String get lighter;

  /// No description provided for @darker.
  ///
  /// In en, this message translates to:
  /// **'Darker'**
  String get darker;

  /// No description provided for @holdOriginal.
  ///
  /// In en, this message translates to:
  /// **'Hold the image to see the original'**
  String get holdOriginal;

  /// No description provided for @inkUnclear.
  ///
  /// In en, this message translates to:
  /// **'Signature isn\'t clear. Move the slider or retake in better light.'**
  String get inkUnclear;

  /// No description provided for @choosePreset.
  ///
  /// In en, this message translates to:
  /// **'Choose preset'**
  String get choosePreset;

  /// No description provided for @choosePresetHint.
  ///
  /// In en, this message translates to:
  /// **'Sets the size and KB limit'**
  String get choosePresetHint;

  /// No description provided for @createFile.
  ///
  /// In en, this message translates to:
  /// **'Create file'**
  String get createFile;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get working;

  /// No description provided for @decreaseSize.
  ///
  /// In en, this message translates to:
  /// **'Smaller file'**
  String get decreaseSize;

  /// No description provided for @increaseSize.
  ///
  /// In en, this message translates to:
  /// **'Larger file'**
  String get increaseSize;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this edit?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @portalReady.
  ///
  /// In en, this message translates to:
  /// **'Portal Ready'**
  String get portalReady;

  /// No description provided for @overLimit.
  ///
  /// In en, this message translates to:
  /// **'Over limit'**
  String get overLimit;

  /// No description provided for @underLimit.
  ///
  /// In en, this message translates to:
  /// **'Under minimum'**
  String get underLimit;

  /// No description provided for @readyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to upload'**
  String get readyTitle;

  /// No description provided for @notReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Not ready yet'**
  String get notReadyTitle;

  /// No description provided for @matchesPreset.
  ///
  /// In en, this message translates to:
  /// **'Matches the {preset} preset, {range}'**
  String matchesPreset(String preset, String range);

  /// No description provided for @matchesEdited.
  ///
  /// In en, this message translates to:
  /// **'Fits the limits you chose, {range}'**
  String matchesEdited(String range);

  /// No description provided for @overBy.
  ///
  /// In en, this message translates to:
  /// **'{amount} KB over the {max} KB maximum'**
  String overBy(String amount, String max);

  /// No description provided for @underBy.
  ///
  /// In en, this message translates to:
  /// **'{amount} KB under the {min} KB minimum'**
  String underBy(String amount, String min);

  /// No description provided for @cantReach.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach {max} KB at this size. Smaller dimensions or a higher limit will work.'**
  String cantReach(String max);

  /// No description provided for @cantReachPdf.
  ///
  /// In en, this message translates to:
  /// **'Can\'t fit these pages in {max} KB. Remove pages or raise the limit.'**
  String cantReachPdf(String max);

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get before;

  /// No description provided for @after.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get after;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare before and after'**
  String get compare;

  /// No description provided for @sizeChange.
  ///
  /// In en, this message translates to:
  /// **'{before} to {after}'**
  String sizeChange(String before, String after);

  /// No description provided for @exact.
  ///
  /// In en, this message translates to:
  /// **'exact'**
  String get exact;

  /// No description provided for @matches.
  ///
  /// In en, this message translates to:
  /// **'matches'**
  String get matches;

  /// No description provided for @over.
  ///
  /// In en, this message translates to:
  /// **'over'**
  String get over;

  /// No description provided for @under.
  ///
  /// In en, this message translates to:
  /// **'under'**
  String get under;

  /// No description provided for @near.
  ///
  /// In en, this message translates to:
  /// **'near limit'**
  String get near;

  /// No description provided for @padded.
  ///
  /// In en, this message translates to:
  /// **'Filled to reach the {min} KB minimum. Image unchanged.'**
  String padded(String min);

  /// No description provided for @paddedPdf.
  ///
  /// In en, this message translates to:
  /// **'Filled to reach the {min} KB minimum. Pages unchanged.'**
  String paddedPdf(String min);

  /// No description provided for @enlarged.
  ///
  /// In en, this message translates to:
  /// **'This image is small. It was enlarged to {size} px and may look soft.'**
  String enlarged(String size);

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get fileName;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename file'**
  String get rename;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @addToPdf.
  ///
  /// In en, this message translates to:
  /// **'Add to PDF'**
  String get addToPdf;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @savedPhotos.
  ///
  /// In en, this message translates to:
  /// **'Saved to Photos'**
  String get savedPhotos;

  /// No description provided for @savedFile.
  ///
  /// In en, this message translates to:
  /// **'PDF saved'**
  String get savedFile;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @changeLimitsAction.
  ///
  /// In en, this message translates to:
  /// **'Change limits'**
  String get changeLimitsAction;

  /// No description provided for @chooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another image'**
  String get chooseAnother;

  /// No description provided for @cantOpen.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open this image'**
  String get cantOpen;

  /// No description provided for @cantOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Try a JPEG, PNG or HEIC.'**
  String get cantOpenBody;

  /// No description provided for @cantOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open this PDF. It may be damaged or need a password.'**
  String get cantOpenPdf;

  /// No description provided for @noSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough space to save. Free some space, then save again.'**
  String get noSpace;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the file. Try again.'**
  String get saveFailed;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share the file. Try again.'**
  String get shareFailed;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get somethingWrong;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @pdfPages.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =0{No pages yet} =1{1 page} other{{count} pages}}'**
  String pdfPages(int count);

  /// No description provided for @createPdf.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =0{Create PDF} =1{Create PDF, 1 page} other{Create PDF, {count} pages}}'**
  String createPdf(int count);

  /// No description provided for @addScans.
  ///
  /// In en, this message translates to:
  /// **'Photos or scans'**
  String get addScans;

  /// No description provided for @addPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF files'**
  String get addPdf;

  /// No description provided for @reorderHint.
  ///
  /// In en, this message translates to:
  /// **'Hold a page to reorder. PDF pages are converted to images so the file fits the KB limit.'**
  String get reorderHint;

  /// No description provided for @maxSizeKb.
  ///
  /// In en, this message translates to:
  /// **'Max size, KB'**
  String get maxSizeKb;

  /// No description provided for @otherSize.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherSize;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String page(int n);

  /// No description provided for @removePage.
  ///
  /// In en, this message translates to:
  /// **'Remove page {n}'**
  String removePage(int n);

  /// No description provided for @rotatePage.
  ///
  /// In en, this message translates to:
  /// **'Rotate page {n}'**
  String rotatePage(int n);

  /// No description provided for @pageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Page removed'**
  String get pageRemoved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @moveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get moveEarlier;

  /// No description provided for @moveLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get moveLater;

  /// No description provided for @hardToRead.
  ///
  /// In en, this message translates to:
  /// **'Text may be hard to read. Remove pages or raise the limit.'**
  String get hardToRead;

  /// No description provided for @previewNote.
  ///
  /// In en, this message translates to:
  /// **'This is exactly how your pages will look.'**
  String get previewNote;

  /// No description provided for @portrait.
  ///
  /// In en, this message translates to:
  /// **'{size} portrait'**
  String portrait(String size);

  /// No description provided for @upToKb.
  ///
  /// In en, this message translates to:
  /// **'up to {max} KB'**
  String upToKb(String max);

  /// No description provided for @rangeKb.
  ///
  /// In en, this message translates to:
  /// **'{range} KB'**
  String rangeKb(String range);

  /// No description provided for @readingPages.
  ///
  /// In en, this message translates to:
  /// **'Adding pages'**
  String get readingPages;

  /// No description provided for @mergeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add photos, scans or PDFs to start'**
  String get mergeEmpty;

  /// No description provided for @noPdfPreset.
  ///
  /// In en, this message translates to:
  /// **'Any PDF'**
  String get noPdfPreset;

  /// No description provided for @myPresets.
  ///
  /// In en, this message translates to:
  /// **'My presets'**
  String get myPresets;

  /// No description provided for @newPreset.
  ///
  /// In en, this message translates to:
  /// **'New preset'**
  String get newPreset;

  /// No description provided for @editPreset.
  ///
  /// In en, this message translates to:
  /// **'Edit preset'**
  String get editPreset;

  /// No description provided for @presetName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get presetName;

  /// No description provided for @presetNameHint.
  ///
  /// In en, this message translates to:
  /// **'As written in your notice'**
  String get presetNameHint;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @typeThumb.
  ///
  /// In en, this message translates to:
  /// **'Thumb'**
  String get typeThumb;

  /// No description provided for @typePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get typePdf;

  /// No description provided for @dpiTag.
  ///
  /// In en, this message translates to:
  /// **'DPI tag (optional)'**
  String get dpiTag;

  /// No description provided for @dpiError.
  ///
  /// In en, this message translates to:
  /// **'Use a DPI between 50 and 600.'**
  String get dpiError;

  /// No description provided for @pngHint.
  ///
  /// In en, this message translates to:
  /// **'PNG can\'t be compressed to an exact size. Use JPEG if your portal has a tight KB limit.'**
  String get pngHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give this preset a name.'**
  String get nameRequired;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Enter a value.'**
  String get required;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @copyOf.
  ///
  /// In en, this message translates to:
  /// **'{name} copy'**
  String copyOf(String name);

  /// No description provided for @presetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Preset deleted'**
  String get presetDeleted;

  /// No description provided for @presetSaved.
  ///
  /// In en, this message translates to:
  /// **'Preset saved'**
  String get presetSaved;

  /// No description provided for @myPresetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Save sizes you use often. They stay on this phone.'**
  String get myPresetsEmpty;

  /// No description provided for @freeCount.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} free'**
  String freeCount(int used, int limit);

  /// No description provided for @limitReached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used your {limit} free presets.'**
  String limitReached(int limit);

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options for {name}'**
  String moreOptions(String name);

  /// No description provided for @proName.
  ///
  /// In en, this message translates to:
  /// **'Speco Pro'**
  String get proName;

  /// No description provided for @proBody.
  ///
  /// In en, this message translates to:
  /// **'No ads and unlimited custom presets. One payment, no subscription.'**
  String get proBody;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Remove ads, {price}'**
  String buy(String price);

  /// No description provided for @buyNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Remove ads'**
  String get buyNoPrice;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment approval'**
  String get pending;

  /// No description provided for @owned.
  ///
  /// In en, this message translates to:
  /// **'Ads removed. Thank you.'**
  String get owned;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment didn\'t go through. You weren\'t charged.'**
  String get purchaseFailed;

  /// No description provided for @storeDown.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet once to buy or restore. After that, Pro works offline.'**
  String get storeDown;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restore;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Purchase restored'**
  String get restored;

  /// No description provided for @notRestored.
  ///
  /// In en, this message translates to:
  /// **'No purchase found on this store account.'**
  String get notRestored;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'Export history'**
  String get history;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get tamil;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @adPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adPrivacy;

  /// No description provided for @aboutSpecs.
  ///
  /// In en, this message translates to:
  /// **'About exam specs'**
  String get aboutSpecs;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String version(String v);

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licenses;

  /// No description provided for @aboutSpecsBody.
  ///
  /// In en, this message translates to:
  /// **'Presets are starting points gathered from exam guides. Portals change their rules, sometimes in the middle of a cycle.\n\nItems marked \"Check notice\" had sources that disagree. If your notice gives different numbers, open the preset and change the limits before you make the file.\n\nSpeco is not connected to any exam body or government department.'**
  String get aboutSpecsBody;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Files you save or share will show here.'**
  String get historyEmpty;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @clearAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear export history?'**
  String get clearAllTitle;

  /// No description provided for @clearAllBody.
  ///
  /// In en, this message translates to:
  /// **'Copies you saved to your phone are kept.'**
  String get clearAllBody;

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Removed from history. Saved copies are kept.'**
  String get historyDeleted;

  /// No description provided for @exportAgain.
  ///
  /// In en, this message translates to:
  /// **'Export again'**
  String get exportAgain;

  /// No description provided for @fileMissing.
  ///
  /// In en, this message translates to:
  /// **'This file is no longer in history storage.'**
  String get fileMissing;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @openPrivacy.
  ///
  /// In en, this message translates to:
  /// **'How your files are handled'**
  String get openPrivacy;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @kbLimitSemantics.
  ///
  /// In en, this message translates to:
  /// **'{value} KB. Allowed {min} to {max} KB.'**
  String kbLimitSemantics(String value, String min, String max);

  /// No description provided for @ad.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get ad;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get leaveTitle;

  /// No description provided for @leaveBody.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t saved or shared yet.'**
  String get leaveBody;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @discardPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this PDF?'**
  String get discardPdfTitle;

  /// No description provided for @discardPdfBody.
  ///
  /// In en, this message translates to:
  /// **'The pages you added will be removed.'**
  String get discardPdfBody;

  /// No description provided for @checkingStore.
  ///
  /// In en, this message translates to:
  /// **'Checking your purchases'**
  String get checkingStore;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'FarmWise';

  @override
  String get appTagline => 'ለእያንዳንዱ ሰብል መልስ አለ።';

  @override
  String get a00Checking => 'FarmWise እየተከፈተ ነው…';

  @override
  String get a00CheckingLabel => 'መግቢያዎ እየተረጋገጠ ነው';

  @override
  String get a00RetryMessage =>
      'መግቢያዎን ማረጋገጥ አልተቻለም። ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get a00TryAgain => 'እንደገና ይሞክሩ';

  @override
  String get signOut => 'ውጣ';

  @override
  String get a01Title => 'ይግቡ';

  @override
  String get a01Subtitle => 'የተመደበልዎትን ስልክ ቁጥርና የይለፍ ቃል ይጠቀሙ።';

  @override
  String get a01PhoneLabel => 'ስልክ ቁጥር';

  @override
  String get a01PhoneHint => 'ስልክ ቁጥር ያስገቡ';

  @override
  String get a01PasswordLabel => 'የይለፍ ቃል';

  @override
  String get a01PasswordHint => 'የይለፍ ቃል ያስገቡ';

  @override
  String get a01ShowPassword => 'የይለፍ ቃል አሳይ';

  @override
  String get a01HidePassword => 'የይለፍ ቃል ደብቅ';

  @override
  String get a01Submit => 'ይግቡ';

  @override
  String get a01PhoneRequired => 'ስልክ ቁጥርዎን ያስገቡ።';

  @override
  String get a01PasswordRequired => 'የይለፍ ቃልዎን ያስገቡ።';

  @override
  String get a01ErrorInvalid => 'ስልክ ቁጥሩ ወይም የይለፍ ቃሉ ትክክል አይደለም።';

  @override
  String get a01ErrorExpired => 'የመግቢያ ጊዜዎ አብቅቷል። ለመቀጠል እንደገና ይግቡ።';

  @override
  String get a01ErrorRateLimited =>
      'በጣም ብዙ ሙከራዎች ተደርገዋል። አንድ ደቂቃ ጠብቀው እንደገና ይሞክሩ።';

  @override
  String get a01ErrorUnavailable =>
      'FarmWiseን ማግኘት አልተቻለም። ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get a01ErrorUnsupported =>
      'ይህ መለያ መተግበሪያውን መጠቀም አይችልም። አስተባባሪዎን ያነጋግሩ።';

  @override
  String get a01ErrorUnknown => 'ችግር ተፈጥሯል። እንደገና ይሞክሩ።';

  @override
  String get mockModeLabel => 'የሙከራ ውሂብ';

  @override
  String get signOutDialogTitle => 'መውጣት ይፈልጋሉ?';

  @override
  String get signOutDialogBody => 'እንደገና ለመግባት ስልክ ቁጥርዎንና የይለፍ ቃልዎን ያስፈልግዎታል።';

  @override
  String get cancel => 'ሰርዝ';

  @override
  String get homePlaceholderFarmer =>
      'የገበሬ መነሻ ገጽ (F01) በሰብል ሪፖርት ባለቤት ተገንብቷል።';

  @override
  String get homePlaceholderExpert =>
      'የባለሙያ መነሻ ገጽ (E01) በባለሙያ ግምገማ ባለቤት ተገንብቷል።';

  @override
  String signedInAs(String role) {
    return 'እንደ $role ገብተዋል';
  }

  @override
  String get roleFarmer => 'ገበሬ';

  @override
  String get roleExpert => 'የኤክስቴንሽን ሰራተኛ';

  @override
  String get a01NewHere => 'ለFarmWise አዲስ ነዎት?';

  @override
  String get a01CreateAccount => 'መለያ ይፍጠሩ';

  @override
  String get a01ErrorPending => 'መለያዎ ማጽደቅን እየጠበቀ ነው። ቢሮዎ ካጸደቀው በኋላ መግባት ይችላሉ።';

  @override
  String get back => 'ተመለስ';

  @override
  String get a02Title => 'መለያዎን ይፍጠሩ';

  @override
  String get a02Subtitle => 'FarmWiseን እንዴት እንደሚጠቀሙ ይንገሩን።';

  @override
  String get a02Step => 'ደረጃ 1 ከ3፡ የመለያ ዓይነት';

  @override
  String get a02FarmerTitle => 'ገበሬ ነኝ';

  @override
  String get a02FarmerBody =>
      'የሰብል ችግሮችን በፎቶ ሪፖርት ያድርጉና ቀዳሚ ምላሽና የባለሙያ መልስ ያግኙ።';

  @override
  String get a02WorkerTitle => 'የኤክስቴንሽን ሰራተኛ ነኝ';

  @override
  String get a02WorkerBody => 'ከወረዳዎ የመጡ ጉዳዮችን ይገምግሙና ለገበሬዎች ይመልሱ።';

  @override
  String get a02WorkerNote => 'ከመግባትዎ በፊት ማጽደቅ ያስፈልጋል';

  @override
  String get a02Continue => 'ቀጥል';

  @override
  String get a02HaveAccount => 'ቀድሞውኑ መለያ አለዎት?';

  @override
  String get a02SignIn => 'ይግቡ';

  @override
  String get a03FarmerTitle => 'የገበሬ መለያ';

  @override
  String get a03WorkerTitle => 'የኤክስቴንሽን ሰራተኛ መለያ';

  @override
  String get a03Step => 'ደረጃ 2 ከ3';

  @override
  String get a03NameLabel => 'ሙሉ ስም';

  @override
  String get a03NameHint => 'ስምዎ';

  @override
  String get a03NameRequired => 'ስምዎን ያስገቡ።';

  @override
  String get a03WoredaLabel => 'ወረዳ';

  @override
  String get a03WorkerWoredaLabel => 'የተመደበ ወረዳ';

  @override
  String get a03WoredaHint => 'ወረዳዎን ይምረጡ';

  @override
  String get a03WoredaRequired => 'ወረዳዎን ይምረጡ።';

  @override
  String get a03WoredaRetry => 'እንደገና ሞክር';

  @override
  String get a03PasswordHint => 'የይለፍ ቃል ይፍጠሩ';

  @override
  String get a03PasswordHelper => 'ቢያንስ 8 ቁምፊዎችን ይጠቀሙ።';

  @override
  String get a03PasswordTooShort => 'ቢያንስ 8 ቁምፊዎችን ይጠቀሙ።';

  @override
  String get a03PhoneInvalid => 'ከ+251 በኋላ በ9 ወይም በ7 የሚጀምሩ 9 አሃዞችን ያስገቡ።';

  @override
  String get a03PhoneTaken => 'በዚህ ስልክ ቁጥር መለያ ቀድሞውኑ አለ። በምትኩ ይግቡ።';

  @override
  String get a03CreateFarmer => 'መለያ ፍጠር';

  @override
  String get a03SubmitWorker => 'ለማጽደቅ ላክ';

  @override
  String get a03Terms => 'መለያ በመፍጠርዎ በFarmWise ውሎች ይስማማሉ።';

  @override
  String get a04Title => 'ሁሉም ተዘጋጅቷል';

  @override
  String get a04Subtitle => 'የገበሬ መለያዎ ዝግጁ ነው።';

  @override
  String get a04Next => 'አሁን ማድረግ የሚችሉት';

  @override
  String get a04Item1Title => 'የሰብል ችግር ሪፖርት ያድርጉ';

  @override
  String get a04Item1Body => 'ፎቶ ያንሱና የሚያዩትን ይግለጹ።';

  @override
  String get a04Item2Title => 'ቀዳሚ መልስ ያግኙ';

  @override
  String get a04Item2Body => 'ከAI የሚሰጥ ቀዳሚ ግምገማ ነው እንጂ የመጨረሻ ምርመራ አይደለም።';

  @override
  String get a04Item3Title => 'ከባለሙያ መልስ ይስሙ';

  @override
  String get a04Item3Body => 'በወረዳዎ ያለ የኤክስቴንሽን ሰራተኛ ሊመልስልዎ ይችላል።';

  @override
  String get a04GoHome => 'ወደ መነሻ ሂድ';

  @override
  String get a05Title => 'ማጽደቅን እየጠበቀ ነው';

  @override
  String get a05Subtitle => 'መረጃዎን እያረጋገጥን ነው።';

  @override
  String get a05Next => 'ቀጥሎ ምን ይሆናል';

  @override
  String get a05Step1 => 'መረጃ ተልኳል';

  @override
  String get a05Step2 => 'ቢሮዎ የሰራተኛ መታወቂያዎንና ወረዳዎን ያረጋግጣል';

  @override
  String get a05Step3 => 'ገብተው ጉዳዮችን መገምገም ይችላሉ';

  @override
  String get a05Note => 'ጉዳዮችን ማየት የሚችሉት ከተፈቀደልዎ ወረዳ ብቻ ነው።';

  @override
  String get a05BackToSignIn => 'ወደ መግቢያ ተመለስ';

  @override
  String get a03RegionLabel => 'ክልል';

  @override
  String get a03RegionHint => 'ክልልዎን ይምረጡ';

  @override
  String get a03RegionRequired => 'ክልልዎን ይምረጡ።';

  @override
  String get a03ZoneLabel => 'ዞን';

  @override
  String get a03ZoneHint => 'ዞንዎን ይምረጡ';

  @override
  String get a03ZoneRequired => 'ዞንዎን ይምረጡ።';

  @override
  String get a03AreasLoadFailed => 'ዝርዝሩን መጫን አልተቻለም። ግንኙነትዎን ያረጋግጡ።';

  @override
  String get a03Search => 'ፈልግ';

  @override
  String get a03NoMatches => 'ተዛማጅ አልተገኘም። አጻጻፉን ያረጋግጡ።';

  @override
  String get a03InviteRequired => 'የግብዣ ኮድዎን ያስገቡ።';

  @override
  String get a03InviteInvalid =>
      'ይህ የግብዣ ኮድ ትክክል አይደለም። ያረጋግጡት ወይም ከቢሮዎ አዲስ ይጠይቁ።';

  @override
  String get oSkip => 'ዝለል';

  @override
  String get oNext => 'ቀጣይ';

  @override
  String oProgress(int current, int total) {
    return 'ደረጃ $current ከ$total';
  }

  @override
  String get o1Title => 'በሰብልዎ ላይ ያለውን ችግር ያሳዩን';

  @override
  String get o1Body => 'የተጎዳውን ቅጠል ወይም ግንድ ግልጽ ፎቶ ያንሱና የሚያዩትን በአጭሩ ይጻፉ።';

  @override
  String get o1PhotoLabel => 'ገበሬ የበቆሎ ቅጠል ፎቶ ሲያነሳ';

  @override
  String get o1CardTitle => 'ፎቶ ታክሏል';

  @override
  String get o1CardBody => 'በቆሎ፣ የምሳሌ ሪፖርት';

  @override
  String get o2Title => 'ቀዳሚ መልስ ያግኙ';

  @override
  String get o2Body =>
      'AIአችን ስለ ፎቶው የመጀመሪያ ግምገማ ይሰጣል። መነሻ ነው እንጂ የመጨረሻ ምርመራ አይደለም።';

  @override
  String get o2PhotoLabel => 'ቡናማ ነጠብጣብ ያለበት የቲማቲም ቅጠል';

  @override
  String get o2CardLabel => 'ሊሆን የሚችል ችግር';

  @override
  String get o2CardResult => 'የምሳሌ ውጤት';

  @override
  String get o2CardConfidence => 'በቂ እርግጠኝነት';

  @override
  String get o3Title => 'በአቅራቢያዎ ካለ ባለሙያ መልስ ያግኙ';

  @override
  String get o3Body => 'በወረዳዎ ያለ የኤክስቴንሽን ሰራተኛ ጉዳይዎን ገምግሞ በመተግበሪያው ይመልስልዎታል።';

  @override
  String get o3PhotoLabel => 'የኤክስቴንሽን ሰራተኛ ከገበሬ ጋር የበቆሎ ቅጠል ሲመረምር';

  @override
  String get o3CardTitle => 'የኤክስቴንሽን ሰራተኛ';

  @override
  String get o3CardSubtitle => 'የእርስዎ ወረዳ';

  @override
  String get o3CardBody => 'እባክዎ በአቅራቢያዎ ካለ የኤክስቴንሽን ሰራተኛ ጋር የመስክ ምርመራ ያመቻቹ።';

  @override
  String get o3CreateAccount => 'መለያ ይፍጠሩ';

  @override
  String get o3HaveAccount => 'ቀድሞውኑ መለያ አለኝ';

  @override
  String get phoneHint => '9XX XXX XXX';

  @override
  String get phoneHelper => 'በ9 ወይም በ7 የሚጀምር የኢትዮጵያ ሞባይል ቁጥር።';

  @override
  String get phoneIncomplete => 'ከ+251 በኋላ ያሉትን 9 አሃዞች ያስገቡ።';

  @override
  String get a01CardTitle => 'እንኳን ደህና መጡ';

  @override
  String get a03DetailsTitle => 'መረጃዎ';

  @override
  String get a03DetailsBody => 'ይህንን መለያዎን ለማዘጋጀትና ከወረዳዎ ጋር ለማገናኘት እንጠቀምበታለን።';

  @override
  String get a03Continue => 'ቀጥል';

  @override
  String get a03InviteTitle => 'የግብዣ ኮድዎን ያስገቡ';

  @override
  String get a03InviteBody => 'ቢሮዎ ለእያንዳንዱ ሰራተኛ የራሱን ኮድ ይሰጣል። አንድ ጊዜ ብቻ ይሰራል።';

  @override
  String get a03InviteStep => 'ደረጃ 3 ከ3';

  @override
  String get a03InviteIncomplete => 'የግብዣ ኮድዎን 8 ቁምፊዎች ሁሉ ያስገቡ።';

  @override
  String get a03InviteSemantic => 'የግብዣ ኮድ፣ 8 ቁምፊዎች';

  @override
  String get a04CardTitle => 'መለያ ተፈጥሯል';

  @override
  String get a05CardTitle => 'ጥያቄ ተልኳል';

  @override
  String get a05CardSubtitle => 'ቢሮዎ ይፈትሸዋል';

  @override
  String get authFarmerPhotoLabel => 'ገበሬ ትኩስ ባቄላ ይዞ በማሳ ውስጥ ቆሞ';

  @override
  String get authWorkerPhotoLabel => 'የኤክስቴንሽን ሰራተኛ በማሳ ውስጥ ሰብሎችን ሲፈትሽ';

  @override
  String get f01Greeting => 'ሰላም';

  @override
  String get f01Prompt => 'በሰብልዎ ላይ ምን እየሆነ ነው?';

  @override
  String get f01HeroTitle => 'በአንድ ንክኪ ከፎቶ ወደ ባለሙያ';

  @override
  String get f01HeroBody => 'የችግሩን ፎቶ ይላኩ። ቀዳሚ መልስና ከወረዳዎ ምላሽ ያግኙ።';

  @override
  String get f01NewCropReport => 'አዲስ የሰብል ሪፖርት';

  @override
  String get f01ExpertReplied => 'ባለሙያ መልሷል';

  @override
  String f01CaseHasAnswer(String cropName, String reference) {
    return 'የእርስዎ $cropName ጉዳይ $reference መልስ አግኝቷል።';
  }

  @override
  String get f01RecentCases => 'የቅርብ ጊዜ ጉዳዮች';

  @override
  String get f01ViewAll => 'ሁሉንም ይመልከቱ';

  @override
  String get f01EmptyTitle => 'እስካሁን ምንም የሰብል ሪፖርት የለም';

  @override
  String get f01EmptyBody => 'በሰብልዎ ላይ ችግር ሲታይ ከላይ ካለው ካርድ ፎቶ ይላኩ።';

  @override
  String get f01LoadError => 'ጉዳዮችዎን መጫን አልተቻለም። ግንኙነትዎን ያረጋግጡ።';

  @override
  String get f01Retry => 'እንደገና ሞክር';

  @override
  String get navHome => 'መነሻ';

  @override
  String get navCases => 'ጉዳዮች';

  @override
  String get navAlerts => 'ማንቂያዎች';

  @override
  String get navAccount => 'መለያ';

  @override
  String get navNewReport => 'አዲስ ሪፖርት';

  @override
  String get f03Title => 'የእኔ ጉዳዮች';

  @override
  String f03FilterAll(int count) {
    return 'ሁሉም ($count)';
  }

  @override
  String get f03FilterWaiting => 'በመጠባበቅ ላይ';

  @override
  String get f03FilterAnswered => 'የተመለሰ';

  @override
  String get f03EmptyFiltered => 'በዚህ ማጣሪያ ውስጥ ገና ጉዳዮች የሉም።';

  @override
  String get f03SubmittedLabel => 'የተላከበት';

  @override
  String get f03StatusLabel => 'ሁኔታ';

  @override
  String get listSearchHint => 'በሰብል ስም ፈልግ';

  @override
  String get listSearchClear => 'ፍለጋውን አጽዳ';

  @override
  String get listSearchNoMatches => 'ለፍለጋዎ የሚዛመድ የለም።';

  @override
  String get listSearchNoMatchesBody =>
      'ሌላ የሰብል ስም ይሞክሩ። ፍለጋው የሚመለከተው አስቀድሞ የተጫኑ ጉዳዮችን ብቻ ነው።';

  @override
  String get f02Title => 'አዲስ የሰብል ሪፖርት';

  @override
  String get f02Subtitle => 'የተጎዳው ክፍል ፎቶ';

  @override
  String get f02StepArea => 'ቦታ';

  @override
  String get f02StepCrop => 'ሰብል';

  @override
  String get f02StepPhoto => 'ፎቶ';

  @override
  String get f02StepSymptoms => 'ምልክቶች';

  @override
  String get f02WoredaLabel => 'ወረዳ';

  @override
  String get f02WoredaHint => 'ወረዳ ይምረጡ';

  @override
  String get f02CropLabel => 'ሰብል';

  @override
  String get f02CropHint => 'ሰብል ይምረጡ';

  @override
  String get f02PhotoLabel => 'ፎቶ';

  @override
  String get f02AddPhoto => 'የሰብል ፎቶ ያክሉ';

  @override
  String get f02AddPhotoHint => 'ፎቶ ያንሱ ወይም ከጋለሪ ይምረጡ';

  @override
  String get f02PhotoGuidance => 'የተጎዳው ቦታ በግልጽ መታየቱን ያረጋግጡ።';

  @override
  String get f02PhotoPrivacy => 'ፎቶዎች ለጉዳይዎ ብቻ የተጠበቁ ናቸው።';

  @override
  String get f02TakePhoto => 'ፎቶ አንሳ';

  @override
  String get f02ChooseGallery => 'ከጋለሪ ምረጥ';

  @override
  String get f02ReplacePhoto => 'ቀይር';

  @override
  String get f02RemovePhoto => 'አስወግድ';

  @override
  String get f02SymptomsLabel => 'ምልክቶች';

  @override
  String get f02SymptomsHint => 'የሚያዩትን ይግለጹ';

  @override
  String get f02SubmitReport => 'ሪፖርት ላክ';

  @override
  String get f02SavingReport => 'ሪፖርትዎ እየተቀመጠ ነው…';

  @override
  String get f02UploadingPhoto => 'ፎቶ እየተጫነ ነው…';

  @override
  String get f02CheckingSaved => 'ሪፖርትዎ መቀመጡ እየተረጋገጠ ነው…';

  @override
  String get f02PhotoPendingBody => 'ሪፖርትዎ ተቀምጧል። ፎቶው ገና መጫን አለበት።';

  @override
  String get f02RetryUpload => 'ፎቶ መጫንን እንደገና ሞክር';

  @override
  String get f02ChooseWoredaError => 'ወረዳ ይምረጡ';

  @override
  String get f02ChooseCropError => 'ሰብል ይምረጡ';

  @override
  String get f02AddPhotoError => 'የሰብል ፎቶ ያክሉ';

  @override
  String get f02DescribeSymptomsError => 'ምልክቶቹን ይግለጹ';

  @override
  String get f02InvalidImageType => 'የJPEG ወይም PNG ፎቶ ይምረጡ።';

  @override
  String get f02ImageTooLarge => 'ይህ ፎቶ በጣም ትልቅ ነው። አነስ ያለ ምስል ይሞክሩ።';

  @override
  String get f02DiscardTitle => 'ይህ ሪፖርት ይሰረዝ?';

  @override
  String get f02DiscardBody => 'ያልተቀመጡ ለውጦችዎ ይጠፋሉ።';

  @override
  String get f02DiscardConfirm => 'አስወግድ';

  @override
  String get f02KeepEditing => 'ማስተካከል ቀጥል';

  @override
  String get f04TabOverview => 'አጠቃላይ እይታ';

  @override
  String get f04TabAiFeedback => 'የAI ግምገማ';

  @override
  String get f04TabExpert => 'ባለሙያ';

  @override
  String get f04StatusCheckingPhoto => 'ፎቶዎ እየተፈተሸ ነው';

  @override
  String get f04StatusPhotoNeeded => 'ፎቶ ገና ያስፈልጋል';

  @override
  String get f04StatusEarlyAnswer => 'ቀዳሚ መልስ ዝግጁ ነው';

  @override
  String get f04StatusSentToExpert => 'ለባለሙያ ተልኳል';

  @override
  String get f04StatusArrangingReview => 'ግምገማ እየተመቻቸ ነው';

  @override
  String get f04StatusExpertReplied => 'ባለሙያ መልሷል';

  @override
  String get f04StatusPhotoRequested => 'ግልጽ ፎቶ ያስፈልጋል';

  @override
  String get f04SendClearerPhoto => 'ግልጽ ፎቶ ይላኩ';

  @override
  String get f04ClearerPhotoBody =>
      'ባለሙያው ችግሩን በግልጽ ማየት አልቻለም። የቀረበና ግልጽ ፎቶ ይላኩ፤ ወደ ባለሙያው ይመለሳል።';

  @override
  String get f04SendingClearerPhoto => 'ፎቶ እየተላከ ነው…';

  @override
  String get f04ClearerPhotoError => 'ፎቶው መላክ አልተቻለም። እንደገና ይሞክሩ።';

  @override
  String get f04CheckingPhotoBody => 'ሪፖርትዎ ተቀምጧል። ለአዲስ መረጃ እንደገና ይመልከቱ።';

  @override
  String get f04Refresh => 'አድስ';

  @override
  String get f04PreliminaryHeading => 'ቀዳሚ የAI ግምገማ';

  @override
  String get f04EarlierAiHeading => 'ቀደም ያለ የAI ግምገማ';

  @override
  String get f04EarlyAssessmentNote => 'ይህ ቀዳሚ ግምገማ ነው እንጂ የተረጋገጠ ምርመራ አይደለም።';

  @override
  String f04ConfidenceLabel(int percent) {
    return 'እርግጠኝነት፡ $percent%';
  }

  @override
  String get f04AiUncertain => 'ስለዚህ ፎቶ እርግጠኛ አይደለንም።';

  @override
  String get f04AiUnsupported => 'ይህ ሰብል ወይም ምስል ገና አይደገፍም።';

  @override
  String get f04AiFailedTitle => 'ይህን ፎቶ መፈተሽ አልተቻለም።';

  @override
  String get f04AiFailedSaved => 'ሪፖርትዎ ተቀምጧል።';

  @override
  String get f04ArrangingReview => 'የባለሙያ ግምገማ እያመቻቸን ነው።';

  @override
  String get f04SentToExpertBody =>
      'በወረዳዎ ያለ የኤክስቴንሽን ሰራተኛ ሪፖርትዎን ሊገመግመው ይችላል። መልስ ለማየት እንደገና ይመልከቱ።';

  @override
  String get f04YourDescription => 'የእርስዎ መግለጫ';

  @override
  String get f04RequestExpertReview => 'የባለሙያ ግምገማ ጠይቅ';

  @override
  String get f04RequestingReview => 'ግምገማ እየተጠየቀ ነው…';

  @override
  String get f04ExtensionWorker => 'የኤክስቴንሽን ሰራተኛ';

  @override
  String get f04ActionAdvice => 'ምክር';

  @override
  String get f04ActionClearerPhoto => 'ግልጽ ፎቶ ይጠይቁ';

  @override
  String get f04NoExpertReplyYet => 'እስካሁን የባለሙያ መልስ የለም።';

  @override
  String get f04NoAiFeedbackYet => 'እስካሁን ቀዳሚ የAI ግምገማ የለም።';

  @override
  String get f04UnavailableTitle => 'ይህ ጉዳይ አይገኝም';

  @override
  String get f04UnavailableBody => 'ተሰርዞ ሊሆን ይችላል ወይም የሌላ መለያ ሊሆን ይችላል።';

  @override
  String get f04BackToCases => 'ወደ ጉዳዮች ተመለስ';

  @override
  String get f02PickerUnavailable => 'በዚህ መሳሪያ ላይ ካሜራ ወይም ጋለሪ አይገኝም።';

  @override
  String get f04PossibleIssue => 'ሊሆን የሚችል ችግር';

  @override
  String get f04HowSure => 'እርግጠኝነት';

  @override
  String get f04ConfidenceLow => 'ዝቅተኛ እርግጠኝነት';

  @override
  String get f04ConfidenceFair => 'በቂ እርግጠኝነት';

  @override
  String get f04ConfidenceHigh => 'ከፍተኛ እርግጠኝነት';

  @override
  String get f04ConfidenceHint => 'የAI አገልግሎቱ ሲመልስ ብቻ ይታያል።';

  @override
  String get f04NextStepsHeading => 'አሁን ማድረግ የሚችሉት';

  @override
  String get f04NextStepNearby => 'በአቅራቢያ ያሉ ተክሎችን ለተመሳሳይ ምልክቶች ይፈትሹ።';

  @override
  String get f04NextStepExpert => 'በወረዳዎ ያለ ባለሙያ እንዲያረጋግጥ ይጠይቁ።';

  @override
  String get f04EditDescription => 'መግለጫውን አርትዕ';

  @override
  String get f04DeleteReport => 'ሪፖርቱን ሰርዝ';

  @override
  String get f04DeleteTitle => 'ይህን ሪፖርት መሰረዝ ይፈልጋሉ?';

  @override
  String get f04DeleteBody => 'ሪፖርቱ እና ፎቶው ይወገዳሉ። ይህ መመለስ አይቻልም።';

  @override
  String get f04DeleteConfirm => 'ሰርዝ';

  @override
  String get f04SaveDescription => 'አስቀምጥ';

  @override
  String get f04EditDeleteLocked =>
      'የግብርና ባለሙያ ሪፖርቱን ከፍቷል፣ ስለዚህ መቀየር ወይም መሰረዝ አይቻልም።';

  @override
  String get f04EditDeleteFailed => 'አልተሳካም። ግንኙነትዎን ይፈትሹና እንደገና ይሞክሩ።';

  @override
  String get f04EditDeleteHint =>
      'የግብርና ባለሙያ እስኪከፍተው ድረስ ሪፖርቱን ማርትዕ ወይም መሰረዝ ይችላሉ።';

  @override
  String get f04PhotosHeading => 'ፎቶዎች';

  @override
  String get f04AddPhoto => 'ፎቶ ጨምር';

  @override
  String get f04PhotoCount =>
      'እስከ 5 ፎቶዎች መጨመር ይችላሉ። የመጀመሪያው ፎቶ በAI ይፈተሻል፤ ተጨማሪ ፎቶዎች ለግብርና ባለሙያው ይረዳሉ።';

  @override
  String get f04AddPhotoFailed => 'ፎቶውን መጨመር አልተቻለም። ግንኙነትዎን ይፈትሹና እንደገና ይሞክሩ።';

  @override
  String get f04PhotoLimitReached => 'ሪፖርቱ አስቀድሞ 5 ፎቶዎች አሉት።';

  @override
  String get signOutStaySignedIn => 'እንደገቡ ይቆዩ';

  @override
  String get e01Title => 'የባለሙያ ዳሽቦርድ';

  @override
  String get e01Pending => 'በመጠባበቅ ላይ';

  @override
  String get e01Answered => 'የተመለሰ';

  @override
  String get e01OpenQueue => 'ወረፋ ክፈት';

  @override
  String get e01LoadError => 'የተመሩ ጉዳዮችን መጫን አልተቻለም።';

  @override
  String get e02Title => 'የተመሩ ጉዳዮች';

  @override
  String get e02EmptyTitle => 'እስካሁን ምንም የተመሩ ጉዳዮች የሉም';

  @override
  String get e02EmptyBody => 'ከወረዳዎ የመጡ ጉዳዮች እዚህ ይታያሉ።';

  @override
  String get e03Preliminary => 'ቀዳሚ የAI ግምገማ';

  @override
  String get e03NoAssessment => 'ምንም ቀዳሚ ግምገማ የለም።';

  @override
  String get e03ReferralReason => 'የተመራበት ምክንያት';

  @override
  String get e03FarmerRequested => 'ገበሬው የባለሙያ ግምገማ ጠይቋል።';

  @override
  String get e03ReasonUnknown => 'ለባለሙያ ግምገማ ተመርቷል።';

  @override
  String get e03SendError => 'መልስዎን መላክ አልተቻለም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get e03SendConflict => 'ይህ የተመራ ጉዳይ ቀድሞውኑ መልስ አለው።';

  @override
  String get e03Title => 'መልስ';

  @override
  String get e03Symptoms => 'ምልክቶች';

  @override
  String get e03Advice => 'ምክር';

  @override
  String get e03ClearerPhoto => 'ግልጽ ፎቶ ይጠይቁ';

  @override
  String get e03MessageLabel => 'መልእክት';

  @override
  String get e03MessageRequired => 'ከመላክዎ በፊት መልእክት ይጻፉ።';

  @override
  String get e03Send => 'መልስ ላክ';

  @override
  String get e03Sending => 'እየተላከ ነው…';

  @override
  String get e03Sent => 'መልስ ተልኳል';

  @override
  String get e03UnavailableTitle => 'ይህ የተመራ ጉዳይ አይገኝም';

  @override
  String get navReports => 'ሪፖርቶች';

  @override
  String get e01OpenReports => 'ሪፖርቶችን ይመልከቱ';

  @override
  String get e01SummaryHeading => 'የጉዳይ ማጠቃለያ (ያለፉት 30 ቀናት)';

  @override
  String get e04Title => 'ሪፖርቶች';

  @override
  String get e04FilterButton => 'አጣራ';

  @override
  String get e04AssignedWoreda => 'የተመደበ ወረዳ ጉዳዮች';

  @override
  String get e04KpiPending => 'በመጠባበቅ ላይ';

  @override
  String get e04KpiAnswered => 'የተመለሰ';

  @override
  String get e04KpiAvgReply => 'አማካይ መልስ';

  @override
  String get e04CropsHeading => 'ጉዳዮች በሰብል';

  @override
  String e04MatchingCases(int count) {
    return 'ተዛማጅ ጉዳዮች ($count)';
  }

  @override
  String get e04OneCase => '1 ጉዳይ';

  @override
  String e04ManyCases(int count) {
    return '$count ጉዳዮች';
  }

  @override
  String get e04LoadMore => 'ተጨማሪ ጫን';

  @override
  String get e04ExportExcel => 'ወደ Excel አውጣ';

  @override
  String get e04Exporting => 'ሰንጠረዥ እየተዘጋጀ ነው…';

  @override
  String get e04StatusAll => 'ሁሉም';

  @override
  String get e04StatusReferred => 'በመጠባበቅ ላይ';

  @override
  String get e04StatusAnswered => 'የተመለሰ';

  @override
  String get e04StatusSubmitted => 'የተላከ';

  @override
  String get e04StatusAssessed => 'የተገመገመ';

  @override
  String e04ReplyDuration(String duration) {
    return 'መልስ፡ $duration';
  }

  @override
  String get e04FilterTitle => 'ሪፖርቶችን አጣራ';

  @override
  String get e04FromDateLabel => 'ከቀን';

  @override
  String get e04ToDateLabel => 'እስከ ቀን';

  @override
  String get e04StatusFilterLabel => 'የጉዳይ ሁኔታ';

  @override
  String get e04InvalidDateRange => 'የመጨረሻው ቀን ከመጀመሪያው ቀን ሊቀድም አይችልም።';

  @override
  String get e04ApplyFilters => 'ማጣሪያዎችን ተግብር';

  @override
  String get e04ResetFilters => 'ማጣሪያዎችን ዳግም አስጀምር';

  @override
  String get e04EmptyTitle => 'ተዛማጅ ጉዳዮች የሉም';

  @override
  String get e04EmptyBody => 'በወረዳዎ ከተመረጡት ቀናትና ሁኔታ ጋር የሚዛመዱ ጉዳዮች የሉም።';

  @override
  String get e04LoadErrorTitle => 'ሪፖርቶችን መጫን አልተቻለም';

  @override
  String get e04LoadErrorBody => 'ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get e04AccessDeniedBody =>
      'የወረዳ ሪፖርቶችን ማየት የሚችሉት የተመደቡ የኤክስቴንሽን ሰራተኞች ብቻ ናቸው።';

  @override
  String get e04ExportReadyTitle => 'ሰንጠረዡ ዝግጁ ነው';

  @override
  String e04ExportReadyBody(int count) {
    return 'የተጣራው የጉዳይ ሪፖርትዎ ($count ጉዳዮች) በመተግበሪያ መሸጎጫ ተቀምጧል።';
  }

  @override
  String get e04ShareFile => 'ፋይል አጋራ';

  @override
  String get e04Done => 'ተከናውኗል';

  @override
  String get e04ExportFailed =>
      'ሰንጠረዡን ማውጣት አልተቻለም። ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get e04ShareFailed => 'በዚህ መሳሪያ ላይ የማጋሪያ መስኮቱን መክፈት አልተቻለም።';

  @override
  String e04FileSavedBanner(String path) {
    return 'በ$path ተቀምጧል';
  }

  @override
  String get f05Title => 'ማሳወቂያዎች';

  @override
  String f05UnreadCount(int count) {
    return '$count ያልተነበበ';
  }

  @override
  String get f05FilterAll => 'ሁሉም';

  @override
  String f05FilterUnread(int count) {
    return 'ያልተነበቡ ($count)';
  }

  @override
  String get f05Today => 'ዛሬ';

  @override
  String get f05ExpertReplied => 'ባለሙያ መልሷል';

  @override
  String get f05New => 'አዲስ';

  @override
  String get f05Footer => 'እዚህ የሚታዩት የባለሙያ መልሶች ብቻ ናቸው።';

  @override
  String get f05EmptyTitle => 'እስካሁን ምንም ማሳወቂያ የለም';

  @override
  String get f05EmptyBody => 'የባለሙያ መልሶች እዚህ ይታያሉ።';

  @override
  String get f05ViewCases => 'ጉዳዮቼን ይመልከቱ';

  @override
  String get f05LoadError => 'ማሳወቂያዎችን መጫን አልተቻለም። ግንኙነትዎን ያረጋግጡ።';

  @override
  String get f05Retry => 'እንደገና ሞክር';

  @override
  String get f05Unread => 'ያልተነበበ';

  @override
  String get listLoadMore => 'ተጨማሪ ጫን';

  @override
  String get listLoadMoreError => 'ተጨማሪ መጫን አልተቻለም። ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get languageLabel => 'ቋንቋ';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get languageAfaanOromo => 'Afaan Oromoo';

  @override
  String get langScreenTitle => 'ቋንቋዎን ይምረጡ';

  @override
  String get langScreenSubtitle => 'ይህን በኋላ በመተግበሪያው ውስጥ መቀየር ይችላሉ።';

  @override
  String get langContinue => 'ቀጥል';

  @override
  String get langEnglishSub => 'እንግሊዝኛ';

  @override
  String get langAmharicSub => 'አማርኛ';

  @override
  String get langOromoSub => 'አፋን ኦሮሞ';

  @override
  String get navReview => 'ግምገማ';

  @override
  String e01AssignedArea(String area) {
    return 'የተመደበ አካባቢ፦ $area';
  }

  @override
  String get e01WaitingForYou => 'እርስዎን በመጠባበቅ ላይ';

  @override
  String get e01ThisPeriod => 'በዚህ ጊዜ';

  @override
  String get e01AnsweredCases => 'የተመለሱ ጉዳዮች';

  @override
  String get e01ReviewCases => 'ጉዳዮችን ገምግም';

  @override
  String get e01LatestPending => 'የቅርብ ጊዜ በመጠባበቅ ላይ';

  @override
  String get e01NoPendingCases => 'ግምገማ የሚጠብቅ ጉዳይ የለም።';

  @override
  String get e01OpenReportsLink => 'ሪፖርቶችን ክፈት';

  @override
  String get e02Heading => 'ጉዳዮችን ገምግም';

  @override
  String get e02PendingReview => 'ግምገማ በመጠባበቅ ላይ';

  @override
  String get e02ReferredLabel => 'የተመራ';

  @override
  String get e02ReasonLabel => 'ምክንያት';

  @override
  String get e02ReasonAiUncertain => 'AI እርግጠኛ አይደለም';

  @override
  String get e02ReasonAiUnsupported => 'AI አይደግፍም';

  @override
  String get e02ReasonAiFailed => 'AI አይገኝም';

  @override
  String get e02ReasonFarmerRequested => 'ገበሬው ጠይቋል';

  @override
  String get e02EmptyPendingTitle => 'ግምገማ የሚጠብቅ ጉዳይ የለም።';

  @override
  String get e02EmptyPendingBody => 'ከወረዳዎ የሚመጡ አዳዲስ የተመሩ ጉዳዮች እዚህ ይታያሉ።';

  @override
  String get e02EmptyAnsweredTitle => 'እስካሁን የተመለሰ ጉዳይ የለም';

  @override
  String get e02EmptyAnsweredBody => 'መልስ የሰጡባቸው ጉዳዮች እዚህ ይታያሉ።';

  @override
  String get e03PreliminaryOutcome => 'ቀዳሚ የAI ውጤት';

  @override
  String get e03ReplyToFarmer => 'ለገበሬው መልስ ይስጡ';

  @override
  String get e03ResponseType => 'የመልስ አይነት';

  @override
  String get e03ChooseResponseType => 'የመልስ አይነት ይምረጡ';

  @override
  String get e03MessageHint => 'መልስዎን ይጻፉ';

  @override
  String get e03MessageHelper => 'ቀጣዩን እርምጃ በግልጽ ቋንቋ ያብራሩ።';

  @override
  String e03ReferralSummaryLine(String reason, String symptoms) {
    return 'የተመራበት ምክንያት፦ $reason። ገበሬው ያለው፦ $symptoms';
  }

  @override
  String get e03SentHeading => 'መልስ ተልኳል።';

  @override
  String get e03SentSubtitle => 'ገበሬው በመተግበሪያው ውስጥ ያየዋል።';

  @override
  String get e03YourReply => 'የእርስዎ መልስ';

  @override
  String e03SentMeta(String action, String timestamp) {
    return '$action፣ ተልኳል $timestamp';
  }

  @override
  String get e03BackToQueue => 'ወደ ወረፋው ተመለስ';

  @override
  String get e03ViewDashboard => 'ዳሽቦርድ ይመልከቱ';

  @override
  String get e03ReviewCaseSubtitle => 'ጉዳዩን ገምግም';

  @override
  String get e04WaitingShort => 'በመጠባበቅ ላይ';

  @override
  String e04StatusPill(String status) {
    return 'ሁኔታ፦ $status';
  }

  @override
  String get f06Title => 'መለያ';

  @override
  String get f06RoleFarmer => 'አርሶ አደር';

  @override
  String get e05RoleWorker => 'የኤክስቴንሽን ባለሙያ';

  @override
  String get f06EditProfile => 'መገለጫ አስተካክል';

  @override
  String get f06SectionProfile => 'መገለጫ';

  @override
  String get f06SectionSettings => 'ቅንብሮች';

  @override
  String get f06FullName => 'ሙሉ ስም';

  @override
  String get f06Phone => 'ስልክ ቁጥር';

  @override
  String get f06Woreda => 'ወረዳ';

  @override
  String get f06NoWoreda => 'ገና አልተመደበም';

  @override
  String get e05StaffId => 'የሰራተኛ መታወቂያ';

  @override
  String get e05StaffIdMissing => 'ገና አልተሰጠም';

  @override
  String get e05AssignedWoreda => 'የተመደቡበት ወረዳ (በቢሮዎ የተወሰነ)';

  @override
  String get f06Language => 'ቋንቋ';

  @override
  String get f06Password => 'የይለፍ ቃል';

  @override
  String get f06ChangePassword => 'የይለፍ ቃል ቀይር';

  @override
  String get f06LoadError => 'መለያዎን መጫን አልተቻለም';

  @override
  String get f06LoadErrorBody => 'ግንኙነትዎን አረጋግጠው እንደገና ይሞክሩ።';

  @override
  String get f06Retry => 'እንደገና ሞክር';

  @override
  String get sheetClose => 'ዝጋ';

  @override
  String get f07Title => 'መገለጫ አስተካክል';

  @override
  String get f07NameRequired => 'ስምዎን ያስገቡ።';

  @override
  String get f07PhoneHint => 'ስልክ ቁጥር ያስገቡ';

  @override
  String get f07WoredaHelper => 'አዲስ ሪፖርቶችዎ የሚላኩበትን ቦታ ይቀይራል።';

  @override
  String get f07ChooseRegion => 'ክልል ይምረጡ';

  @override
  String get f07ChooseZone => 'ዞን ይምረጡ';

  @override
  String get f07ChooseWoreda => 'ወረዳ ይምረጡ';

  @override
  String get f07Save => 'ለውጦችን አስቀምጥ';

  @override
  String get f07Saved => 'መገለጫው ተዘምኗል።';

  @override
  String get f07PhoneTaken => 'ይህ ስልክ ቁጥር በሌላ መለያ ጥቅም ላይ ውሏል።';

  @override
  String get f07SaveError => 'ለውጦችዎን ማስቀመጥ አልተቻለም። ግንኙነትዎን አረጋግጠው እንደገና ይሞክሩ።';

  @override
  String get e06StaffIdLabel => 'የሰራተኛ መታወቂያ';

  @override
  String get e06WoredaLabel => 'የተመደቡበት ወረዳ';

  @override
  String get e06OfficeHelper => 'የሰራተኛ መታወቂያዎን ወይም ወረዳዎን ለመቀየር ቢሮዎን ይጠይቁ።';

  @override
  String get f08Title => 'የይለፍ ቃል ቀይር';

  @override
  String get f08Current => 'የአሁኑ የይለፍ ቃል';

  @override
  String get f08CurrentHint => 'የአሁኑን የይለፍ ቃል ያስገቡ';

  @override
  String get f08New => 'አዲስ የይለፍ ቃል';

  @override
  String get f08NewHint => 'አዲስ የይለፍ ቃል ይፍጠሩ';

  @override
  String get f08NewHelper => 'ቢያንስ 8 ቁምፊዎችን ይጠቀሙ።';

  @override
  String get f08Confirm => 'አዲሱን የይለፍ ቃል ያረጋግጡ';

  @override
  String get f08ConfirmHint => 'እንደገና ያስገቡት';

  @override
  String get f08Submit => 'የይለፍ ቃል አዘምን';

  @override
  String get f08Updated => 'የይለፍ ቃሉ ተዘምኗል።';

  @override
  String get f08CurrentRequired => 'የአሁኑን የይለፍ ቃልዎን ያስገቡ።';

  @override
  String get f08TooShort => 'ቢያንስ 8 ቁምፊዎችን ይጠቀሙ።';

  @override
  String get f08Mismatch => 'የይለፍ ቃሎቹ አይመሳሰሉም።';

  @override
  String get f08CurrentWrong => 'የአሁኑ የይለፍ ቃልዎ ትክክል አይደለም።';

  @override
  String get f08SameAsCurrent => 'እዚህ ያልተጠቀሙበትን የይለፍ ቃል ይምረጡ።';

  @override
  String get f08Error => 'የይለፍ ቃልዎን ማዘመን አልተቻለም። ግንኙነትዎን አረጋግጠው እንደገና ይሞክሩ።';

  @override
  String get f09Title => 'ቋንቋ';

  @override
  String get f09Save => 'አስቀምጥ';

  @override
  String get pushReplyTitle => 'ባለሙያ መልስ ሰጥቷል';

  @override
  String get pushReplyBody => 'ለሰብል ሪፖርትዎ መልስ አለ።';

  @override
  String get pushChannelName => 'የባለሙያ መልሶች';

  @override
  String get pushChannelDescription => 'ባለሙያ ለሰብል ሪፖርትዎ ሲመልስ።';

  @override
  String get e04SummaryChartHeading => 'የጉዳዮች ማጠቃለያ';

  @override
  String get e04SummaryChartNote => 'በዚህ ጊዜ ውስጥ በመጠበቅ ላይ ያሉ እና የተመለሱ ጉዳዮች ድርሻ።';

  @override
  String get e04AvgReplyScale => 'የአማካይ ምላሽ አሞሌ እስከ 2 ቀናት ተመዝኗል።';

  @override
  String get f04PhotoZoom => 'ፎቶውን አጉላ';

  @override
  String get f04PhotoZoomHint => 'ለማጉላት ጣቶችዎን ይለያዩ ወይም ሁለት ጊዜ ይንኩ';

  @override
  String get f02SwitchCamera => 'ካሜራ ቀይር';

  @override
  String get a01ForgotPassword => 'የይለፍ ቃል ረስተዋል?';

  @override
  String get a06Title => 'የይለፍ ቃልዎን እንደገና ያዘጋጁ';

  @override
  String get a06Subtitle => 'ይህ ስልክ ቁጥር ከተመዘገበ የ6 አሃዝ ኮድ በSMS እንልካለን።';

  @override
  String get a06SendCode => 'ኮድ ላክ';

  @override
  String get a06CodeSent => 'ይህ ስልክ ቁጥር ከተመዘገበ ኮድ በSMS ተልኳል። ከታች ያስገቡት።';

  @override
  String get a06CodeLabel => 'የSMS ኮድ';

  @override
  String get a06CodeHint => 'የ6 አሃዝ ኮድ';

  @override
  String get a06CodeRequired => 'የ6 አሃዝ ኮዱን ያስገቡ።';

  @override
  String get a06Submit => 'አዲስ የይለፍ ቃል አዘጋጅ';

  @override
  String get a06Done => 'የይለፍ ቃል ተዘምኗል። በአዲሱ የይለፍ ቃልዎ ይግቡ።';

  @override
  String get a06InvalidCode => 'ኮዱ ትክክል አይደለም። አዲስ ኮድ ጠይቀው እንደገና ይሞክሩ።';

  @override
  String get a06Error =>
      'የይለፍ ቃልዎን እንደገና ማዘጋጀት አልተቻለም። ግንኙነትዎን አረጋግጠው እንደገና ይሞክሩ።';

  @override
  String get a06Resend => 'አዲስ ኮድ ላክ';

  @override
  String get a06BackToSignIn => 'ወደ መግቢያ ተመለስ';

  @override
  String get e03CorrectAiTitle => 'የAI ግብረ መልስ አርም';

  @override
  String get e03CorrectAiQuestion => 'የAI ግብረ መልስ ትክክል ነው?';

  @override
  String get e03VerdictCorrect => 'ትክክል ነው';

  @override
  String get e03VerdictPartly => 'በከፊል ትክክል ነው';

  @override
  String get e03VerdictIncorrect => 'ትክክል አይደለም';

  @override
  String get e03CorrectedLabel => 'ትክክለኛው ችግር';

  @override
  String get e03CorrectedLabelHint => 'ትክክለኛውን ችግር ይጻፉ';

  @override
  String get e03CorrectedLabelRequired => 'ትክክለኛውን ችግር ያስገቡ።';

  @override
  String get e03CorrectionNote => 'ለፕሮጀክት ቡድኑ ማስታወሻ (አማራጭ)';

  @override
  String get e03CorrectionNoteHelper => 'ገበሬው መልስዎን ያያል፣ ይህን ማስታወሻ አይደለም።';

  @override
  String e03CorrectionSaved(String label) {
    return 'የተስተካከለው ችግር ከጉዳዩ ጋር ተቀምጧል፦ $label';
  }

  @override
  String get f04CorrectedIssue => 'የተስተካከለ ችግር';

  @override
  String get f04CorrectedByWorker => 'የኤክስቴንሽን ሰራተኛው የቅድመ AI ግብረ መልስን አርምቷል።';

  @override
  String get f04AiTipsHeading => 'ቀዳሚ ምክሮች';

  @override
  String get f04AiTipsNote => 'ለዚህ ቀዳሚ ውጤት አጠቃላይ ምክሮች ናቸው። የባለሙያ ምክር አይደሉም።';

  @override
  String get f04AiTipHealthy =>
      'ግልጽ ችግር አልታየም። ሰብሉን መከታተልዎን ይቀጥሉ እና ምልክቶች ከታዩ እንደገና ሪፖርት ያድርጉ።';

  @override
  String get f04AiTipBlight =>
      'በጣም የተጎዱ ቅጠሎችን ከእርሻው ያስወግዱ፣ ከታመሙ ወደ ጤናማ ተክሎች ከመሄድ ይቆጠቡ፣ ከነኩ በኋላ እጆችዎንና መሣሪያዎችን ይታጠቡ።';

  @override
  String get f04AiTipRust =>
      'ተጨማሪ ነጠብጣቦች እንዳሉ የቅጠሎቹን የታችኛው ክፍል ይፈትሹ፣ ሲያጠጡ ቅጠሎቹን ከማርጠብ ይቆጠቡ፣ ለአየር በተክሎች መካከል ቦታ ይተዉ።';

  @override
  String get f04AiTipWilt =>
      'አፈሩ በጣም ደረቅ ወይም በጣም እርጥብ መሆኑን ይፈትሹ፣ የሚጠወልጉ ተክሎችን ምልክት ያድርጉባቸው፣ ባለሙያ እስኪያረጋግጥ ድረስ ተጨማሪ ውሃ አይጨምሩ።';

  @override
  String get f04AiTipLeafSpot =>
      'የወደቁ የተጎዱ ቅጠሎችን ይሰብስቡ፣ በቅጠሎች ላይ ውሃ ከማፍሰስ ይቆጠቡ፣ ነጠብጣቦቹ ወደ አዳዲስ ቅጠሎች እየተሰራጩ መሆኑን ይፈትሹ።';

  @override
  String get f04AiTipPest =>
      'ከቅጠሎች በታች ነፍሳት ወይም እንቁላሎች እንዳሉ ይመልከቱ እና ስንት ተክሎች እንደተጎዱ ይመዝግቡ። ባለሙያ እስኪያረጋግጥ ድረስ ከመርጨት ይቆጠቡ።';

  @override
  String get f04AiTipNutrient =>
      'የቢጫነትን ቅርጽ እና የቅርብ ጊዜ ዝናብ ወይም ማዳበሪያ አጠቃቀም ይመዝግቡ። ባለሙያ እስኪያረጋግጥ ድረስ ማዳበሪያ አይጨምሩ።';

  @override
  String get f04AiTipGeneric =>
      'የተጎዱ ተክሎችን ምልክት ያድርጉባቸው፣ በአቅራቢያ ያሉ ተክሎችን ለተመሳሳይ ምልክቶች ይፈትሹ፣ ከተሰራጨ አዲስ ፎቶ ይውሰዱ።';
}

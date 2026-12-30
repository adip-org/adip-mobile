// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FarmWise';

  @override
  String get appTagline => 'Every crop gets an answer.';

  @override
  String get a00Checking => 'Opening FarmWise…';

  @override
  String get a00CheckingLabel => 'Checking session';

  @override
  String get a00RetryMessage =>
      'Couldn\'t check your session. Check your connection and try again.';

  @override
  String get a00TryAgain => 'Try again';

  @override
  String get signOut => 'Sign out';

  @override
  String get a01Title => 'Sign in';

  @override
  String get a01Subtitle => 'Use your assigned phone number and password.';

  @override
  String get a01PhoneLabel => 'Phone number';

  @override
  String get a01PhoneHint => 'Enter phone number';

  @override
  String get a01PasswordLabel => 'Password';

  @override
  String get a01PasswordHint => 'Enter password';

  @override
  String get a01ShowPassword => 'Show password';

  @override
  String get a01HidePassword => 'Hide password';

  @override
  String get a01Submit => 'Sign in';

  @override
  String get a01PhoneRequired => 'Enter your phone number.';

  @override
  String get a01PasswordRequired => 'Enter your password.';

  @override
  String get a01ErrorInvalid => 'Phone number or password is incorrect.';

  @override
  String get a01ErrorExpired =>
      'Your session expired. Sign in again to continue.';

  @override
  String get a01ErrorRateLimited =>
      'Too many attempts. Wait a minute and try again.';

  @override
  String get a01ErrorUnavailable =>
      'Couldn\'t reach FarmWise. Check your connection and try again.';

  @override
  String get a01ErrorUnsupported =>
      'This account can\'t use the app. Contact your coordinator.';

  @override
  String get a01ErrorUnknown => 'Something went wrong. Try again.';

  @override
  String get mockModeLabel => 'Mock data';

  @override
  String get signOutDialogTitle => 'Sign out?';

  @override
  String get signOutDialogBody =>
      'You\'ll need your phone number and password to sign in again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get homePlaceholderFarmer =>
      'Farmer home (F01) is built by the crop reporting owner.';

  @override
  String get homePlaceholderExpert =>
      'Expert home (E01) is built by the expert review owner.';

  @override
  String signedInAs(String role) {
    return 'Signed in as $role';
  }

  @override
  String get roleFarmer => 'farmer';

  @override
  String get roleExpert => 'extension worker';

  @override
  String get a01NewHere => 'New to FarmWise?';

  @override
  String get a01CreateAccount => 'Create an account';

  @override
  String get a01ErrorPending =>
      'Your account is waiting for approval. You can sign in once your office approves it.';

  @override
  String get back => 'Back';

  @override
  String get a02Title => 'Create your account';

  @override
  String get a02Subtitle => 'Tell us how you will use FarmWise.';

  @override
  String get a02Step => 'Step 1 of 3: account type';

  @override
  String get a02FarmerTitle => 'I am a farmer';

  @override
  String get a02FarmerBody =>
      'Report crop problems with a photo and get early answers and expert replies.';

  @override
  String get a02WorkerTitle => 'I am an extension worker';

  @override
  String get a02WorkerBody =>
      'Review cases from your woreda and reply to farmers.';

  @override
  String get a02WorkerNote => 'Needs approval before you can sign in';

  @override
  String get a02Continue => 'Continue';

  @override
  String get a02HaveAccount => 'Already have an account?';

  @override
  String get a02SignIn => 'Sign in';

  @override
  String get a03FarmerTitle => 'Farmer account';

  @override
  String get a03WorkerTitle => 'Extension worker account';

  @override
  String get a03Step => 'Step 2 of 3';

  @override
  String get a03NameLabel => 'Full name';

  @override
  String get a03NameHint => 'Your name';

  @override
  String get a03NameRequired => 'Enter your name.';

  @override
  String get a03WoredaLabel => 'Woreda';

  @override
  String get a03WorkerWoredaLabel => 'Assigned woreda';

  @override
  String get a03WoredaHint => 'Choose your woreda';

  @override
  String get a03WoredaRequired => 'Choose your woreda.';

  @override
  String get a03WoredaRetry => 'Retry';

  @override
  String get a03PasswordHint => 'Create a password';

  @override
  String get a03PasswordHelper => 'Use at least 8 characters.';

  @override
  String get a03PasswordTooShort => 'Use at least 8 characters.';

  @override
  String get a03PhoneInvalid =>
      'Enter the 9 digits after +251, starting with 9 or 7.';

  @override
  String get a03PhoneTaken =>
      'An account with this phone number already exists. Sign in instead.';

  @override
  String get a03CreateFarmer => 'Create account';

  @override
  String get a03SubmitWorker => 'Submit for approval';

  @override
  String get a03Terms =>
      'By creating an account you agree to the FarmWise terms.';

  @override
  String get a04Title => 'You are all set';

  @override
  String get a04Subtitle => 'Your farmer account is ready.';

  @override
  String get a04Next => 'What you can do now';

  @override
  String get a04Item1Title => 'Report a crop problem';

  @override
  String get a04Item1Body => 'Take a photo and describe what you see.';

  @override
  String get a04Item2Title => 'Get an early answer';

  @override
  String get a04Item2Body => 'Preliminary feedback from AI, not a diagnosis.';

  @override
  String get a04Item3Title => 'Hear from an expert';

  @override
  String get a04Item3Body => 'An extension worker in your woreda can reply.';

  @override
  String get a04GoHome => 'Go to home';

  @override
  String get a05Title => 'Waiting for approval';

  @override
  String get a05Subtitle => 'We are checking your details.';

  @override
  String get a05Next => 'What happens next';

  @override
  String get a05Step1 => 'Details sent';

  @override
  String get a05Step2 => 'Your office confirms your staff ID and woreda';

  @override
  String get a05Step3 => 'You can sign in and review cases';

  @override
  String get a05Note =>
      'You can only see cases from the woreda you are approved for.';

  @override
  String get a05BackToSignIn => 'Back to sign in';

  @override
  String get a03RegionLabel => 'Region';

  @override
  String get a03RegionHint => 'Choose your region';

  @override
  String get a03RegionRequired => 'Choose your region.';

  @override
  String get a03ZoneLabel => 'Zone';

  @override
  String get a03ZoneHint => 'Choose your zone';

  @override
  String get a03ZoneRequired => 'Choose your zone.';

  @override
  String get a03AreasLoadFailed =>
      'Couldn\'t load the list. Check your connection.';

  @override
  String get a03Search => 'Search';

  @override
  String get a03NoMatches => 'No matches. Check the spelling.';

  @override
  String get a03InviteRequired => 'Enter your invite code.';

  @override
  String get a03InviteInvalid =>
      'This invite code is not valid. Check it, or ask your office for a new one.';

  @override
  String get oSkip => 'Skip';

  @override
  String get oNext => 'Next';

  @override
  String oProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get o1Title => 'Show us what is wrong with your crop';

  @override
  String get o1Body =>
      'Take a clear photo of the affected leaf or stem and add a few words about what you see.';

  @override
  String get o1PhotoLabel => 'Farmer taking a photo of a maize leaf';

  @override
  String get o1CardTitle => 'Photo added';

  @override
  String get o1CardBody => 'Maize, example report';

  @override
  String get o2Title => 'Get an early answer';

  @override
  String get o2Body =>
      'Our AI gives a first assessment of the photo. It is a starting point, not a diagnosis.';

  @override
  String get o2PhotoLabel => 'Tomato leaf with brown spots';

  @override
  String get o2CardLabel => 'Possible issue';

  @override
  String get o2CardResult => 'Example result';

  @override
  String get o2CardConfidence => 'Fairly sure';

  @override
  String get o3Title => 'Hear from an expert near you';

  @override
  String get o3Body =>
      'An extension worker in your woreda can review your case and reply in the app.';

  @override
  String get o3PhotoLabel =>
      'Extension worker checking a maize leaf with a farmer';

  @override
  String get o3CardTitle => 'Extension worker';

  @override
  String get o3CardSubtitle => 'Your woreda';

  @override
  String get o3CardBody =>
      'Please arrange a field inspection with your local extension worker.';

  @override
  String get o3CreateAccount => 'Create an account';

  @override
  String get o3HaveAccount => 'I already have an account';

  @override
  String get phoneHint => '9XX XXX XXX';

  @override
  String get phoneHelper => 'Ethiopian mobile number, starting with 9 or 7.';

  @override
  String get phoneIncomplete => 'Enter all 9 digits after +251.';

  @override
  String get a01CardTitle => 'Welcome back';

  @override
  String get a03DetailsTitle => 'Your details';

  @override
  String get a03DetailsBody =>
      'We use these to set up your account and connect you to your woreda.';

  @override
  String get a03Continue => 'Continue';

  @override
  String get a03InviteTitle => 'Enter your invite code';

  @override
  String get a03InviteBody =>
      'Your office gives each staff member their own code. It works once.';

  @override
  String get a03InviteStep => 'Step 3 of 3';

  @override
  String get a03InviteIncomplete =>
      'Enter all 8 characters of your invite code.';

  @override
  String get a03InviteSemantic => 'Invite code, 8 characters';

  @override
  String get a04CardTitle => 'Account created';

  @override
  String get a05CardTitle => 'Request sent';

  @override
  String get a05CardSubtitle => 'Your office will check it';

  @override
  String get authFarmerPhotoLabel =>
      'Farmer standing in a bean field, holding fresh green beans';

  @override
  String get authWorkerPhotoLabel =>
      'Extension worker checking crops in a field with a clipboard';

  @override
  String get f01Greeting => 'Hello';

  @override
  String get f01Prompt => 'What is happening with your crop?';

  @override
  String get f01HeroTitle => 'From photo to expert in one tap';

  @override
  String get f01HeroBody =>
      'Send a photo of the problem. Get an early answer and a reply from your woreda.';

  @override
  String get f01NewCropReport => 'New crop report';

  @override
  String get f01ExpertReplied => 'Expert replied';

  @override
  String f01CaseHasAnswer(String cropName, String reference) {
    return 'Your $cropName case $reference has an answer.';
  }

  @override
  String get f01RecentCases => 'Recent cases';

  @override
  String get f01ViewAll => 'View all';

  @override
  String get f01EmptyTitle => 'No crop reports yet';

  @override
  String get f01EmptyBody =>
      'When something looks wrong with a crop, send a photo from the card above.';

  @override
  String get f01LoadError =>
      'Couldn\'t load your cases. Check your connection.';

  @override
  String get f01Retry => 'Retry';

  @override
  String get navHome => 'Home';

  @override
  String get navCases => 'Cases';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navAccount => 'Account';

  @override
  String get navNewReport => 'New report';

  @override
  String get f03Title => 'My cases';

  @override
  String f03FilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String get f03FilterWaiting => 'Waiting';

  @override
  String get f03FilterAnswered => 'Answered';

  @override
  String get f03EmptyFiltered => 'No cases in this filter yet.';

  @override
  String get f03SubmittedLabel => 'Submitted';

  @override
  String get f03StatusLabel => 'Status';

  @override
  String get listSearchHint => 'Search by crop name';

  @override
  String get listSearchClear => 'Clear search';

  @override
  String get listSearchNoMatches => 'No matches for your search.';

  @override
  String get listSearchNoMatchesBody =>
      'Try a different crop name. Search only looks at cases already loaded.';

  @override
  String get f02Title => 'New crop report';

  @override
  String get f02Subtitle => 'Photo of the affected part';

  @override
  String get f02StepArea => 'Area';

  @override
  String get f02StepCrop => 'Crop';

  @override
  String get f02StepPhoto => 'Photo';

  @override
  String get f02StepSymptoms => 'Symptoms';

  @override
  String get f02WoredaLabel => 'Woreda';

  @override
  String get f02WoredaHint => 'Choose a woreda';

  @override
  String get f02CropLabel => 'Crop';

  @override
  String get f02CropHint => 'Choose a crop';

  @override
  String get f02PhotoLabel => 'Photo';

  @override
  String get f02AddPhoto => 'Add crop photo';

  @override
  String get f02AddPhotoHint => 'Take a photo or choose from gallery';

  @override
  String get f02PhotoGuidance => 'Make sure the affected area is visible.';

  @override
  String get f02PhotoPrivacy => 'Photos stay private to your case.';

  @override
  String get f02TakePhoto => 'Take photo';

  @override
  String get f02ChooseGallery => 'Choose from gallery';

  @override
  String get f02ReplacePhoto => 'Replace';

  @override
  String get f02RemovePhoto => 'Remove';

  @override
  String get f02SymptomsLabel => 'Symptoms';

  @override
  String get f02SymptomsHint => 'Describe what you see';

  @override
  String get f02SubmitReport => 'Submit report';

  @override
  String get f02SavingReport => 'Saving your report…';

  @override
  String get f02UploadingPhoto => 'Uploading photo…';

  @override
  String get f02CheckingSaved => 'Checking whether your report was saved…';

  @override
  String get f02PhotoPendingBody =>
      'Your report is saved. The photo still needs to upload.';

  @override
  String get f02RetryUpload => 'Retry photo upload';

  @override
  String get f02ChooseWoredaError => 'Choose a woreda';

  @override
  String get f02ChooseCropError => 'Choose a crop';

  @override
  String get f02AddPhotoError => 'Add a crop photo';

  @override
  String get f02DescribeSymptomsError => 'Describe the symptoms';

  @override
  String get f02InvalidImageType => 'Choose a JPEG or PNG photo.';

  @override
  String get f02ImageTooLarge =>
      'This photo is too large. Try a smaller image.';

  @override
  String get f02DiscardTitle => 'Discard this report?';

  @override
  String get f02DiscardBody => 'Your unsaved changes will be lost.';

  @override
  String get f02DiscardConfirm => 'Discard';

  @override
  String get f02KeepEditing => 'Keep editing';

  @override
  String get f04TabOverview => 'Overview';

  @override
  String get f04TabAiFeedback => 'AI feedback';

  @override
  String get f04TabExpert => 'Expert';

  @override
  String get f04StatusCheckingPhoto => 'Checking your photo';

  @override
  String get f04StatusPhotoNeeded => 'Photo still needed';

  @override
  String get f04StatusEarlyAnswer => 'Early answer ready';

  @override
  String get f04StatusSentToExpert => 'Sent to an expert';

  @override
  String get f04StatusArrangingReview => 'Arranging review';

  @override
  String get f04StatusExpertReplied => 'Expert replied';

  @override
  String get f04StatusPhotoRequested => 'Clearer photo needed';

  @override
  String get f04SendClearerPhoto => 'Send a clearer photo';

  @override
  String get f04ClearerPhotoBody =>
      'The expert could not see the problem clearly. Send a closer, sharper photo and it will go back to the expert.';

  @override
  String get f04SendingClearerPhoto => 'Sending photo…';

  @override
  String get f04ClearerPhotoError => 'The photo could not be sent. Try again.';

  @override
  String get f04CheckingPhotoBody =>
      'Your report has been saved. Check back for an update.';

  @override
  String get f04Refresh => 'Refresh';

  @override
  String get f04PreliminaryHeading => 'Preliminary AI feedback';

  @override
  String get f04EarlierAiHeading => 'Earlier AI feedback';

  @override
  String get f04EarlyAssessmentNote =>
      'This is an early assessment, not a confirmed diagnosis.';

  @override
  String f04ConfidenceLabel(int percent) {
    return 'Confidence: $percent%';
  }

  @override
  String get f04AiUncertain => 'We\'re not sure about this photo.';

  @override
  String get f04AiUnsupported => 'This crop or image is not supported yet.';

  @override
  String get f04AiFailedTitle => 'We couldn\'t check this photo.';

  @override
  String get f04AiFailedSaved => 'Your report is saved.';

  @override
  String get f04ArrangingReview => 'We\'re arranging an expert review.';

  @override
  String get f04SentToExpertBody =>
      'An extension worker in your woreda can review your report. Check back for a reply.';

  @override
  String get f04YourDescription => 'Your description';

  @override
  String get f04RequestExpertReview => 'Request expert review';

  @override
  String get f04RequestingReview => 'Requesting review…';

  @override
  String get f04ExtensionWorker => 'Extension worker';

  @override
  String get f04ActionAdvice => 'Advice';

  @override
  String get f04ActionClearerPhoto => 'Request a clearer photo';

  @override
  String get f04NoExpertReplyYet => 'No expert reply yet.';

  @override
  String get f04NoAiFeedbackYet => 'No preliminary AI feedback yet.';

  @override
  String get f04UnavailableTitle => 'This case is unavailable';

  @override
  String get f04UnavailableBody =>
      'It may have been removed or belongs to another account.';

  @override
  String get f04BackToCases => 'Back to cases';

  @override
  String get f02PickerUnavailable =>
      'Camera or gallery picker is not available on this device.';

  @override
  String get f04PossibleIssue => 'Possible issue';

  @override
  String get f04HowSure => 'How sure';

  @override
  String get f04ConfidenceLow => 'Low confidence';

  @override
  String get f04ConfidenceFair => 'Fairly sure';

  @override
  String get f04ConfidenceHigh => 'Very sure';

  @override
  String get f04ConfidenceHint => 'Shown only when the AI service returns it.';

  @override
  String get f04NextStepsHeading => 'What you can do now';

  @override
  String get f04NextStepNearby => 'Check nearby plants for the same signs.';

  @override
  String get f04NextStepExpert => 'Ask an expert in your woreda to confirm.';

  @override
  String get f04EditDescription => 'Edit description';

  @override
  String get f04DeleteReport => 'Delete report';

  @override
  String get f04DeleteTitle => 'Delete this report?';

  @override
  String get f04DeleteBody =>
      'The report and its photo will be removed. This cannot be undone.';

  @override
  String get f04DeleteConfirm => 'Delete';

  @override
  String get f04SaveDescription => 'Save';

  @override
  String get f04EditDeleteLocked =>
      'An extension worker has already opened this report, so it can no longer be changed or deleted.';

  @override
  String get f04EditDeleteFailed =>
      'That did not work. Check your connection and try again.';

  @override
  String get f04EditDeleteHint =>
      'You can edit or delete this report until an extension worker opens it.';

  @override
  String get f04PhotosHeading => 'Photos';

  @override
  String get f04AddPhoto => 'Add photo';

  @override
  String get f04PhotoCount =>
      'You can add up to 5 photos. The first photo is checked by the AI; extra photos help the extension worker.';

  @override
  String get f04AddPhotoFailed =>
      'That photo could not be added. Check your connection and try again.';

  @override
  String get f04PhotoLimitReached => 'This report already has 5 photos.';

  @override
  String get signOutStaySignedIn => 'Stay signed in';

  @override
  String get e01Title => 'Expert dashboard';

  @override
  String get e01Pending => 'Pending';

  @override
  String get e01Answered => 'Answered';

  @override
  String get e01OpenQueue => 'Open queue';

  @override
  String get e01LoadError => 'Couldn\'t load your referrals.';

  @override
  String get e02Title => 'Referrals';

  @override
  String get e02EmptyTitle => 'No referrals yet';

  @override
  String get e02EmptyBody => 'Cases from your woreda will show up here.';

  @override
  String get e03Preliminary => 'Preliminary AI feedback';

  @override
  String get e03NoAssessment => 'No preliminary assessment is available.';

  @override
  String get e03ReferralReason => 'Reason for referral';

  @override
  String get e03FarmerRequested => 'The farmer requested expert review.';

  @override
  String get e03ReasonUnknown => 'Referred for expert review.';

  @override
  String get e03SendError => 'Couldn\'t send your reply. Please try again.';

  @override
  String get e03SendConflict => 'This referral already has a reply.';

  @override
  String get e03Title => 'Reply';

  @override
  String get e03Symptoms => 'Symptoms';

  @override
  String get e03Advice => 'Advice';

  @override
  String get e03ClearerPhoto => 'Request a clearer photo';

  @override
  String get e03MessageLabel => 'Message';

  @override
  String get e03MessageRequired => 'Write a message before you send.';

  @override
  String get e03Send => 'Send reply';

  @override
  String get e03Sending => 'Sending…';

  @override
  String get e03Sent => 'Reply sent';

  @override
  String get e03UnavailableTitle => 'This referral is unavailable';

  @override
  String get navReports => 'Reports';

  @override
  String get e01OpenReports => 'View reports';

  @override
  String get e01SummaryHeading => 'Case summary (last 30 days)';

  @override
  String get e04Title => 'Reports';

  @override
  String get e04FilterButton => 'Filter';

  @override
  String get e04AssignedWoreda => 'Assigned woreda cases';

  @override
  String get e04KpiPending => 'Pending';

  @override
  String get e04KpiAnswered => 'Answered';

  @override
  String get e04KpiAvgReply => 'Avg. reply';

  @override
  String get e04CropsHeading => 'Cases by crop';

  @override
  String e04MatchingCases(int count) {
    return 'Matching cases ($count)';
  }

  @override
  String get e04OneCase => '1 case';

  @override
  String e04ManyCases(int count) {
    return '$count cases';
  }

  @override
  String get e04LoadMore => 'Load more';

  @override
  String get e04ExportExcel => 'Export Excel';

  @override
  String get e04Exporting => 'Preparing spreadsheet…';

  @override
  String get e04StatusAll => 'All';

  @override
  String get e04StatusReferred => 'Pending';

  @override
  String get e04StatusAnswered => 'Answered';

  @override
  String get e04StatusSubmitted => 'Submitted';

  @override
  String get e04StatusAssessed => 'Assessed';

  @override
  String e04ReplyDuration(String duration) {
    return 'Reply: $duration';
  }

  @override
  String get e04FilterTitle => 'Filter reports';

  @override
  String get e04FromDateLabel => 'From date';

  @override
  String get e04ToDateLabel => 'To date';

  @override
  String get e04StatusFilterLabel => 'Case status';

  @override
  String get e04InvalidDateRange =>
      'End date cannot be earlier than start date.';

  @override
  String get e04ApplyFilters => 'Apply filters';

  @override
  String get e04ResetFilters => 'Reset filters';

  @override
  String get e04EmptyTitle => 'No matching cases';

  @override
  String get e04EmptyBody =>
      'No cases in your woreda match the selected dates and status.';

  @override
  String get e04LoadErrorTitle => 'Couldn\'t load reports';

  @override
  String get e04LoadErrorBody => 'Check your connection and try again.';

  @override
  String get e04AccessDeniedBody =>
      'Only assigned extension workers can view woreda reports.';

  @override
  String get e04ExportReadyTitle => 'Spreadsheet ready';

  @override
  String e04ExportReadyBody(int count) {
    return 'Your filtered case report ($count cases) has been saved to app cache.';
  }

  @override
  String get e04ShareFile => 'Share file';

  @override
  String get e04Done => 'Done';

  @override
  String get e04ExportFailed =>
      'Couldn\'t export spreadsheet. Check your connection and try again.';

  @override
  String get e04ShareFailed => 'Couldn\'t open the share sheet on this device.';

  @override
  String e04FileSavedBanner(String path) {
    return 'Saved to $path';
  }

  @override
  String get f05Title => 'Notifications';

  @override
  String f05UnreadCount(int count) {
    return '$count unread';
  }

  @override
  String get f05FilterAll => 'All';

  @override
  String f05FilterUnread(int count) {
    return 'Unread ($count)';
  }

  @override
  String get f05Today => 'Today';

  @override
  String get f05ExpertReplied => 'Expert replied';

  @override
  String get f05New => 'New';

  @override
  String get f05Footer => 'Only expert replies appear here.';

  @override
  String get f05EmptyTitle => 'No notifications yet';

  @override
  String get f05EmptyBody => 'Expert replies will appear here.';

  @override
  String get f05ViewCases => 'View my cases';

  @override
  String get f05LoadError =>
      'Couldn\'t load notifications. Check your connection.';

  @override
  String get f05Retry => 'Retry';

  @override
  String get f05Unread => 'Unread';

  @override
  String get listLoadMore => 'Load more';

  @override
  String get listLoadMoreError =>
      'Couldn\'t load more. Check your connection and try again.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get languageAfaanOromo => 'Afaan Oromoo';

  @override
  String get langScreenTitle => 'Choose your language';

  @override
  String get langScreenSubtitle => 'You can change this later in the app.';

  @override
  String get langContinue => 'Continue';

  @override
  String get langEnglishSub => 'English';

  @override
  String get langAmharicSub => 'Amharic';

  @override
  String get langOromoSub => 'Afan Oromo';

  @override
  String get navReview => 'Review';

  @override
  String e01AssignedArea(String area) {
    return 'Assigned area: $area';
  }

  @override
  String get e01WaitingForYou => 'Waiting for you';

  @override
  String get e01ThisPeriod => 'This period';

  @override
  String get e01AnsweredCases => 'Answered cases';

  @override
  String get e01ReviewCases => 'Review cases';

  @override
  String get e01LatestPending => 'Latest pending';

  @override
  String get e01NoPendingCases => 'No cases waiting for review.';

  @override
  String get e01OpenReportsLink => 'Open reports';

  @override
  String get e02Heading => 'Review cases';

  @override
  String get e02PendingReview => 'Pending review';

  @override
  String get e02ReferredLabel => 'Referred';

  @override
  String get e02ReasonLabel => 'Reason';

  @override
  String get e02ReasonAiUncertain => 'AI uncertain';

  @override
  String get e02ReasonAiUnsupported => 'AI unsupported';

  @override
  String get e02ReasonAiFailed => 'AI unavailable';

  @override
  String get e02ReasonFarmerRequested => 'Farmer requested';

  @override
  String get e02EmptyPendingTitle => 'No cases waiting for review.';

  @override
  String get e02EmptyPendingBody =>
      'New referrals from your woreda will show here.';

  @override
  String get e02EmptyAnsweredTitle => 'No answered cases yet';

  @override
  String get e02EmptyAnsweredBody =>
      'Cases you have replied to will show up here.';

  @override
  String get e03PreliminaryOutcome => 'Preliminary AI outcome';

  @override
  String get e03ReplyToFarmer => 'Reply to farmer';

  @override
  String get e03ResponseType => 'Response type';

  @override
  String get e03ChooseResponseType => 'Choose a response type';

  @override
  String get e03MessageHint => 'Write your reply';

  @override
  String get e03MessageHelper => 'Explain the next step in plain language.';

  @override
  String e03ReferralSummaryLine(String reason, String symptoms) {
    return 'Referral reason: $reason. Farmer said: $symptoms';
  }

  @override
  String get e03SentHeading => 'Reply sent.';

  @override
  String get e03SentSubtitle => 'The farmer will see it in the app.';

  @override
  String get e03YourReply => 'Your reply';

  @override
  String e03SentMeta(String action, String timestamp) {
    return '$action, sent $timestamp';
  }

  @override
  String get e03BackToQueue => 'Back to queue';

  @override
  String get e03ViewDashboard => 'View dashboard';

  @override
  String get e03ReviewCaseSubtitle => 'Review case';

  @override
  String get e04WaitingShort => 'Waiting';

  @override
  String e04StatusPill(String status) {
    return 'Status: $status';
  }

  @override
  String get f06Title => 'Account';

  @override
  String get f06RoleFarmer => 'Farmer';

  @override
  String get e05RoleWorker => 'Extension worker';

  @override
  String get f06EditProfile => 'Edit profile';

  @override
  String get f06SectionProfile => 'Profile';

  @override
  String get f06SectionSettings => 'Settings';

  @override
  String get f06FullName => 'Full name';

  @override
  String get f06Phone => 'Phone number';

  @override
  String get f06Woreda => 'Woreda';

  @override
  String get f06NoWoreda => 'Not assigned yet';

  @override
  String get e05StaffId => 'Staff ID';

  @override
  String get e05StaffIdMissing => 'Not set yet';

  @override
  String get e05AssignedWoreda => 'Assigned woreda (set by your office)';

  @override
  String get f06Language => 'Language';

  @override
  String get f06Password => 'Password';

  @override
  String get f06ChangePassword => 'Change password';

  @override
  String get f06LoadError => 'Couldn\'t load your account';

  @override
  String get f06LoadErrorBody => 'Check your connection and try again.';

  @override
  String get f06Retry => 'Retry';

  @override
  String get sheetClose => 'Close';

  @override
  String get f07Title => 'Edit profile';

  @override
  String get f07NameRequired => 'Enter your name.';

  @override
  String get f07PhoneHint => 'Enter phone number';

  @override
  String get f07WoredaHelper => 'Changes where your new reports are sent.';

  @override
  String get f07ChooseRegion => 'Choose region';

  @override
  String get f07ChooseZone => 'Choose zone';

  @override
  String get f07ChooseWoreda => 'Choose woreda';

  @override
  String get f07Save => 'Save changes';

  @override
  String get f07Saved => 'Profile updated.';

  @override
  String get f07PhoneTaken => 'Another account already uses this phone number.';

  @override
  String get f07SaveError =>
      'Couldn\'t save your changes. Check your connection and try again.';

  @override
  String get e06StaffIdLabel => 'Staff ID';

  @override
  String get e06WoredaLabel => 'Assigned woreda';

  @override
  String get e06OfficeHelper =>
      'Ask your office to change your staff ID or woreda.';

  @override
  String get f08Title => 'Change password';

  @override
  String get f08Current => 'Current password';

  @override
  String get f08CurrentHint => 'Enter current password';

  @override
  String get f08New => 'New password';

  @override
  String get f08NewHint => 'Create a new password';

  @override
  String get f08NewHelper => 'Use at least 8 characters.';

  @override
  String get f08Confirm => 'Confirm new password';

  @override
  String get f08ConfirmHint => 'Enter it again';

  @override
  String get f08Submit => 'Update password';

  @override
  String get f08Updated => 'Password updated.';

  @override
  String get f08CurrentRequired => 'Enter your current password.';

  @override
  String get f08TooShort => 'Use at least 8 characters.';

  @override
  String get f08Mismatch => 'The passwords don\'t match.';

  @override
  String get f08CurrentWrong => 'Your current password is incorrect.';

  @override
  String get f08SameAsCurrent => 'Choose a password you have not used here.';

  @override
  String get f08Error =>
      'Couldn\'t update your password. Check your connection and try again.';

  @override
  String get f09Title => 'Language';

  @override
  String get f09Save => 'Save';

  @override
  String get pushReplyTitle => 'Expert replied';

  @override
  String get pushReplyBody => 'Your crop report has a reply.';

  @override
  String get pushChannelName => 'Expert replies';

  @override
  String get pushChannelDescription =>
      'When an expert answers your crop report.';

  @override
  String get e04SummaryChartHeading => 'Case summary';

  @override
  String get e04SummaryChartNote =>
      'Pending and answered share of cases in this period.';

  @override
  String get e04AvgReplyScale => 'Average reply bar is scaled to 2 days.';

  @override
  String get f04PhotoZoom => 'Zoom photo';

  @override
  String get f04PhotoZoomHint => 'Pinch or double-tap to zoom';

  @override
  String get f02SwitchCamera => 'Switch camera';

  @override
  String get a01ForgotPassword => 'Forgot password?';

  @override
  String get a06Title => 'Reset your password';

  @override
  String get a06Subtitle =>
      'We will send a 6-digit code by SMS if this phone number is registered.';

  @override
  String get a06SendCode => 'Send code';

  @override
  String get a06CodeSent =>
      'If this phone number is registered, a code has been sent by SMS. Enter it below.';

  @override
  String get a06CodeLabel => 'SMS code';

  @override
  String get a06CodeHint => '6-digit code';

  @override
  String get a06CodeRequired => 'Enter the 6-digit code.';

  @override
  String get a06Submit => 'Set new password';

  @override
  String get a06Done => 'Password updated. Sign in with your new password.';

  @override
  String get a06InvalidCode =>
      'That code is not valid. Request a new code and try again.';

  @override
  String get a06Error =>
      'Couldn\'t reset your password. Check your connection and try again.';

  @override
  String get a06Resend => 'Send a new code';

  @override
  String get a06BackToSignIn => 'Back to sign in';

  @override
  String get e03CorrectAiTitle => 'Correct AI feedback';

  @override
  String get e03CorrectAiQuestion => 'Is the AI feedback right?';

  @override
  String get e03VerdictCorrect => 'Correct';

  @override
  String get e03VerdictPartly => 'Partly correct';

  @override
  String get e03VerdictIncorrect => 'Incorrect';

  @override
  String get e03CorrectedLabel => 'Correct issue';

  @override
  String get e03CorrectedLabelHint => 'Name the correct issue';

  @override
  String get e03CorrectedLabelRequired => 'Enter the correct issue.';

  @override
  String get e03CorrectionNote => 'Note for the project team (optional)';

  @override
  String get e03CorrectionNoteHelper =>
      'The farmer sees your reply, not this note.';

  @override
  String e03CorrectionSaved(String label) {
    return 'Corrected issue saved with the case: $label';
  }

  @override
  String get f04CorrectedIssue => 'Corrected issue';

  @override
  String get f04CorrectedByWorker =>
      'The extension worker corrected the preliminary AI feedback.';

  @override
  String get f04AiTipsHeading => 'Preliminary tips';

  @override
  String get f04AiTipsNote =>
      'General tips for this preliminary result. They are not expert advice.';

  @override
  String get f04AiTipHealthy =>
      'No clear problem was seen. Keep checking the crop and report again if signs appear.';

  @override
  String get f04AiTipBlight =>
      'Remove badly affected leaves from the field, avoid moving from sick to healthy plants, and wash hands and tools after handling them.';

  @override
  String get f04AiTipRust =>
      'Check the undersides of leaves for more spots, avoid wetting the leaves when watering, and keep space between plants for air.';

  @override
  String get f04AiTipWilt =>
      'Check whether the soil is very dry or very wet, mark the wilting plants, and do not add extra water until an expert confirms.';

  @override
  String get f04AiTipLeafSpot =>
      'Pick up fallen affected leaves, avoid watering over the leaves, and check whether spots are spreading to new leaves.';

  @override
  String get f04AiTipPest =>
      'Look under the leaves for insects or eggs and note how many plants are affected. Avoid spraying until an expert confirms.';

  @override
  String get f04AiTipNutrient =>
      'Note the yellowing pattern and recent rain or fertiliser use. Do not add fertiliser until an expert confirms.';

  @override
  String get f04AiTipGeneric =>
      'Mark the affected plants, check nearby plants for the same signs, and take a new photo if it spreads.';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Günlük Su Hatırlatıcı';

  @override
  String get navToday => 'Bugün';

  @override
  String get navAnalysis => 'Analiz';

  @override
  String get navFeatures => 'Özellikler';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get ok => 'Tamam';

  @override
  String get close => 'Kapat';

  @override
  String get save => 'Kaydet';

  @override
  String get undo => 'Geri al';

  @override
  String get skip => 'Geç';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get resume => 'Devam et';

  @override
  String get continueLabel => 'Devam';

  @override
  String get offLabel => 'Kapalı';

  @override
  String get notSet => 'Belirtilmedi';

  @override
  String get aiLabel => 'Yapay zekâ';

  @override
  String get greetMorning => 'Günaydın';

  @override
  String get greetAfternoon => 'Merhaba';

  @override
  String get greetEvening => 'İyi akşamlar';

  @override
  String get greetNight => 'İyi geceler';

  @override
  String streakDays(int count) {
    return '$count gün';
  }

  @override
  String get notificationsBlocked =>
      'Bildirimler kapalı. Hatırlatmaların ulaşması için dokunup izin ver.';

  @override
  String tankGoal(String amount) {
    return 'Hedef $amount';
  }

  @override
  String tankLeft(String amount) {
    return '$amount kaldı';
  }

  @override
  String get tankFirst => 'İlk bardağı bekliyor';

  @override
  String tankGlasses(int count) {
    return 'Yaklaşık $count bardak';
  }

  @override
  String get tankFull => 'Tank doldu';

  @override
  String get tankFullNote => 'Bundan sonrası keyfine';

  @override
  String tankSemantics(
    String total,
    String goal,
    String pace,
    String title,
    String note,
  ) {
    return 'Bugün $total içtin. Hedef $goal. $pace. $title. $note.';
  }

  @override
  String get paceDone => 'Hedef tamam';

  @override
  String paceBehind(String amount) {
    return '$amount geridesin';
  }

  @override
  String paceAhead(String amount) {
    return '$amount öndesin';
  }

  @override
  String get paceOn => 'Tam zamanında';

  @override
  String durationMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String durationHours(int hours) {
    return '$hours sa';
  }

  @override
  String durationBoth(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String added(String amount) {
    return '$amount eklendi';
  }

  @override
  String get entryDeleted => 'Kayıt silindi';

  @override
  String get slowDownTitle => 'Biraz yavaşla';

  @override
  String get slowDownBody =>
      'Bir saat içinde bir litreyi geçtin. Vücudun bu kadar suyu bir anda işleyemez. Sıradaki bardaktan önce biraz ara ver.';

  @override
  String get amountTitle => 'Ne kadar içtin?';

  @override
  String get editEntry => 'Kaydı düzenle';

  @override
  String get timeLabel => 'Saat';

  @override
  String get nowLabel => 'Şimdi';

  @override
  String addAmount(String amount) {
    return '$amount ekle';
  }

  @override
  String get deleteLabel => 'Sil';

  @override
  String get customAmount => 'Farklı miktar';

  @override
  String get otherAmount => 'Farklı bir miktar gir';

  @override
  String get flowTitle => 'Günün akışı';

  @override
  String get flowDrunk => 'İçtiğin';

  @override
  String get flowPace => 'Hedef temposu';

  @override
  String get logTitle => 'Bugün içtiklerin';

  @override
  String get logTitlePlain => 'Kayıtlar';

  @override
  String get noEntriesYet => 'Henüz kayıt yok. İlk bardak en kolayı.';

  @override
  String get goalToday => 'Bugünün hedefi';

  @override
  String get goalHint =>
      'Spor, sıcak hava ya da uzun bir gün mü var? Hedefini ona göre artır.';

  @override
  String get goalUsual => 'Her günkü hedefin';

  @override
  String goalCapped(String amount) {
    return 'Bir güne en fazla $amount eklenir.';
  }

  @override
  String get goalAdd => 'Bugüne ekle';

  @override
  String goalRaised(String amount) {
    return 'Bugünün hedefi $amount oldu';
  }

  @override
  String get extraPlanned => 'Haftalık plandan';

  @override
  String get extraOnce => 'Yalnızca bugün';

  @override
  String get extraSteps => 'Adımların';

  @override
  String get extraHeat => 'Sıcak hava';

  @override
  String get extraSkipped => 'Bugün yok';

  @override
  String get removeLabel => 'Kaldır';

  @override
  String get onceTitle => 'Bugün farklı ne var?';

  @override
  String get onceBody => 'Yalnızca bugünün hedefini artırır.';

  @override
  String onceAdd(String amount) {
    return 'Hedefe $amount ekle';
  }

  @override
  String get weekPlan => 'Haftalık plan';

  @override
  String get weekEmptyTitle => 'Hedefin haftana uysun';

  @override
  String get weekEmptyBody =>
      'Düzenli yaptığın aktiviteleri ekle. O günlerin hedefi kendiliğinden artar.';

  @override
  String weekActiveDays(int count) {
    return 'Haftada $count hareketli gün';
  }

  @override
  String weekExtra(String amount) {
    return 'Bu günlerin hedefi daha yüksek. Haftada toplam $amount fazladan su.';
  }

  @override
  String get weekActivities => 'Aktivitelerin';

  @override
  String get activityAdd => 'Aktivite ekle';

  @override
  String get activityEdit => 'Aktiviteyi düzenle';

  @override
  String get activityDays => 'Hangi günler?';

  @override
  String get activityEffort => 'Ne kadar yoruyor?';

  @override
  String get effortEasy => 'Hafif';

  @override
  String get effortMedium => 'Orta';

  @override
  String get effortHard => 'Çok';

  @override
  String get activityTime => 'Başlama saati';

  @override
  String get activityTimeBody => 'Öncesinde ve sonrasında su hatırlatırım.';

  @override
  String get activityTimeVaries => 'Değişiyor';

  @override
  String get activityExtra => 'O günün hedefine eklenir';

  @override
  String get autoTitle => 'Kendiliğinden artsın';

  @override
  String get autoSteps => 'Adımlarıma göre';

  @override
  String autoStepsBody(String steps, String amount) {
    return '$steps adımdan sonra her 1.000 adım $amount ekler.';
  }

  @override
  String get autoHeat => 'Sıcak havaya göre';

  @override
  String get autoHeatBody =>
      'Günün en yüksek sıcaklığı 24 dereceyi geçince hedef artar.';

  @override
  String heatToday(String degrees) {
    return 'Bugün en fazla $degrees°';
  }

  @override
  String get heatLoading => 'Hava durumuna bakılıyor';

  @override
  String get heatFailed => 'Hava durumu alınamadı. Tekrar denemek için dokun.';

  @override
  String get heatCity => 'Şehir';

  @override
  String get heatCityBody =>
      'Yalnızca seçtiğin şehrin sıcaklığına bakılır. Konum izni gerekmez.';

  @override
  String get heatCityChoose => 'Seç';

  @override
  String get searchCity => 'Şehir ara';

  @override
  String get noCity => 'Bu adla şehir bulunamadı.';

  @override
  String get weatherCredit => 'MET Norway verilerine dayanır';

  @override
  String get moreTitle => 'Sudan fazlası';

  @override
  String get moreBody =>
      'Adım sayar, hareket molası, göz molası ve diğerleri. İstediğini aç.';

  @override
  String nextReminder(String time) {
    return 'Sıradaki hatırlatma $time';
  }

  @override
  String get reminderByPlan => 'Su planına göre';

  @override
  String reminderEvery(int minutes) {
    return '$minutes dakikada bir';
  }

  @override
  String get remindersOff => 'Hatırlatmalar kapalı';

  @override
  String get remindersOffBody => 'Açmak için dokun';

  @override
  String get remindersPaused => 'Hatırlatmalar duraklatıldı';

  @override
  String pausedUntil(String time) {
    return 'Saat $time itibarıyla devam eder';
  }

  @override
  String get pausedUntilTomorrow => 'Yarın devam eder';

  @override
  String get remindersDone => 'Bugünlük bu kadar';

  @override
  String get remindersDoneBody => 'Yeni hatırlatma yok';

  @override
  String nextTomorrow(String time) {
    return 'Yarın $time itibarıyla devam';
  }

  @override
  String get pauseTitle => 'Hatırlatmaları duraklat';

  @override
  String get pauseBody => 'Toplantı, sinema ya da uyku için.';

  @override
  String pauseHours(int hours) {
    return '$hours saat';
  }

  @override
  String get pauseTomorrow => 'Yarına kadar';

  @override
  String breaksCount(int count) {
    return '$count mola';
  }

  @override
  String get noMoreToday => 'Bugün başka yok';

  @override
  String nextAt(String time) {
    return 'Sıradaki $time';
  }

  @override
  String get todayLower => 'bugün';

  @override
  String hoursShort(int hours) {
    return '$hours sa';
  }

  @override
  String fastOf(int hours) {
    return 'hedef $hours saat';
  }

  @override
  String get featuresBody =>
      'Sana uyanları aç, gerisi kapalı kalsın. Açtıkların Bugün ekranında görünür.';

  @override
  String get featuresBreaks => 'Molalar';

  @override
  String get featuresTrack => 'Takip';

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get lastDays => 'Son 7 gün';

  @override
  String get startNow => 'Şimdi başla';

  @override
  String get pauseLabel => 'Duraklat';

  @override
  String get sectionReminders => 'Hatırlatmalar';

  @override
  String get remindMe => 'Hatırlat';

  @override
  String perDay(int count) {
    return 'Günde $count hatırlatma';
  }

  @override
  String timesADay(int count) {
    return 'Günde $count kez';
  }

  @override
  String get howOften => 'Ne sıklıkta?';

  @override
  String get betweenHours => 'Saat aralığı';

  @override
  String get fromTime => 'Başlangıç';

  @override
  String get toTime => 'Bitiş';

  @override
  String get breakDoneTitle => 'Güzel mola';

  @override
  String get breakDoneBody => 'Yanına bir bardak su iyi gider.';

  @override
  String get moveHero => 'İki dakika hareket et';

  @override
  String get moveHeroBody =>
      'Altı kolay hareket. Ofiste, ayakta, ter dökmeden.';

  @override
  String get eyesHero => 'Gözlerini dinlendir';

  @override
  String get eyesHeroBody =>
      'Her 20 dakikada bir, 20 saniye boyunca 6 metre uzağa bak.';

  @override
  String get stepsDenied =>
      'Adımları sayabilmem için fiziksel aktivite iznini açman gerekiyor.';

  @override
  String get stepsUnsupported =>
      'Bu telefonda adım sayacı yok ya da Google Play Hizmetleri güncel değil.';

  @override
  String ofSteps(String goal) {
    return '/ $goal adım';
  }

  @override
  String get distance => 'Mesafe';

  @override
  String get energy => 'Yakılan enerji';

  @override
  String get hourUnit => 'saat';

  @override
  String get activeHours => 'Hareketli saat';

  @override
  String get stepsByHour => 'Saatlere göre';

  @override
  String stepsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString adım';
  }

  @override
  String get stepGoal => 'Adım hedefi';

  @override
  String get stepsStarted =>
      'Sayım başladı. Adımların birkaç dakika gecikmeyle burada görünür.';

  @override
  String get stepsNote =>
      'Adımları telefonun sayar, hesap gerekmez. Mesafe ve enerji adımlarından tahmin edilir.';

  @override
  String get startLabel => 'Başla';

  @override
  String get durationLabel => 'Süre';

  @override
  String get breathNote => 'Başın dönerse dur ve normal nefesine dön.';

  @override
  String get wellDone => 'Eline sağlık';

  @override
  String get getReady => 'Hazırlan';

  @override
  String get breatheIn => 'Nefes al';

  @override
  String get breatheOut => 'Nefes ver';

  @override
  String get breatheHold => 'Tut';

  @override
  String get weightNone => 'Henüz ölçüm yok';

  @override
  String get weightNoneBody => 'İlk kilonu ekle, değişimi buradan izle.';

  @override
  String get weightMore => 'Değişim grafiği, 30 günlük fark ve hedef kilo';

  @override
  String get weightToday => 'Bugünkü kilon';

  @override
  String get weightAdd => 'Kilo ekle';

  @override
  String get last7Days => 'Son 7 gün';

  @override
  String get last30Days => 'Son 30 gün';

  @override
  String get toTarget => 'Hedefe kalan';

  @override
  String get weightTarget => 'Hedef kilo';

  @override
  String get goalFits => 'Su hedefin kilona uygun';

  @override
  String get goalOff => 'Su hedefini güncelleyebilirsin';

  @override
  String goalRange(String low, String high) {
    return 'Bu kilo için $low ile $high arası öneriliyor.';
  }

  @override
  String get vitaminAdd => 'Vitamin ekle';

  @override
  String get vitaminsNone => 'Henüz eklenmedi';

  @override
  String get vitaminsDone => 'Hepsi alındı';

  @override
  String get vitaminsEmpty => 'Listen boş';

  @override
  String get vitaminsEmptyBody =>
      'Aldığın vitamin ya da takviyeleri ekle, saatinde hatırlatayım.';

  @override
  String get vitaminHint => 'Örneğin D vitamini';

  @override
  String get remindAt => 'Hatırlatma saati';

  @override
  String takenCount(int count) {
    return '$count alındı';
  }

  @override
  String get vitaminsNote =>
      'Yalnızca hatırlatır. Ne kullanacağını doktoruna sor.';

  @override
  String get vitaminsMore => 'Ücretsiz sürümde bir vitamin takip edebilirsin.';

  @override
  String get fastStart => 'Orucu başlat';

  @override
  String get fastEnd => 'Orucu bitir';

  @override
  String get fastReady => 'Hazır olduğunda başlat';

  @override
  String get fastReached => 'Hedefe ulaştın';

  @override
  String fastLeft(String duration) {
    return '$duration kaldı';
  }

  @override
  String get fastStarted => 'Başlangıç';

  @override
  String get fastGoalAt => 'Hedef';

  @override
  String get fastHistory => 'Geçmiş oruçlar';

  @override
  String get fastNote =>
      '18 yaşından küçüksen, hamileysen, emziriyorsan ya da yeme bozukluğu yaşadıysan aralıklı oruç sana uygun değil. Diyabetin varsa ya da ilaç kullanıyorsan önce doktoruna danış. Kendini kötü hissedersen orucu bitir.';

  @override
  String get fastMore =>
      'Ücretsiz sürümde 12 saatlik oruç ve son iki kaydın var.';

  @override
  String get unlockPlus => 'Plus ile aç';

  @override
  String get aiOffline =>
      'İnternet bağlantısı yok. Bu özet telefonunda hazırlandı.';

  @override
  String get aiDailyLimit =>
      'Bugünkü yapay zekâ hakkın doldu. Bu özet telefonunda hazırlandı.';

  @override
  String get aiDeclined =>
      'Yapay zekâ bu isteği yanıtlamadı. Bu özet telefonunda hazırlandı.';

  @override
  String get aiTrialOver =>
      'Bu ayki ücretsiz hakkın bitti. Bu özet telefonunda hazırlandı.';

  @override
  String get aiFreeMonthly => 'Ayda bir kez ücretsiz';

  @override
  String aiFreeAgain(String date) {
    return 'Bu ayki ücretsiz hakkını kullandın. Sonraki: $date';
  }

  @override
  String get aiUnavailable =>
      'Yapay zekâya şu an ulaşılamıyor. Bu özet telefonunda hazırlandı.';

  @override
  String get consentTitle => 'Neyin gönderildiğini bil';

  @override
  String get consentBody =>
      'Analiz için su kayıtlarının özeti, haftalık planındaki aktiviteler, seçtiğin fotoğraf ve yazdığın istekler sunucumuza, oradan yapay zekâ sağlayıcımız Anthropic\'e gider. Adım sayar açıksa günlük adım sayın da eklenir. Adın gönderilmez. Yapay zekâ hata yapabilir.';

  @override
  String get consentAccept => 'Kabul et ve devam et';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get week => 'Hafta';

  @override
  String get month => 'Ay';

  @override
  String get thisWeek => 'Bu hafta';

  @override
  String get lastWeek => 'Geçen hafta';

  @override
  String get earlier => 'Önceki';

  @override
  String get later => 'Sonraki';

  @override
  String get insightsTitle => 'Dikkat çekenler';

  @override
  String get toolsTitle => 'Araçlar';

  @override
  String get aiWeekTitle => 'Haftanın analizi';

  @override
  String get aiMonthTitle => 'Ayın analizi';

  @override
  String aiBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString kaydına bakar, alışkanlıklarını bulur ve tek dokunuşla uygulayabileceğin öneriler verir.';
  }

  @override
  String aiTooEarly(int days) {
    return 'Analiz için en az $days tam günlük kayıt gerekiyor.';
  }

  @override
  String get analyseWeek => 'Haftayı analiz et';

  @override
  String get analyseMonth => 'Ayı analiz et';

  @override
  String get byPhone => 'Telefonunda hazırlandı';

  @override
  String get readAll => 'Tamamını oku';

  @override
  String get working1 => 'Kayıtlarına bakılıyor';

  @override
  String get working2 => 'Alışkanlıkların aranıyor';

  @override
  String get working3 => 'Öneriler hazırlanıyor';

  @override
  String get daysTitle => 'Günler';

  @override
  String get calendarBody =>
      'Kutu ne kadar doluysa hedefe o kadar yakınsın. Ayrıntı için bir güne dokun.';

  @override
  String goalDaysOf(int reached, int days) {
    return '$days günün $reached tanesinde hedefe ulaştın';
  }

  @override
  String get tapADay => 'Ayrıntı için bir güne dokun';

  @override
  String get statAverage => 'Günlük ortalama';

  @override
  String versusBefore(String percent) {
    return 'önceye göre $percent';
  }

  @override
  String get statGoalDays => 'Hedefe ulaşılan gün';

  @override
  String daysCount(int count) {
    return '$count gün';
  }

  @override
  String statStreak(int best) {
    return 'Seri. En iyisi $best';
  }

  @override
  String get statTotal => 'Toplam';

  @override
  String get scoreTitle => 'Su puanı';

  @override
  String get scoreBody => '100 üzerinden. Üç şeye bakar.';

  @override
  String get scoreGoal => 'Hedef';

  @override
  String get scoreGoalBody => 'Günlük hedefinin ne kadarını içtiğin';

  @override
  String get scoreRegular => 'Güne yayma';

  @override
  String get scoreRegularBody => 'Bardaklar arasındaki en uzun boşluk';

  @override
  String get scoreSteady => 'Süreklilik';

  @override
  String get scoreSteadyBody => 'Günlerin birbirine ne kadar benzediği';

  @override
  String get scoreUnit => 'puan';

  @override
  String get hoursTitle => 'Ne zaman içiyorsun?';

  @override
  String hoursPeak(String from, String to) {
    return 'En çok $from ile $to arasında';
  }

  @override
  String get addToDay => 'Bu güne ekle';

  @override
  String get noEntriesDay => 'Bu gün için kayıt yok.';

  @override
  String get weekReport => 'Haftalık analiz';

  @override
  String get monthReport => 'Aylık analiz';

  @override
  String get analyseAgain => 'Yeniden analiz et';

  @override
  String get findingsTitle => 'Bulgular';

  @override
  String get nextTitle => 'Ne yapmalı?';

  @override
  String writtenAt(String time) {
    return 'Hazırlandı: $time';
  }

  @override
  String get disclaimer => 'Genel bilgidir, tıbbi tavsiye değildir.';

  @override
  String get flagText => 'Yanlış ya da uygunsuz mu? Bildir';

  @override
  String get flagDone => 'Teşekkürler, inceleyeceğiz.';

  @override
  String get flagFailed => 'Gönderilemedi. Sonra tekrar dene.';

  @override
  String adviceGoal(String amount) {
    return 'Hedefi $amount yap';
  }

  @override
  String adviceInterval(int minutes) {
    return '$minutes dakikada bir hatırlat';
  }

  @override
  String adviceQuiet(int minutes) {
    return 'Uykudan $minutes dk önce sus';
  }

  @override
  String get advicePlan => 'Su planı hazırla';

  @override
  String get apply => 'Uygula';

  @override
  String get applied => 'Uygulandı';

  @override
  String get planTitle => 'Kişisel su planı';

  @override
  String get planBody => 'Gününe göre saat saat bir plan';

  @override
  String get planActive => 'Planın etkin';

  @override
  String get planUse => 'Bu planı kullan';

  @override
  String get planUsed => 'Hatırlatmalar artık planına göre';

  @override
  String planSummary(int count, String amount) {
    return '$count bardak, toplam $amount';
  }

  @override
  String get planChange => 'İsteklerimi değiştir';

  @override
  String get planWorking => 'Planın hazırlanıyor';

  @override
  String get planHeadline => 'Günün nasıl geçiyor?';

  @override
  String get planIntro =>
      'Kayıtlarına, uyku saatine ve aşağıdaki isteklerine göre hazırlanır.';

  @override
  String get planHint => 'Örneğin öğlen toplantım oluyor, akşam spor yapıyorum';

  @override
  String get planCreate => 'Planı hazırla';

  @override
  String get planCreateNew => 'Yeni plan hazırla';

  @override
  String get planCurrent => 'Etkin planın';

  @override
  String get planDrop => 'Planı bırak';

  @override
  String get wishDesk => 'Masa başındayım';

  @override
  String get wishNight => 'Gece uyanmayayım';

  @override
  String get wishNoon => 'Öğlen unutuyorum';

  @override
  String get wishShift => 'Vardiyalı çalışıyorum';

  @override
  String get measureTitle => 'Bardağını ölç';

  @override
  String get measureBody => 'Fotoğrafını çek, kaç ml aldığını öğren';

  @override
  String get measureHow =>
      'Bardağı ya da şişeyi boşken, yandan ve tamamı görünecek şekilde çek.';

  @override
  String get measureWorking => 'Ölçülüyor';

  @override
  String get measureNotFound =>
      'Fotoğrafta bardak ya da şişe göremedim. Daha yakından dene.';

  @override
  String get measureUnavailable => 'Ölçüm şu an kullanılamıyor.';

  @override
  String get measureUnsure => 'Kaba bir tahmin. Gerekirse elle düzelt.';

  @override
  String get photoFailed => 'Fotoğraf açılamadı.';

  @override
  String get takePhoto => 'Fotoğraf çek';

  @override
  String get fromGallery => 'Galeriden seç';

  @override
  String get saveAsCup => 'Bardağım olarak kaydet';

  @override
  String cupSaved(String amount) {
    return 'Bardağın artık $amount';
  }

  @override
  String get dailyGoal => 'Günlük hedef';

  @override
  String get goalCalcTitle => 'Sana göre hesapla';

  @override
  String get suggested => 'Önerilen';

  @override
  String get useThis => 'Bunu kullan';

  @override
  String get goalNote =>
      'Kilo ve harekete göre kaba bir ölçüdür. Hamilelik, böbrek ya da kalp rahatsızlığı gibi durumlarda doktorunun önerisine uy.';

  @override
  String get weight => 'Kilo';

  @override
  String get activityLevel => 'Günlerin ne kadar hareketli?';

  @override
  String get activity1 => 'Çoğunlukla oturarak';

  @override
  String get activity2 => 'Biraz hareketli';

  @override
  String get activity3 => 'Çok hareketli';

  @override
  String get activity4 => 'Düzenli spor';

  @override
  String get waterReminders => 'Su hatırlatmaları';

  @override
  String get whenTitle => 'Ne zaman?';

  @override
  String get awakeHours => 'Uyanık olduğun saatler';

  @override
  String get wakeTime => 'Uyanma';

  @override
  String get sleepTime => 'Yatma';

  @override
  String get autoLabel => 'Otomatik';

  @override
  String autoBody(int minutes) {
    return 'Hedefine ve bardağına göre: şu an $minutes dakikada bir.';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes dk';
  }

  @override
  String get quietBeforeBed => 'Uykudan önce sus';

  @override
  String get quietBody =>
      'Bardakları günün erken saatlerine kaydırır, gece uyanmazsın.';

  @override
  String get onTime => 'Dakikası dakikasına';

  @override
  String get onTimeBody =>
      'Android, pil için hatırlatmayı yarım saatten fazla geciktirebilir. Açarsan tam saatinde gelir.';

  @override
  String get toneTitle => 'Hatırlatma dili';

  @override
  String get toneFunny => 'Esprili';

  @override
  String get tonePlain => 'Sade';

  @override
  String get toneCoach => 'Koç';

  @override
  String get smartTitle => 'Akıllı davranış';

  @override
  String get stopAtGoal => 'Hedefe ulaşınca sus';

  @override
  String get skipAfterDrink => 'Yeni içtiysem hatırlatma';

  @override
  String get saveStreak => 'Serim tehlikedeyse akşam uyar';

  @override
  String get analysisReminder => 'Analiz hazır olunca haber ver';

  @override
  String get analysisReminderBody => 'Her pazartesi ve ayın ilk günü';

  @override
  String get notifChannelName => 'Su hatırlatmaları';

  @override
  String get notifChannelDesc => 'Gün içindeki su içme hatırlatmaları.';

  @override
  String get notifExtrasName => 'Molalar ve takip';

  @override
  String get notifExtrasDesc => 'Hareket, göz, vitamin ve oruç hatırlatmaları.';

  @override
  String get notifAnalysisName => 'Analizler';

  @override
  String get notifAnalysisDesc => 'Haftalık ve aylık analiz hazır olduğunda.';

  @override
  String get notifTitle => 'Su zamanı';

  @override
  String notifPlanTitle(String amount) {
    return 'Sıradaki bardak: $amount';
  }

  @override
  String get notifMorningTitle => 'Günaydın';

  @override
  String get notifMorningBody => 'Güne bir bardak suyla başla.';

  @override
  String notifStreakTitle(int count) {
    return '$count günlük serin bugün bitebilir';
  }

  @override
  String get notifStreakBody => 'Hedefe hâlâ yetişebilirsin.';

  @override
  String notifBeforeTitle(String activity) {
    return 'Birazdan: $activity';
  }

  @override
  String get notifBeforeBody => 'Başlamadan önce bir bardak su iyi gelir.';

  @override
  String notifAfterTitle(String activity) {
    return '$activity bitti mi?';
  }

  @override
  String notifAfterBody(String amount) {
    return 'Kaybettiğin suyu yerine koy. Bugünün hedefinde bunun için $amount fazladan var.';
  }

  @override
  String notifActionDrink(String amount) {
    return '$amount içtim';
  }

  @override
  String get notifActionSnooze => '15 dk sonra';

  @override
  String get notifActionDone => 'Yaptım';

  @override
  String get notifActionTaken => 'Aldım';

  @override
  String get notifVitaminBody => 'Alma zamanı geldi.';

  @override
  String notifFastTitle(int hours) {
    return '$hours saat tamam';
  }

  @override
  String get notifFastBody =>
      'Oruç hedefine ulaştın. Önce bir bardak su iyi gelir.';

  @override
  String get notifWeekTitle => 'Haftalık analizin hazır';

  @override
  String get notifWeekBody => 'Geçen haftanın nasıl geçtiğine bak.';

  @override
  String get notifMonthTitle => 'Aylık analizin hazır';

  @override
  String get notifMonthBody => 'Geçen ayın nasıl geçtiğine bak.';

  @override
  String get plusName => 'Bob Plus';

  @override
  String get plusTeaser => 'Tüm analizler, tüm özellikler, reklamsız';

  @override
  String get plusActive => 'Plus üyesisin';

  @override
  String get plusActiveBody =>
      'Tüm özellikler açık. Desteğin için teşekkürler.';

  @override
  String get plusWelcome => 'Aramıza hoş geldin';

  @override
  String get plusHeadline => 'Kayıtların sana yol göstersin';

  @override
  String get plusHeadlineNoAi => 'Günün tamamına iyi bak';

  @override
  String get plusAnalysis => 'Haftalık ve aylık analiz';

  @override
  String get plusAnalysisBody =>
      'Yapay zekâ alışkanlıklarını bulur, tek dokunuşla uygulanan öneriler verir.';

  @override
  String get plusPlan => 'Kişisel su planı';

  @override
  String get plusPlanBody =>
      'Çalışma ve uyku saatine göre saat saat hatırlatma.';

  @override
  String get plusWeekHeatBody =>
      'Haftalık plan, hava durumu ve adımlar: hedefin her gün için ayrı hesaplanır.';

  @override
  String get plusMeasure => 'Fotoğrafla ölçüm';

  @override
  String get plusModules => 'Nefes, kilo, vitamin, aralıklı oruç';

  @override
  String get plusModulesBody =>
      'Tüm nefes ritimleri, kilo grafiği, sınırsız vitamin ve 18 saate kadar aralıklı oruç.';

  @override
  String get compareFree => 'Ücretsiz';

  @override
  String compareAMonth(int count) {
    return 'Ayda $count';
  }

  @override
  String compareActivities(int count) {
    return '$count aktivite';
  }

  @override
  String get compareModules => 'Nefes, kilo, vitamin, aralıklı oruç';

  @override
  String get compareBasic => 'Temel';

  @override
  String get compareAll => 'Tamamı';

  @override
  String get compareHeat => 'Havaya göre hedef';

  @override
  String get compareNo => 'Yok';

  @override
  String get compareYes => 'Var';

  @override
  String get plusNoAds => 'Reklam yok';

  @override
  String get plusManage => 'Aboneliği yönet';

  @override
  String get planMonthly => 'Aylık';

  @override
  String pricePerMonth(String price) {
    return '$price/ay';
  }

  @override
  String startTrial(int days) {
    return '$days gün ücretsiz dene';
  }

  @override
  String trialFirst(int days) {
    return 'İlk $days gün';
  }

  @override
  String get trialThen => 'Sonrasında';

  @override
  String get subscribe => 'Abone ol';

  @override
  String termsTrial(int days, String price) {
    return '$days gün ücretsiz, sonra $price. İptal edene kadar otomatik yenilenir. Google Play\'den istediğin zaman iptal edebilirsin; deneme bitmeden iptal edersen ücret alınmaz.';
  }

  @override
  String termsPaid(String price) {
    return '$price. İptal edene kadar otomatik yenilenir. Google Play\'den istediğin zaman iptal edebilirsin.';
  }

  @override
  String get restore => 'Satın alımı geri yükle';

  @override
  String get restoreNone => 'Bu Google hesabında etkin abonelik bulunamadı.';

  @override
  String get purchaseFailed =>
      'Satın alma tamamlanmadı. Senden ücret alınmadı.';

  @override
  String get storeUnavailable =>
      'Bob Plus şu an satın alınamıyor. İnternetini ve Google Play\'i kontrol edip tekrar dene.';

  @override
  String get storeRetry => 'Tekrar dene';

  @override
  String get purchasePending =>
      'Ödemen işleniyor. Onaylanınca Bob Plus kendiliğinden açılacak.';

  @override
  String get sectionAppearance => 'Görünüm';

  @override
  String get languageTitle => 'Dil';

  @override
  String get languageSystem => 'Telefonun dili';

  @override
  String get sectionMore => 'Diğer';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get unitTitle => 'Birim';

  @override
  String get tiltWater => 'Su, telefonun eğimini izlesin';

  @override
  String get yourName => 'Adın';

  @override
  String get cupSize => 'Bardağın';

  @override
  String get cupBody => 'Tek dokunuşla eklenen miktar.';

  @override
  String get addWidget => 'Ana ekrana widget ekle';

  @override
  String get exportData => 'Kayıtları dışa aktar (CSV)';

  @override
  String get privacyOptions => 'Reklam gizlilik seçenekleri';

  @override
  String version(String version) {
    return 'Sürüm $version';
  }

  @override
  String get permissionTitle => 'Hatırlatmaları açalım';

  @override
  String get permBullet1 => 'Yalnızca uyanık olduğun saatlerde';

  @override
  String get permBullet2 => 'Hedefe ulaşınca susar';

  @override
  String get permBullet3 => 'Bildirimden tek dokunuşla kaydet';

  @override
  String get permissionAllow => 'Hatırlatmalara izin ver';

  @override
  String get onbWelcomeTitle => 'Bu Bob.';

  @override
  String get onbWelcomeBody =>
      'Sen su içtikçe tankı dolar. Akşama ağzına kadar dolduralım.';

  @override
  String get onbStart => 'Başlayalım';

  @override
  String get onbNameTitle => 'Adın ne?';

  @override
  String get onbNameBody => 'Telefonunda kalır. İstersen boş bırak.';

  @override
  String get onbBodyTitle => 'Ne kadar su sana yeter?';

  @override
  String get onbBodyBody =>
      'Günlük hedefin kilona ve hareketine göre hesaplanır.';

  @override
  String get onbDayTitle => 'Günün nasıl?';

  @override
  String get onbDayBody => 'Hatırlatmalar yalnızca bu saatler arasında gelir.';

  @override
  String get onbExtras => 'İster misin?';

  @override
  String get onbPlanTitle => 'Günlük hedefin';

  @override
  String onbPlanTitleName(String name) {
    return '$name, günlük hedefin';
  }

  @override
  String onbPlanBody(int count, int minutes) {
    return 'Günde yaklaşık $count bardak eder. Uyanıkken $minutes dakikada bir hatırlatırım.';
  }

  @override
  String get onbFinish => 'Bob\'la tanış';

  @override
  String get newsTitle => 'Uygulama yenilendi';

  @override
  String get news1 =>
      'Bob artık bir ahtapot. Sen içtikçe tankı doluyor, hedefte ağzına kadar.';

  @override
  String get news2 => 'Haftalık ve aylık analizler, sana özel bir su planı.';

  @override
  String get news3 =>
      'Plus ile hedefin haftalık planına, havaya ve adımlarına uyuyor.';

  @override
  String get news4 =>
      'Adım sayar, hareket ve göz molası. İstediğini Özellikler\'den aç.';

  @override
  String get newsButton => 'Bir bakayım';

  @override
  String get adaptiveTitle => 'Hedefin gününe uysun';

  @override
  String get adaptiveBody =>
      'Spor günü, sıcak hava, bol adım: hedefin kendiliğinden artar.';

  @override
  String get adaptiveButton => 'Plus\'ın avantajlarını gör';

  @override
  String get adaptiveWeather => 'Hava durumu';

  @override
  String get adaptiveSteps => 'Adımlar';

  @override
  String get plusWeekBody =>
      'Sporu, yürüyüşü, işi günlerine yerleştir. O günlerin hedefi artar, öncesinde ve sonrasında hatırlatılır.';

  @override
  String get plusHeatBody => 'Şehrini seç. Hava ısınınca hedefin de artsın.';

  @override
  String get plusStepsBody =>
      'Çok yürüdüğün gün daha çok su gerekir. Hedefin adımlarına ayak uydurur.';

  @override
  String get compareSteps => 'Adımlara göre hedef';

  @override
  String get nudgeWidgetTitle => 'Su takibin ana ekranında dursun';

  @override
  String get nudgeWidgetBody =>
      'Uygulamayı açmadan ne kadar içtiğini gör, tek dokunuşla bir bardak ekle.';

  @override
  String get nudgeWidgetButton => 'Ana ekrana ekle';

  @override
  String get nudgePlusButton => 'Plus\'ı keşfet';

  @override
  String get planCardTitle => 'Haftanın su planını yap';

  @override
  String get planCardBody =>
      'Hareketli günlerini seç, o günlerin su hedefi kendiliğinden artsın.';

  @override
  String get planCardButton => 'Hadi, planımı yapalım';

  @override
  String get planCardReady => 'Planın seni bekliyor';

  @override
  String get planCardOpen => 'Planımı aç';

  @override
  String get planTryTitle => 'Bir aktiviteye dokun';

  @override
  String get planTryBody => 'Haftanın nasıl değiştiğini hemen gör.';

  @override
  String get planQuick => 'Haftanda neler var?';

  @override
  String get planQuickBody => 'Günleri ve süreyi sonra değiştirebilirsin.';

  @override
  String get planPreview =>
      'Şu an deniyorsun. Hedefinin plana uyması Plus ile.';

  @override
  String get exampleTitle => 'Bir günü dene';

  @override
  String get exampleBody =>
      'Adımların ve hava da hedefini değiştirir. Çubukları kaydır.';

  @override
  String exampleSteps(String steps) {
    return '$steps adım';
  }

  @override
  String get exampleTotal => 'O günün hedefi';

  @override
  String nudgePlusTitle(String name) {
    return '$name, bu senin için';
  }

  @override
  String get nudgePlusTitleNoName => 'Bu senin için';

  @override
  String nudgePlusStreak(int count) {
    return '$count gündür hedefini tutturuyorsun. Plus sana yakışır.';
  }

  @override
  String get nudgePlusBody => 'Sen suyunu iç, gerisini Plus düşünsün.';

  @override
  String get passYou => 'Sana özel';

  @override
  String get perkWeek => 'Haftana uyan hedef';

  @override
  String get perkWeather => 'Havaya göre ayar';

  @override
  String get perkAll => 'Tüm özellikler';

  @override
  String get fastIntroTitle => 'Su serbest, yemek beklesin';

  @override
  String get fastIntroBody =>
      'Günün belli saatlerinde yemek yemezsin, kalan saatlerde normal yersin. Su içmeye hiç ara vermezsin.';

  @override
  String fastPlan(int hours, int rest) {
    return '$hours saat yemek yok, $rest saat yemek zamanı';
  }

  @override
  String get fastLevel12 => 'Başlangıç için uygun. Büyük kısmı uykuda geçer.';

  @override
  String get fastLevel14 => '12 saat kolay geldiyse sıradaki adım.';

  @override
  String get fastLevel16 => 'En bilinen düzen. Çoğu kişi kahvaltıyı atlar.';

  @override
  String get fastLevel18 => 'Uzun bir aralık. Önce kısa olanlara alış.';

  @override
  String get fastBarFast => 'Yemek yok, su serbest';

  @override
  String get fastBarEat => 'Yemek zamanı';

  @override
  String fastExample(String from, String to) {
    return 'Örnek: Son lokman $from, sonraki öğünün $to.';
  }

  @override
  String get fastHoursTitle => 'Oruç saatlerinde';

  @override
  String get fastYes => 'Serbest';

  @override
  String get fastYesList => 'Su\nMaden suyu\nŞekersiz çay\nSade kahve';

  @override
  String get fastNo => 'Beklesin';

  @override
  String get fastNoList =>
      'Yemek, atıştırmalık\nSüt, ayran\nMeyve suyu\nŞekerli içecek';

  @override
  String get fastNotTitle => 'Karıştırılan oruçlar';

  @override
  String get fastNotRamadan => 'Ramazan orucu değil';

  @override
  String get fastNotRamadanBody =>
      'Ramazan orucunda gündüz su da içilmez. Burada su hep serbest.';

  @override
  String get fastNotWater => 'Su orucu değil';

  @override
  String get fastNotWaterBody =>
      'Su orucunda günlerce yalnızca su içilir. Burada her gün yemek yersin, yalnızca saatleri bellidir.';

  @override
  String get fastDrink => 'Su içmeye devam et';

  @override
  String get notifEmptyTitle => 'Bugün hiç su içmedin';

  @override
  String get notifGoalTitle => 'Hedef tamam!';

  @override
  String get notifGoalBody =>
      'Bob\'un tankı ağzına kadar doldu. Yarın görüşürüz.';
}

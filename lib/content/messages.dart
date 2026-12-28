import 'dart:math';

import '../data/models.dart';
import 'bilingual.dart';

/// Texts that are picked at random. Kept out of the ARB files because they are
/// also needed from background isolates, where there is no BuildContext.

/// Replaced by the store screenshot tool to get repeatable texts.
Random messageRandom = Random();

T pickRandom<T>(List<T> items) => items[messageRandom.nextInt(items.length)];

const _funny = [
  Bi("Don't forget to drink water.", 'Su içmeyi unutma.'),
  Bi(
    'Reward your body with a glass of water.',
    'Vücudunu bir bardak su ile ödüllendir.',
  ),
  Bi('Drink a glass of water for Bob.', 'Bob için bir bardak su iç.'),
  Bi('Your throat is dry, go drink some water.', 'Boğazın kurudu, git su iç.'),
  Bi(
    "I heard you're going to drink a glass of water.",
    'Bir bardak su içeceğini duydum.',
  ),
  Bi('Please give me a glass of water.', 'Lütfen bana bir bardak su ver.'),
  Bi(
    "I bet you can't drink water in 10 seconds.",
    'Bence 10 saniyede su içemezsin.',
  ),
  Bi("Why aren't you drinking water?", 'Su niye içmiyorsun?'),
  Bi(
    'Dude, drought is coming! Go drink a glass of water now!',
    'Dostum, kuraklık kapıda! Hemen bir bardak su iç!',
  ),
  Bi(
    "Didn't you hit your water goals today? Let's go!",
    'Bugün litreleri devirmedin mi? Hadi bakalım!',
  ),
  Bi(
    'A glass of water clears your mind. How about trying it?',
    'Bir bardak su, zihnini berraklaştırır. Denemeye ne dersin?',
  ),
  Bi(
    "Have you drunk enough water today? Let's have another glass!",
    'Bugün yeterince su içtin mi? Hadi bir bardak daha!',
  ),
  Bi(
    'Go drink some water, maybe it tastes better today.',
    'Hadi su iç, belki suyun tadı bugün daha güzeldir.',
  ),
  Bi("Drink your water, I'm not kidding!", 'Suyunu iç, şaka yapmıyorum!'),
  Bi(
    "It's time for a glass of water! How about drinking now?",
    'Bir bardak su zamanı! Şimdi içmeye ne dersin?',
  ),
  Bi(
    "Come on, your water is calling 'Drink me!'",
    "Hadi dostum, suyun sana 'beni iç' diyor!",
  ),
  Bi(
    'Are you planning to end the day without drinking water? Is this a joke?',
    'Bugün su içmeden günü kapatmayı mı planlıyorsun? Şaka mı bu?',
  ),
  Bi(
    'A glass of water? Not such a hard task, come on!',
    'Bir bardak su mu? Çok zor bir görev değil, hadi başla!',
  ),
  Bi(
    'Drink your water, you can thank me later!',
    'Suyunu iç, sonra teşekkür edebilirsin!',
  ),
  Bi(
    "Drinking water is free, don't miss the chance!",
    'Su içmek ücretsizdir, fırsatı kaçırma!',
  ),
  Bi(
    'Did you drink water today? Or are you always postponing it?',
    'Bugün su içtin mi? Yoksa hep mi erteliyorsun?',
  ),
  Bi(
    "Drink water! Because this notification won't say anything else!",
    'Su iç! Çünkü bu bildirim başka bir şey söylemeyecek!',
  ),
  Bi(
    "You thought about it but didn't drink, bravo! How do you take care of yourself like that?",
    'Düşündün ama su içmedin, bravo! Kendine nasıl iyi bakıyorsun öyle?',
  ),
  Bi(
    "This notification won't go away without drinking water, just so you know.",
    'Bu bildirim su içmeden gitmeyecek, benden söylemesi.',
  ),
  Bi(
    "Today is the perfect day to drink water, you'll be late tomorrow anyway.",
    'Bugün su içmek için mükemmel bir gün, yarın zaten geç kalmış olursun.',
  ),
  Bi(
    'Drink water! Because a great person like you deserves it.',
    'Su iç! Çünkü senin gibi harika bir insan bunu hak ediyor.',
  ),
  Bi(
    'Are you waiting to drink your water? Are we creating an epic moment?',
    'Suyu içmek için mi bekliyorsun? Efsane bir an mı yaratacağız?',
  ),
  Bi(
    "Life is hard, I know. But drinking a glass of water shouldn't be that difficult.",
    'Hayat zor, biliyorum. Ama bir bardak su içmek bu kadar da zor olmamalı.',
  ),
  Bi(
    "Sorry, this notification wouldn't bother you this much... if you had drunk water.",
    'Kusura bakma, bu bildirim seni bu kadar rahatsız etmezdi... Eğer su içseydin.',
  ),
  Bi(
    "If you're this strong, you can also manage to drink a glass of water!",
    'Bu kadar güçlüysen, bir bardak su içmeyi de başarabilirsin!',
  ),
  Bi(
    'Your body needs charging just like your phone. Drink water!',
    'Telefonun kadar vücudun da şarj edilmeye ihtiyaç duyuyor. Su iç!',
  ),
  Bi(
    'Did we have to send this many notifications for you to drink water? Come on!',
    'Su içmek için bu kadar bildirim göndermemiz mi gerekiyordu? Hadi ama!',
  ),
  Bi(
    "Drink a glass of water. You'll thank me!",
    'Bir bardak su iç. Bana teşekkür edeceksin!',
  ),
  Bi('Just one glass of water. Amazing!', 'Sadece bir bardak su. Muhteşem!'),
  Bi(
    'A sip of water says more than a thousand words: health, peace, energy.',
    'Bir yudum su, bin kelimeden daha çok şey anlatır: Sağlık, huzur, enerji.',
  ),
  Bi(
    'Drinking water refreshes the soul. Come on, drink a glass!',
    'Su içmek ruhu dinlendirir, hadi bir bardak iç!',
  ),
  Bi(
    'Bob is sad because you forgot to drink. One glass and he is happy again!',
    'Bob su içmeyi unuttuğun için üzülüyor. Bir bardak su iç, Bob mutlu olsun!',
  ),
  Bi(
    'Will you drink a glass of water for me?',
    'Benim için bir bardak su içer misin?',
  ),
  Bi(
    'Excuse me, where can I get some water from?',
    'Pardon, acaba nereden su içebilirim?',
  ),
  Bi(
    'I already drank my glass of water. Your turn.',
    'Ben bir bardak suyumu içtim. Sıra sende.',
  ),
  Bi(
    "I bet you can't finish a glass of water in one go!",
    'Bahse girerim bir bardak suyu bitiremezsin!',
  ),
  Bi('I drank more water than you today.', 'Bugün senden daha fazla su içtim.'),
  Bi(
    "I'll reach my goal before you today.",
    'Bugün hedefime senden önce ulaşırım.',
  ),
  Bi(
    'Drinking water is like exercising, but much less exhausting!',
    'Su içmek spor yapmak gibi, ama çok daha az yorucu!',
  ),
  Bi(
    'Bob checked the water level. Then he looked at you.',
    'Bob su seviyesine baktı. Sonra dönüp sana baktı.',
  ),
  Bi(
    "Bob is a fish. He can't fill a glass. You, however...",
    'Bob balık, bardak dolduramıyor. Sen doldurabiliyorsun ama.',
  ),
  Bi(
    'The water is right there. So are you. What are we waiting for?',
    'Su orada, sen buradasın. Aranızda ne var?',
  ),
  Bi(
    "Coffee doesn't count as a personality. Water does. Drink some.",
    'Kahve bir kişilik özelliği değil. Su da değil ama en azından işe yarıyor.',
  ),
  Bi(
    'Your plant got water today. Did you?',
    'Saksıdaki çiçek bile bugün su içti. Ya sen?',
  ),
  Bi(
    'Breaking news: a glass of water was seen near you, untouched.',
    'Son dakika: Yakınında dokunulmamış bir bardak su görüldü.',
  ),
  Bi(
    'You have opened your phone 40 times today. Open a bottle once.',
    'Bugün telefonu kırk kere açtın. Şişeyi de bir kere aç.',
  ),
  Bi(
    'This is a gentle nudge. The next one will be a fish.',
    'Bu nazik bir hatırlatma. Bir sonrakini Bob yazacak.',
  ),
  Bi(
    'Nobody ever said: I wish I had drunk less water today.',
    "Kimse akşam olunca 'keşke bugün daha az su içseydim' demedi.",
  ),
  Bi(
    'You reply to emails faster than this.',
    'E-postalara bundan daha hızlı cevap veriyorsun.',
  ),
  Bi(
    'Hydration loading... stuck at 1%. Please insert water.',
    "Su seviyesi yükleniyor... %1'de takıldı. Lütfen su ekleyin.",
  ),
  Bi(
    'Your kidneys sent me. They were very polite about it.',
    'Beni böbreklerin gönderdi. Çok kibarca rica ettiler.',
  ),
  Bi(
    'One glass now, or ten reminders later. Your call.',
    'Ya şimdi bir bardak su, ya da sonra on bildirim. Seçim senin.',
  ),
  Bi(
    "I would drink it for you, but I'm a notification.",
    'Senin yerine içerdim ama ben bir bildirimim.',
  ),
  Bi(
    'The tap misses you. It has been dripping all day.',
    'Musluk seni özledi. Bütün gün damladı durdu.',
  ),
  Bi(
    'Tea is mostly water. Imagine what plain water can do.',
    'Çayın çoğu su. Bir de sadesini düşün.',
  ),
  Bi(
    'Swiping this away burns zero calories. Walking to the kitchen burns some.',
    'Bu bildirimi kaydırmak kalori yaktırmaz. Mutfağa yürümek yaktırır.',
  ),
  Bi(
    'You two should meet: you, water. Water, you.',
    'Tanıştırayım: Sen, su. Su, sen.',
  ),
  Bi(
    'Plot twist: the hero drinks the water.',
    'Ters köşe: Filmin sonunda kahraman suyu içiyor.',
  ),
  Bi("That thirst won't solve itself.", 'O susuzluk kendi kendine geçmeyecek.'),
  Bi(
    'Meeting could have been an email. This could have been a glass of water.',
    'O toplantı bir e-posta olabilirdi. Bu bildirim de bir bardak su.',
  ),
  Bi(
    'Water: zero sugar, zero calories, zero excuses.',
    'Su: Sıfır şeker, sıfır kalori, sıfır bahane.',
  ),
  Bi(
    'Your future self just called. They said thanks for the glass.',
    'Akşamki halin aradı, içtiğin bardak için teşekkür etti. Daha içmedin mi?',
  ),
  Bi('Do it for the fish.', 'Kendin için değilse balık için.'),
];

const _plain = [
  Bi('Time for a glass of water.', 'Bir bardak su zamanı.'),
  Bi(
    'A glass now keeps you on track.',
    'Şimdi bir bardak, günün hedefini rahatlatır.',
  ),
  Bi('Water break.', 'Su molası.'),
  Bi("You haven't logged water for a while.", 'Bir süredir su kaydetmedin.'),
  Bi('Your next glass is due.', 'Sıradaki bardağının zamanı geldi.'),
  Bi(
    'A few sips are enough to get going.',
    'Başlamak için birkaç yudum yeter.',
  ),
  Bi('Keep water within reach.', 'Suyu elinin altında tut.'),
  Bi('Small and regular works best.', 'Azar azar ve düzenli içmek en iyisi.'),
  Bi('Have some water before you continue.', 'Devam etmeden önce biraz su iç.'),
  Bi(
    'Your body will thank you for a glass.',
    'Vücuduna bir bardak su iyi gelir.',
  ),
  Bi('A short break, a glass of water.', 'Kısa bir mola, bir bardak su.'),
  Bi('Time to drink and log it.', 'Su iç ve kaydet.'),
];

const _coach = [
  Bi('Glass in hand. Now.', 'Bardağı eline al. Şimdi.'),
  Bi('No negotiation. One glass.', 'Pazarlık yok. Bir bardak.'),
  Bi('You set this goal. Keep your word.', 'Bu hedefi sen koydun. Sözünü tut.'),
  Bi('Discipline is a glass at a time.', 'Disiplin, bardak bardak kurulur.'),
  Bi('Up. Water. Back to it.', 'Kalk. Su iç. Devam et.'),
  Bi("Don't wait for thirst. Move.", 'Susamayı bekleme. Harekete geç.'),
  Bi("Champions don't skip water breaks.", 'Şampiyonlar su molasını atlamaz.'),
  Bi(
    'Two minutes from now this will be done. Go.',
    'İki dakikaya bitmiş olacak. Hadi.',
  ),
  Bi("Excuses don't hydrate.", 'Bahane susuzluğu gidermez.'),
  Bi(
    'Same time, same glass, better you.',
    'Aynı saat, aynı bardak, daha iyi bir sen.',
  ),
  Bi(
    'You are one glass away from being on track.',
    'Tempoyu yakalamana bir bardak var.',
  ),
  Bi(
    'Finish the glass. Then finish the task.',
    'Önce bardağı bitir, sonra işi.',
  ),
];

List<Bi> reminderMessages(ReminderTone tone) => switch (tone) {
  ReminderTone.funny => _funny,
  ReminderTone.plain => _plain,
  ReminderTone.coach => _coach,
};

/// Hands out reminder texts in random order without repeating one before all
/// others had their turn.
class MessageDeck {
  MessageDeck(this._all);

  final List<Bi> _all;
  var _left = <Bi>[];

  Bi next() {
    if (_left.isEmpty) _left = [..._all]..shuffle(messageRandom);
    return _left.removeLast();
  }
}

/// What Bob the fish says when he is tapped.
enum BobMood { calm, low, full, night }

const _bob = <BobMood, List<Bi>>{
  BobMood.calm: [
    Bi('I am Bob. I drink water.', 'Ben Bob. Su içerim.'),
    Bi(
      'A glass of water refreshes you. Bob never forgets that.',
      'Bir bardak su seni canlandırır. Bob bunu hiç unutmuyor.',
    ),
    Bi('Your body needs water.', 'Vücudunun suya ihtiyacı var.'),
    Bi('I really love water.', 'Suyu çok seviyorum.'),
    Bi(
      'Did you know? A cucumber is almost entirely water.',
      'Duydun mu? Salatalığın neredeyse tamamı suymuş.',
    ),
    Bi(
      'More than half of you is water. The rest is excuses.',
      'Vücudunun yarısından fazlası su. Geri kalanı bahane.',
    ),
    Bi(
      'A headache can be thirst in disguise. Try a glass first.',
      'Baş ağrısının bir nedeni susuzluk olabilir. Önce bir bardak su dene.',
    ),
    Bi(
      'I drank more water than you today.',
      'Bugün senden daha fazla su içtim.',
    ),
    Bi('Water is very precious to me!', 'Su benim için çok değerli!'),
  ],
  BobMood.low: [
    Bi("Bob is sad because you didn't drink.", 'Bob su içmediğin için üzüldü.'),
    Bi('I can touch the bottom. Help?', 'Karnım kuma değiyor. Yardım?'),
    Bi('The water is taking its time today.', 'Su bugün biraz ağırdan alıyor.'),
    Bi('One glass and I can swim again.', 'Bir bardak iç, yine rahat yüzeyim.'),
  ],
  BobMood.full: [
    Bi(
      'Bob is happy because he gets enough water every day.',
      'Bob mutlu, çünkü her gün yeterince su içiyor.',
    ),
    Bi(
      'I admire how determined you are.',
      'Su içme konusundaki kararlılığına hayranım.',
    ),
    Bi('Now this is what I call an ocean.', 'İşte ben buna okyanus derim.'),
    Bi(
      'Goal reached. I am off to swim a victory lap.',
      'Hedef tamam. Ben zafer turuna çıkıyorum.',
    ),
  ],
  BobMood.night: [
    Bi('Shh! Bob is asleep.', 'Sessiz ol! Bob uyuyor.'),
    Bi(
      'Bob had some water before going to sleep.',
      'Bob uyumadan önce suyunu içti.',
    ),
    Bi('zzzZZZ', 'zzzZZZ'),
  ],
};

String bobLine(BobMood mood, String languageCode) =>
    pickRandom(_bob[mood]!).of(languageCode);

const moveMessages = [
  Bi(
    'You have been sitting for a while. Stand up and stretch.',
    'Bir süredir oturuyorsun. Kalk, biraz esne.',
  ),
  Bi(
    'Your chair needs a break from you.',
    'Sandalyenin senden biraz ayrı kalmaya ihtiyacı var.',
  ),
  Bi(
    'Two minutes of walking. The work will still be there.',
    'İki dakika yürü. İş kaçmıyor, maalesef.',
  ),
  Bi(
    'Roll your shoulders. They have been holding up the whole day.',
    'Omuzlarını çevir. Bütün günü onlar taşıdı.',
  ),
  Bi('Walk to the window and back.', 'Pencereye kadar yürü, geri dön.'),
  Bi(
    'Your back called. It would like to be straight for a minute.',
    'Sırtın aradı, bir dakika dik durmak istiyormuş.',
  ),
  Bi(
    'Refill your glass on foot. Two goals, one trip.',
    'Bardağını yürüyerek doldur. Tek seferde iki hedef.',
  ),
  Bi(
    'Stand up. Reach for the ceiling. You get points for trying.',
    'Ayağa kalk, tavana uzan. Değemesen de sayılır.',
  ),
  Bi(
    'Take the stairs, even if you have nothing to do there.',
    'Merdivenden in, sonra geri çık. Nedenini kimse sormaz.',
  ),
  Bi(
    'Sitting is not a sport. Move a little.',
    'Oturmak spor değil. Biraz hareket et.',
  ),
];

const eyeMessages = [
  Bi(
    'Look at something far away for 20 seconds.',
    '20 saniye uzaktaki bir şeye bak.',
  ),
  Bi(
    'Your eyes have seen enough screen. Look out of the window.',
    'Gözlerin ekrana doydu. Biraz pencereden dışarı bak.',
  ),
  Bi('Blink slowly ten times.', 'On kez yavaşça göz kırp.'),
  Bi('The horizon misses you.', 'Ufuk seni özledi. Bir bak.'),
  Bi(
    "Rest your eyes. The pixels won't go anywhere.",
    'Gözlerini dinlendir. Pikseller bir yere gitmez.',
  ),
];

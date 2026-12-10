import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppLanguageController extends ChangeNotifier {
  String _speakingCode = 'am';

  String get speakingCode => _speakingCode;

  void load() {
    final box = Hive.box('LocalDB');
    _speakingCode =
        box.get('preferred_speaking_language', defaultValue: 'am').toString();
  }

  Future<void> setSpeakingLanguage(String code) async {
    if (!CourseLanguage.supported.any((language) => language.code == code)) {
      return;
    }
    if (_speakingCode == code) {
      await Hive.box('LocalDB').put('preferred_speaking_language', code);
      return;
    }
    _speakingCode = code;
    await Hive.box('LocalDB').put('preferred_speaking_language', code);
    notifyListeners();
  }

  CourseLanguage get language => CourseLanguage.byCode(_speakingCode);
}

class CourseLanguage {
  final String code;
  final String name;
  final String locale;

  const CourseLanguage({
    required this.code,
    required this.name,
    required this.locale,
  });

  static const supported = <CourseLanguage>[
    CourseLanguage(code: 'am', name: 'Amharic', locale: 'am-ET'),
    CourseLanguage(code: 'ti', name: 'Tigrigna', locale: 'ti-ET'),
    CourseLanguage(code: 'om', name: 'Afaan Oromo', locale: 'om-ET'),
    CourseLanguage(code: 'aa', name: 'Afar', locale: 'aa-ET'),
    CourseLanguage(code: 'so', name: 'Somali', locale: 'so-ET'),
    CourseLanguage(code: 'en', name: 'English', locale: 'en-ET'),
  ];

  String localizedName(String knownLanguageCode) {
    const names = <String, Map<String, String>>{
      'am': {
        'am': 'አማርኛ',
        'ti': 'ትግርኛ',
        'om': 'ኦሮሞኛ',
        'aa': 'አፋርኛ',
        'so': 'ሶማሊኛ',
        'en': 'እንግሊዝኛ'
      },
      'ti': {
        'am': 'አማርኛ',
        'ti': 'ትግርኛ',
        'om': 'ኦሮሞኛ',
        'aa': 'አፋርኛ',
        'so': 'ሶማሊኛ',
        'en': 'እንግሊዝኛ'
      },
      'om': {
        'am': 'Afaan Amaaraa',
        'ti': 'Afaan Tigiree',
        'om': 'Afaan Oromoo',
        'aa': 'Afaan Afaan Oromoo',
        'so': 'Af-Soomaali',
        'en': 'Afaan Ingilizii'
      },
      'aa': {
        'am': 'Amharic',
        'ti': 'Tigrigna',
        'om': 'Oromo',
        'aa': 'Afar',
        'so': 'Somali',
        'en': 'English'
      },
      'so': {
        'am': 'Amhariga',
        'ti': 'Tigrinya',
        'om': 'Afaan Oromo',
        'aa': 'Afar',
        'so': 'Soomaali',
        'en': 'Ingiriisi'
      },
      'en': {
        'am': 'Amharic',
        'ti': 'Tigrigna',
        'om': 'Afaan Oromo',
        'aa': 'Afar',
        'so': 'Somali',
        'en': 'English'
      },
    };
    return names[knownLanguageCode]?[code] ?? name;
  }

  static CourseLanguage byCode(String code) => supported.firstWhere(
        (language) => language.code == code,
        orElse: () => supported.last,
      );

  String interfaceText(String key) {
    const labels = <String, Map<String, String>>{
      'whichSpeak': {
        'am': 'የትኛውን ቋንቋ ትናገራለህ?',
        'ti': 'ኣየ ቋንቋ ትዛረብ?',
        'om': 'Afaan kam dubbattaa?',
        'aa': 'Macca afak?',
        'so': 'Luqadee ku hadashaa?',
        'en': 'Which language can you speak?'
      },
      'whichLearn': {
        'am': 'የትኛውን ቋንቋ መማር ትፈልጋለህ?',
        'ti': 'ኣየ ቋንቋ ክትማር ትደሊ?',
        'om': 'Afaan kam baruu barbaadda?',
        'aa': 'Macca barittak?',
        'so': 'Luqadee rabtaa inaad barato?',
        'en': 'Which language do you want to learn?'
      },
      'whichLevel': {
        'am': 'የትኛውን ደረጃ መማር ትፈልጋለህ?',
        'ti': 'ኣየ ደረጃ ክትማር ትደሊ?',
        'om': 'Sadarkaa kam baruu barbaadda?',
        'aa': 'Macca level barittak?',
        'so': 'Heerkee rabtaa inaad barato?',
        'en': 'What level do you want to learn?'
      },
      'iSpeak': {
        'am': 'አናጋሪ ቋንቋ',
        'ti': 'ዝዛረቦ ቋንቋ',
        'om': 'Afaan ani dubbadhu',
        'aa': 'Annu afak',
        'so': 'Luuqadda aan ku hadlayo',
        'en': 'I speak'
      },
      'iWant': {
        'am': 'መማር የምፈልገው',
        'ti': 'ክለምድ ዝደሊ',
        'om': 'Afaan ani baruu barbaadu',
        'aa': 'Anu baritak afak',
        'so': 'Waxaan rabaa inaan barto',
        'en': 'I want to learn'
      },
      'goal': {
        'am': 'የትምህርት ደረጃ',
        'ti': 'ደረጃ መዓርጊ',
        'om': 'Sadarkaa barnootaa',
        'aa': 'Baratto leelo',
        'so': 'Heerka bartidda',
        'en': 'Certificate goal level'
      },
      'grammar': {
        'am': 'ሰዋሰው',
        'ti': 'ሰዋሰው',
        'om': 'Seera jechootaa',
        'aa': 'Gramarrak',
        'so': 'Naxwaha',
        'en': 'Grammar note'
      },
      'listen': {
        'am': 'አዳምጥ',
        'ti': 'ስምዐ',
        'om': 'Dhaggeeffadhu',
        'aa': 'Simatey',
        'so': 'Dhagayso',
        'en': 'Listen'
      },
      'speak': {
        'am': 'ተናገር',
        'ti': 'ተዛረብ',
        'om': 'Dubbi',
        'aa': 'Dubaah',
        'so': 'Hadli',
        'en': 'Speak'
      },
      'stop': {
        'am': 'አቁም',
        'ti': 'ደው በል',
        'om': 'Dhaabi',
        'aa': 'Ciggil',
        'so': 'Jooji',
        'en': 'Stop'
      },
      'quiz': {
        'am': 'ፈተና ጀምር',
        'ti': 'ፈተና ጀምር',
        'om': 'Qormaata eegali',
        'aa': 'Imtihan ab',
        'so': 'Bilow imtixaanka',
        'en': 'Start quiz'
      },
      'correct': {
        'am': 'ትክክል!',
        'ti': 'ቅኑዕ!',
        'om': 'Sirrii!',
        'aa': 'Sahih!',
        'so': 'Sax!',
        'en': 'Correct'
      },
      'tryAgain': {
        'am': 'እንደገና ሞክር',
        'ti': 'እንደገና ፈትን',
        'om': 'Ammas yaali',
        'aa': 'Daga marah',
        'so': 'Mar kale tijaabi',
        'en': 'Try again'
      },
      'courses': {
        'am': 'ትምህርቶች',
        'ti': 'ትምህርቲ',
        'om': 'Koorsoota',
        'aa': 'Koorsoota',
        'so': 'Koorsada',
        'en': 'Courses'
      },
      'choosePair': {
        'am': 'የቋንቋ ጥንድዎን ይምረጡ',
        'ti': 'ጥንድ ቋንቋ ምረጹ',
        'om': 'Cimdii afaanii filadhu',
        'aa': 'Afak lidi filti',
        'so': 'Dooro lammaanaha luqadda',
        'en': 'Choose your course language pair'
      },
      'learningProgress': {
        'am': 'የትምህርት እድገት',
        'ti': 'ዕድገት ትምህርቲ',
        'om': 'Gudina barnootaa',
        'aa': 'Baratto yassoo',
        'so': 'Horumarka waxbarashada',
        'en': 'Learning progress'
      },
      'step': {
        'am': 'ደረጃ {step} ከ 3',
        'ti': 'ደረጃ {step} ካብ 3',
        'om': 'Sadarkaa {step} irraa 3',
        'aa': 'Maru {step} - 3',
        'so': 'Tallaabo {step} ka 3',
        'en': 'Step {step} of 3'
      },
      'continue': {
        'am': 'ቀጥል',
        'ti': 'ቀጽል',
        'om': 'Itti fufi',
        'aa': 'Gabita',
        'so': 'Sii wad',
        'en': 'Continue'
      },
      'continueLogin': {
        'am': 'ወደ መግቢያ ቀጥል',
        'ti': 'ናብ መእተዊ ቀጽል',
        'om': 'Gara seensatti itti fufi',
        'aa': 'Login fan',
        'so': 'Sii wad galitaanka',
        'en': 'Continue to login'
      },
      'skip': {
        'am': 'ዝለል',
        'ti': 'ዝለል',
        'om': 'Irra darbi',
        'aa': 'Gubba',
        'so': 'Ka bood',
        'en': 'Skip'
      },
      'alphabet': {
        'am': 'ለማንበብ ሊገለጥ',
        'ti': 'ፊደላት ምልላይ',
        'om': 'Alphabeeti baradhu',
        'aa': 'Alphabet bar',
        'so': 'Barashada alifbeetada',
        'en': 'Introduction / Learning the alphabet'
      },
      'vocabulary': {
        'am': 'የቃላት ክምችት',
        'ti': 'ቃላት',
        'om': 'Jechoota',
        'aa': 'Vocabulary',
        'so': 'Erayada',
        'en': 'Vocabulary'
      },
      'phrases': {
        'am': 'ሐረጎችና መግለጫዎች',
        'ti': 'ሓረጋትን ኣቃሓትን',
        'om': 'Himaawwaniifi ibsa',
        'aa': 'Phrases',
        'so': 'Weedhaha',
        'en': 'Phrases and Expressions'
      },
      'dialogues': {
        'am': 'ውይይቶችና ንግግሮች',
        'ti': 'ዝርርባትን ዕላላታትን',
        'om': 'Haasawaa fi walhaasa',
        'aa': 'Dialogues',
        'so': 'Wadahadalka',
        'en': 'Dialogues and Conversations'
      },
      'culture': {
        'am': 'የባህል መረጃ',
        'ti': 'ህብረተሰብና ባህሊ',
        'om': 'Aadaa',
        'aa': 'Culture',
        'so': 'Dhaqanka',
        'en': 'Cultural Insights'
      },
      'writing': {
        'am': 'ጽሁፍ',
        'ti': 'ጽሑፍ',
        'om': 'Barreessuu',
        'aa': 'Writing',
        'so': 'Qorista',
        'en': 'Writing'
      },
      'practiceWriting': {
        'am': 'ጽሁፍ ልምምድ',
        'ti': 'ንምጽሓፍ ልምምድ',
        'om': 'Shaakala barreessuu',
        'aa': 'Writing practice',
        'so': 'Layliga qorista',
        'en': 'Practice writing'
      },
      'reading': {
        'am': 'ንባብ',
        'ti': 'ንባብ',
        'om': 'Dubbisa',
        'aa': 'Qara',
        'so': 'Akhris',
        'en': 'Reading'
      },
      'listening': {
        'am': 'አያያዝ',
        'ti': 'ምስማዕ',
        'om': 'Dhaggeeffachuu',
        'aa': 'Sima',
        'so': 'Dhageysi',
        'en': 'Listening'
      },
      'speaking': {
        'am': 'ንግግር',
        'ti': 'ዝርርብ',
        'om': 'Dubbachuu',
        'aa': 'Dubbo',
        'so': 'Hadalka',
        'en': 'Speaking'
      },
      'practice': {
        'am': 'ልምምድዎ',
        'ti': 'ልምምድኩም',
        'om': 'Shaakala kee',
        'aa': 'Dugga',
        'so': 'Layligaaga',
        'en': 'Your practice'
      },
      'welcomeBack': {
        'am': 'እንኳን በደህና ተመለሱ',
        'ti': 'እንኳዕ ብደሓን ተመሊስኩም',
        'om': 'Baga nagaan deebiitan',
        'aa': 'Nagaya tuclaya',
        'so': 'Ku soo noqotay',
        'en': 'WELCOME BACK'
      },
      'ready': {
        'am': 'ለመማር ዝግጁ?',
        'ti': 'ንምምሃር ድሉው?',
        'om': 'Barachuuf qophiidhaa?',
        'aa': 'Barke gorfaa?',
        'so': 'Ma u diyaar tahay inaad barato?',
        'en': 'Ready to learn?'
      },
      'hello': {
        'am': 'ሰላም',
        'ti': 'ሰላም',
        'om': 'Akkam',
        'aa': 'Nagaya',
        'so': 'Salaan',
        'en': 'Hello'
      },
      'yourCourse': {
        'am': 'ኮርስዎ',
        'ti': 'ኮርስኩም',
        'om': 'Koorso kee',
        'aa': 'Koorso',
        'so': 'Koorsadaada',
        'en': 'Your course'
      },
      'lessonsLoading': {
        'am': 'ትምህርቶች አልተገኙም።',
        'ti': 'ትምህርቲ ኣይተረኸቡን።',
        'om': 'Barnoonni hin argamne.',
        'aa': 'Lesson hin fanah.',
        'so': 'Casharada lama helin.',
        'en': 'Lessons could not be loaded.'
      },
      'lessonsComplete': {
        'am': 'ትምህርቶች ተጠናቀዋል',
        'ti': 'ትምህርቲ ተወዳዲአ',
        'om': 'Barnoonni xumuraman',
        'aa': 'Lessoniy darbax',
        'so': 'Casharada waa la dhammeeyay',
        'en': 'lessons complete'
      },
      'login': {
        'am': 'ግባ',
        'ti': 'እተው',
        'om': 'Seeni',
        'aa': 'Gal',
        'so': 'Soo gal',
        'en': 'Log In'
      },
      'register': {
        'am': 'ይመዝገቡ',
        'ti': 'ተመዝግብ',
        'om': 'Galmaa’i',
        'aa': 'Qaxali',
        'so': 'Isdiiwaangali',
        'en': 'Register'
      },
      'signUp': {
        'am': 'ይመዝገቡ',
        'ti': 'ተመዝግብ',
        'om': 'Galmaa’i',
        'aa': 'Qaxali',
        'so': 'Isdiiwaangali',
        'en': 'Sign up'
      },
      'noAccount': {
        'am': 'መለያ የለዎትም?',
        'ti': 'ኣካውንት የብልኩምን?',
        'om': 'Akkaawuntii hin qabduu?',
        'aa': 'Accountak leetey?',
        'so': 'Akoon ma lihid?',
        'en': 'Don’t have an account?'
      },
      'alreadyAccount': {
        'am': 'መለያ አለዎት?',
        'ti': 'ኣካውንት ኣለኩም?',
        'om': 'Akkaawuntii qabduu?',
        'aa': 'Accountak lehay?',
        'so': 'Akoon hore u leedahay?',
        'en': 'Already have an account?'
      },
      'instructorLogin': {
        'am': 'የአስተማሪ መግቢያ?',
        'ti': 'መእተዊ መምህር?',
        'om': 'Seensa barsiisotaa?',
        'aa': 'Instructor login?',
        'so': 'Gelitaanka macallinka?',
        'en': 'Instructor Login?'
      },
      'clickHere': {
        'am': 'እዚህ ጠቅ ያድርጉ',
        'ti': 'ኣብዚ ጠውቑ',
        'om': 'As tuqi',
        'aa': 'Taa sumbili',
        'so': 'Halkan guji',
        'en': 'Click here'
      },
      'enterEmail': {
        'am': 'ኢሜይልዎን ያስገቡ',
        'ti': 'ኢመይልኩም ኣእትዉ',
        'om': 'Imeelii kee galchi',
        'aa': 'Email kitaak',
        'so': 'Geli iimaylkaaga',
        'en': 'Enter your email'
      },
      'password': {
        'am': 'የይለፍ ቃል',
        'ti': 'መሕለፊ ቃል',
        'om': 'Jecha iccitii',
        'aa': 'Passwordak',
        'so': 'Furaha sirta ah',
        'en': 'Password'
      },
      'chooseLevel': {
        'am': 'ደረጃውን ይምረጡ። ትምህርቶችን ያጠናቅቁ።',
        'ti': 'ደረጃ ምረጽ። ትምህርቲ ፈጺምካ።',
        'om': 'Sadarkaa filadhaa. Barnoota xumuraa.',
        'aa': 'Level filitak.',
        'so': 'Dooro heerka aad rabto. Dhammaystir casharada.',
        'en':
            'Choose the level you want to achieve. Complete the lessons in your learning path.'
      },
      'pathTo': {
        'am': 'የመሄድያ መንገድ',
        'ti': 'መንገዲ ናብ',
        'om': 'Daandii gara',
        'aa': 'Fanti',
        'so': 'Jid dhan',
        'en': 'Your path to'
      },
      'prepared': {
        'am': 'ለዚህ ደረጃ ትምህርቶች በመዘጋጀት ላይ ናቸው።',
        'ti': 'ትምህርቲ ኣብዚ ደረጃ እናተዳለወ ኣሎ።',
        'om': 'Barnoonni sadarkaa kanaaf qophaa’u jiru.',
        'aa': 'Lessoniy baytummaa.',
        'so': 'Casharada heerkan waa la diyaarinayaa.',
        'en': 'Lessons for this level are being prepared.'
      },
      'viewCertificate': {
        'am': 'የምስክር ወረቀት ይመልከቱ',
        'ti': 'መምስክር ወረቀት ርአ',
        'om': 'Sertifikaateela ilaali',
        'aa': 'Certificate kuur',
        'so': 'Daawo shahaadada',
        'en': 'View certificate'
      },
      'leaderboard': {
        'am': 'የአሸናፊዎች ሰንጠረዥ',
        'ti': 'ሰሌዳ ኣሸናፊታት',
        'om': 'Kabaja sadarkaa',
        'aa': 'Leaderboard',
        'so': 'Shaxda hormoodka',
        'en': 'Leaderboard'
      },
      'loading': {
        'am': 'በመጫን ላይ...',
        'ti': 'ይጽዕን...',
        'om': 'Fe’amaa jira...',
        'aa': 'Loading...',
        'so': 'Waa la raroayaa...',
        'en': 'Loading...'
      },
      'notFound': {
        'am': 'መረጃ አልተገኘም',
        'ti': 'ሓበሬታ ኣይተረኸበን',
        'om': 'Odeeffannoon hin argamne',
        'aa': 'Data hin fanah',
        'so': 'Xog lama helin',
        'en': 'Not found'
      },
      'translateTo': {
        'am': 'ወደ ተመረጠው ቋንቋ ይተርጉሙ',
        'ti': 'ናብ ዝተመረጸ ቋንቋ ተርጉም',
        'om': 'Gara afaan filatetti hiiki',
        'aa': 'Afka filtey faca',
        'so': 'U turjun luqadda la doortay',
        'en': 'Translate to your preferred language'
      },
      'enterText': {
        'am': 'የሚተረጎም ጽሁፍ ያስገቡ',
        'ti': 'ጽሑፍ ንምትርጋም ኣእትዉ',
        'om': 'Barreeffama hiikamu galchi',
        'aa': 'Text facimak',
        'so': 'Geli qoraalka la turjumayo',
        'en': 'Enter text to translate'
      },
      'listeningDots': {
        'am': 'በመስማት ላይ...',
        'ti': 'ይስማዕ...',
        'om': 'Dhaggeeffamaa jira...',
        'aa': 'Simey',
        'so': 'Waa la dhageysanayaa...',
        'en': 'Listening...'
      },
      'incorrect': {
        'am': 'የተሳሳተ',
        'ti': 'ሕስው',
        'om': 'Dogoggora',
        'aa': 'Incorrect',
        'so': 'Qalad',
        'en': 'Incorrect'
      },
      'correctAnswer': {
        'am': 'ትክክለኛ መልስ',
        'ti': 'ቅኑዕ መልሲ',
        'om': 'Deebii sirrii',
        'aa': 'Correct answer',
        'so': 'Jawaabta saxda ah',
        'en': 'Correct Answer'
      },
      'gotIt': {
        'am': 'ገባኝ',
        'ti': 'ተረዲእየ',
        'om': 'Naaf gale',
        'aa': 'Fahak',
        'so': 'Waan fahmay',
        'en': 'Got it'
      },
      'awesome': {
        'am': 'አስደናቂ!',
        'ti': 'ብሉጽ!',
        'om': 'Baay’ee gaarii!',
        'aa': 'Awesome!',
        'so': 'Aad u fiican!',
        'en': 'Awesome!'
      },
      'continueLearning': {
        'am': 'ቀጥል',
        'ti': 'ቀጽል',
        'om': 'Itti fufi',
        'aa': 'Gabita',
        'so': 'Sii wad',
        'en': 'Continue'
      },
      'lessonsUnavailable': {
        'am': 'ትምህርቶች አልተገኙም። ቆይተው ይሞክሩ።',
        'ti': 'ትምህርቲ ኣይተረኸቡን። ደጊምኩም ፈትኑ።',
        'om': 'Barnoonni hin jiru. Deebi’aa yaalaa.',
        'aa': 'Lessons ma fanah.',
        'so': 'Casharada lama helin. Mar kale isku day.',
        'en': 'Lessons are not available yet. Please try again later.'
      },
      'loadingTranslation': {
        'am': 'በመተርጎም ላይ...',
        'ti': 'ይትርጎም...',
        'om': 'Hiikamaa jira...',
        'aa': 'Translation loading...',
        'so': 'Turjumidda...',
        'en': 'Translating...'
      },
      'editProfile': {
        'am': 'መገለጫ አርትዕ',
        'ti': 'መገለጽካ ኣርትዕ',
        'om': 'Profiili gulaali',
        'aa': 'Profile edit',
        'so': 'Wax ka beddel profile',
        'en': 'Edit Profile'
      },
      'settings': {
        'am': 'ቅንብሮች',
        'ti': 'ምስራዕ',
        'om': 'Qindeessaa',
        'aa': 'Settings',
        'so': 'Dejinta',
        'en': 'Settings'
      },
      'billing': {
        'am': 'ክፍያ ዝርዝሮች',
        'ti': 'ዝርዝር ክፍሊት',
        'om': 'Ibsa kaffaltii',
        'aa': 'Billing details',
        'so': 'Faahfaahinta lacag bixinta',
        'en': 'Billing Details'
      },
      'certification': {
        'am': 'የምስክር ወረቀቶች',
        'ti': 'ሰርተፊኬት',
        'om': 'Sertifikaata',
        'aa': 'Certification',
        'so': 'Shahaadooyin',
        'en': 'Certification'
      },
      'information': {
        'am': 'መረጃ',
        'ti': 'ሓበሬታ',
        'om': 'Odeeffannoo',
        'aa': 'Information',
        'so': 'Macluumaad',
        'en': 'Information'
      },
      'logout': {
        'am': 'ውጣ',
        'ti': 'ውጻእ',
        'om': 'Ba’i',
        'aa': 'Logout',
        'so': 'Ka bax',
        'en': 'Logout'
      },
      'learn': {
        'am': 'ተማር',
        'ti': 'ተምሃሮ',
        'om': 'Baradhu',
        'aa': 'Learn',
        'so': 'Baro',
        'en': 'Learn'
      },
      'leaders': {
        'am': 'አሸናፊዎች',
        'ti': 'ኣሸናፊታት',
        'om': 'Sadarkaa tokkoffaa',
        'aa': 'Leaders',
        'so': 'Hormoodka',
        'en': 'Leaders'
      },
      'translate': {
        'am': 'ተርጉም',
        'ti': 'ተርጉም',
        'om': 'Hiiki',
        'aa': 'Translate',
        'so': 'Turjun',
        'en': 'Translate'
      },
      'addLanguage': {
        'am': 'ቋንቋ ጨምር',
        'ti': 'ቋንቋ ወስኽ',
        'om': 'Afaan dabali',
        'aa': 'Language add',
        'so': 'Luqad ku dar',
        'en': 'Add language'
      },
      'whatLearn': {
        'am': 'ምን መማር ይፈልጋሉ?',
        'ti': 'ኣየ ክትማር ትደሊ?',
        'om': 'Ma baruu barbaadda?',
        'aa': 'Macca barittak?',
        'so': 'Maxaad rabtaa inaad barato?',
        'en': 'What would you like to learn?'
      },
      'selectedLanguage': {
        'am': 'ይህን ቋንቋ መርጠዋል',
        'ti': 'እዚ ቋንቋ ምረጽካዮ',
        'om': 'Kana filatteetta',
        'aa': 'Afak filtey',
        'so': 'Waxaad dooratay',
        'en': 'You have selected'
      },
      'tapContinue': {
        'am': 'ለመቀጠል እዚህ ይጫኑ',
        'ti': 'ንምቕጻል ኣብዚ ጠውቑ',
        'om': 'Itti fufuuf as tuqi',
        'aa': 'Gabitaak',
        'so': 'Halkan guji si aad u sii waddo',
        'en': 'Tap to continue'
      },
      'profile': {
        'am': 'መገለጫ',
        'ti': 'መግለጽ',
        'om': 'Profaayilii',
        'aa': 'Profile',
        'so': 'Profile',
        'en': 'Profile'
      },
      'basicWords': {
        'am': 'መሰረታዊ ቃላት',
        'ti': 'መሰረታዊ ቃላት',
        'om': 'Jechoota bu’uuraa',
        'aa': 'Basic words',
        'so': 'Erayo aasaasi ah',
        'en': 'Basic words'
      },
      'familyPeople': {
        'am': 'ቤተሰብና ሰዎች',
        'ti': 'ስድራን ሰባትን',
        'om': 'Maatii fi namoota',
        'aa': 'Family and people',
        'so': 'Qoyska iyo dadka',
        'en': 'Family and people'
      },
      'bodyParts': {
        'am': 'የሰውነት ክፍሎች',
        'ti': 'ህኩላት ኣካል',
        'om': 'Kutaa qaamaa',
        'aa': 'Body parts',
        'so': 'Qaybaha jirka',
        'en': 'Body parts'
      },
      'clothing': {
        'am': 'ልብስ',
        'ti': 'ክዳውንቲ',
        'om': 'Uffata',
        'aa': 'Clothing',
        'so': 'Dharka',
        'en': 'Clothing'
      },
      'numbers': {
        'am': 'ቁጥሮች',
        'ti': 'ቁጽርታት',
        'om': 'Lakkoofsota',
        'aa': 'Numbers',
        'so': 'Tirooyinka',
        'en': 'Numbers'
      },
      'colors': {
        'am': 'ቀለሞች',
        'ti': 'ሕብርታት',
        'om': 'Halluuwwan',
        'aa': 'Colors',
        'so': 'Midabada',
        'en': 'Colors'
      },
      'foodDrinks': {
        'am': 'ምግብና መጠጦች',
        'ti': 'መግብን መስተን',
        'om': 'Nyaataa fi dhugaatii',
        'aa': 'Food and drinks',
        'so': 'Cunto iyo cabitaano',
        'en': 'Food and drinks'
      },
      'done': {
        'am': 'ተጠናቀቀ',
        'ti': 'ተወዳእቲ',
        'om': 'Xumurame',
        'aa': 'Dugah',
        'so': 'Dhammaystiran',
        'en': 'Done'
      },
    };
    return labels[key]?[code] ?? labels[key]?['en'] ?? key;
  }
}

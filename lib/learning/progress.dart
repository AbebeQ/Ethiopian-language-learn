import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ethiopian_languages/learning/learning.dart';
import 'package:ethiopian_languages/progress_brain.dart/progress.dart';
import 'package:ethiopian_languages/models/course_language.dart';
import 'package:provider/provider.dart';

List<String> Vocabulary = [
  "Basic words",
  "Family and people",
  "Body parts",
  "Clothing",
  "Numbers",
  "Colors",
  "Food and drinks",
];

List<String> Vocabulary_Key = [
  "Basic_Words",
  "Numbers",
  "Colors_Data",
  "Food_Data",
  "Animals_Data",
  "Common_Objects_Data"
];

class IndProgress extends StatefulWidget {
  late String data;
  late ColorScheme dync;
  IndProgress({required this.dync, required this.data});
  @override
  State<IndProgress> createState() => _IndProgressState();
}

class _IndProgressState extends State<IndProgress> {
  progress prog = progress();

  String _vocabularyLabel(String vocabulary) {
    final language = context.watch<AppLanguageController>().language;
    return switch (vocabulary) {
      'Basic words' => language.interfaceText('basicWords'),
      'Family and people' => language.interfaceText('familyPeople'),
      'Body parts' => language.interfaceText('bodyParts'),
      'Clothing' => language.interfaceText('clothing'),
      'Numbers' => language.interfaceText('numbers'),
      'Colors' => language.interfaceText('colors'),
      'Food and drinks' => language.interfaceText('foodDrinks'),
      _ => vocabulary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isAlphabet = widget.data.toLowerCase().contains('alphabet') ||
        widget.data.toLowerCase().contains('learning the alphabet');

    if (isAlphabet) {
      final box = Hive.box('LocalDB');
      final learningCode =
          box.get('course_language', defaultValue: 'en').toString();
      final speakingCode =
          box.get('preferred_speaking_language', defaultValue: 'am').toString();
      final isAmharicSpeaker = speakingCode == 'am';
      final targetLanguage = CourseLanguage.byCode(learningCode);
      final targetTitleAmharic = {
        'am': 'የአማርኛ ፊደላት',
        'ti': 'የትግርኛ ፊደላት',
        'om': 'የኦሮሞኛ ፊደላት',
        'aa': 'የአፋርኛ ፊደላት',
        'so': 'የሶማሊኛ ፊደላት',
        'en': 'የእንግሊዝኛ ፊደላት',
      }[learningCode];

      if (learningCode == 'en' ||
          learningCode == 'om' ||
          learningCode == 'aa' ||
          learningCode == 'so') {
        const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        const amharicNames = [
          'ኤ',
          'ቢ',
          'ሲ',
          'ዲ',
          'ኢ',
          'ኤፍ',
          'ጂ',
          'ኤች',
          'አይ',
          'ጄ',
          'ኬ',
          'ኤል',
          'ኤም',
          'ኤን',
          'ኦ',
          'ፒ',
          'ኪዩ',
          'አር',
          'ኤስ',
          'ቲ',
          'ዩ',
          'ቪ',
          'ደብልዩ',
          'ኤክስ',
          'ዋይ',
          'ዜድ',
        ];

        return Scaffold(
          backgroundColor: widget.dync.surface,
          appBar: AppBar(
            title: Text(
              isAmharicSpeaker
                  ? (targetTitleAmharic ?? '${targetLanguage.name} alphabet')
                  : '${targetLanguage.name} alphabet',
              style: TextStyle(
                color: widget.dync.onPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            backgroundColor: widget.dync.primary,
            foregroundColor: widget.dync.onPrimary,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                color: widget.dync.primaryContainer,
                child: DataTable(
                  headingTextStyle: TextStyle(
                    color: widget.dync.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  dataTextStyle: TextStyle(
                    color: widget.dync.onPrimaryContainer,
                    fontSize: 18,
                  ),
                  columnSpacing: 24,
                  horizontalMargin: 18,
                  columns: [
                    DataColumn(
                      label: Text(isAmharicSpeaker ? 'አቢይ ፊደል' : 'Capital'),
                    ),
                    DataColumn(
                      label: Text(isAmharicSpeaker ? 'ንዑስ ፊደል' : 'Small'),
                    ),
                    DataColumn(
                      label: Text(isAmharicSpeaker ? 'አነባበብ' : 'Pronunciation'),
                    ),
                  ],
                  rows: List<DataRow>.generate(letters.length, (index) {
                    final uppercase = letters[index];
                    final lowercase = uppercase.toLowerCase();

                    return DataRow(
                      cells: [
                        DataCell(Text(uppercase)),
                        DataCell(Text(lowercase)),
                        DataCell(Text(amharicNames[index])),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      }

      if (learningCode == 'am' || learningCode == 'ti') {
        const families = <List<String>>[
          ['ሀ', 'ሁ', 'ሂ', 'ሃ', 'ሄ', 'ህ', 'ሆ'],
          ['ለ', 'ሉ', 'ሊ', 'ላ', 'ሌ', 'ል', 'ሎ'],
          ['ሐ', 'ሑ', 'ሒ', 'ሓ', 'ሔ', 'ሕ', 'ሖ'],
          ['መ', 'ሙ', 'ሚ', 'ማ', 'ሜ', 'ም', 'ሞ'],
          ['ሠ', 'ሡ', 'ሢ', 'ሣ', 'ሤ', 'ሥ', 'ሦ'],
          ['ረ', 'ሩ', 'ሪ', 'ራ', 'ሬ', 'ር', 'ሮ'],
          ['ሰ', 'ሱ', 'ሲ', 'ሳ', 'ሴ', 'ስ', 'ሶ'],
          ['ሸ', 'ሹ', 'ሺ', 'ሻ', 'ሼ', 'ሽ', 'ሾ'],
          ['ቀ', 'ቁ', 'ቂ', 'ቃ', 'ቄ', 'ቅ', 'ቆ'],
          ['በ', 'ቡ', 'ቢ', 'ባ', 'ቤ', 'ብ', 'ቦ'],
          ['ቨ', 'ቩ', 'ቪ', 'ቫ', 'ቬ', 'ቭ', 'ቮ'],
          ['ተ', 'ቱ', 'ቲ', 'ታ', 'ቴ', 'ት', 'ቶ'],
          ['ቸ', 'ቹ', 'ቺ', 'ቻ', 'ቼ', 'ች', 'ቾ'],
          ['ኀ', 'ኁ', 'ኂ', 'ኃ', 'ኄ', 'ኅ', 'ኆ'],
          ['ነ', 'ኑ', 'ኒ', 'ና', 'ኔ', 'ን', 'ኖ'],
          ['ኘ', 'ኙ', 'ኚ', 'ኛ', 'ኜ', 'ኝ', 'ኞ'],
          ['አ', 'ኡ', 'ኢ', 'ኣ', 'ኤ', 'እ', 'ኦ'],
          ['ከ', 'ኩ', 'ኪ', 'ካ', 'ኬ', 'ክ', 'ኮ'],
          ['ኸ', 'ኹ', 'ኺ', 'ኻ', 'ኼ', 'ኽ', 'ኾ'],
          ['ወ', 'ዉ', 'ዊ', 'ዋ', 'ዌ', 'ው', 'ዎ'],
          ['ዐ', 'ዑ', 'ዒ', 'ዓ', 'ዔ', 'ዕ', 'ዖ'],
          ['ዘ', 'ዙ', 'ዚ', 'ዛ', 'ዜ', 'ዝ', 'ዞ'],
          ['ዠ', 'ዡ', 'ዢ', 'ዣ', 'ዤ', 'ዥ', 'ዦ'],
          ['የ', 'ዩ', 'ዪ', 'ያ', 'ዬ', 'ይ', 'ዮ'],
          ['ደ', 'ዱ', 'ዲ', 'ዳ', 'ዴ', 'ድ', 'ዶ'],
          ['ጀ', 'ጁ', 'ጂ', 'ጃ', 'ጄ', 'ጅ', 'ጆ'],
          ['ገ', 'ጉ', 'ጊ', 'ጋ', 'ጌ', 'ግ', 'ጎ'],
          ['ጠ', 'ጡ', 'ጢ', 'ጣ', 'ጤ', 'ጥ', 'ጦ'],
          ['ጨ', 'ጩ', 'ጪ', 'ጫ', 'ጬ', 'ጭ', 'ጮ'],
          ['ጰ', 'ጱ', 'ጲ', 'ጳ', 'ጴ', 'ጵ', 'ጶ'],
          ['ጸ', 'ጹ', 'ጺ', 'ጻ', 'ጼ', 'ጽ', 'ጾ'],
          ['ፀ', 'ፁ', 'ፂ', 'ፃ', 'ፄ', 'ፅ', 'ፆ'],
          ['ፈ', 'ፉ', 'ፊ', 'ፋ', 'ፌ', 'ፍ', 'ፎ'],
          ['ፐ', 'ፑ', 'ፒ', 'ፓ', 'ፔ', 'ፕ', 'ፖ'],
        ];
        return Scaffold(
          backgroundColor: widget.dync.surface,
          appBar: AppBar(
            title: Text(
              isAmharicSpeaker
                  ? (targetTitleAmharic ?? '${targetLanguage.name} alphabet')
                  : '${targetLanguage.name} alphabet',
              style: TextStyle(
                color: widget.dync.onPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: widget.dync.primary,
            foregroundColor: widget.dync.onPrimary,
          ),
          body: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: MediaQuery.sizeOf(context).width,
                child: DataTable(
                  headingTextStyle: TextStyle(
                    color: widget.dync.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  dataTextStyle: TextStyle(
                    color: widget.dync.onPrimaryContainer,
                    fontSize: 26,
                    height: 1.15,
                  ),
                  columnSpacing: 22,
                  horizontalMargin: 16,
                  headingRowColor: WidgetStatePropertyAll(
                    widget.dync.primaryContainer,
                  ),
                  dataRowMinHeight: 56,
                  dataRowMaxHeight: 56,
                  columns: const [
                    DataColumn(label: Text('1st (ግዕዝ)')),
                    DataColumn(label: Text('2nd (ካዕብ)')),
                    DataColumn(label: Text('3rd (ሣልስ)')),
                    DataColumn(label: Text('4th (ራብዕ)')),
                    DataColumn(label: Text('5th (ኃምስ)')),
                    DataColumn(label: Text('6th (ሳድስ)')),
                    DataColumn(label: Text('7th (ሳብዕ)')),
                    DataColumn(label: Text('Labiovelars (ዲቃላ ሆሒያት)')),
                  ],
                  rows: List<DataRow>.generate(families.length, (index) {
                    const consonants = <String>[
                      'H',
                      'l',
                      'H',
                      'M',
                      'S',
                      'R',
                      'S',
                      'Sh',
                      'Q',
                      'B',
                      'V',
                      'T',
                      'Ch',
                      'H',
                      'N',
                      'Gn',
                      'A',
                      'K',
                      'H',
                      'W',
                      'A',
                      'Z',
                      'Zh',
                      'Y',
                      'D',
                      'J',
                      'G',
                      'Gg',
                      'T',
                      'Ch',
                      'P',
                      'Ts',
                      'Ts',
                      'F',
                      'p',
                    ];
                    const labializedByFamily = <String, String>{
                      'ለ': 'ሏ',
                      'ሐ': 'ሗ',
                      'መ': 'ሟ',
                      'ሠ': 'ሧ',
                      'ረ': 'ሯ',
                      'ሰ': 'ሷ',
                      'ሸ': 'ሿ',
                      'ቀ': 'ቋ',
                      'በ': 'ቧ',
                      'ቨ': 'ቯ',
                      'ተ': 'ቷ',
                      'ቸ': 'ቿ',
                      'ኀ': 'ኋ',
                      'ነ': 'ኗ',
                      'ኘ': 'ኟ',
                      'ከ': 'ኳ',
                      'ኸ': 'ዃ',
                      'ዘ': 'ዟ',
                      'ዠ': 'ዧ',
                      'ደ': 'ዷ',
                      'ጀ': 'ጇ',
                      'ገ': 'ጓ',
                      'ጠ': 'ጧ',
                      'ጨ': 'ጯ',
                      'ጰ': 'ጷ',
                      'ጸ': 'ጿ',
                      'ፈ': 'ፏ',
                      'ፐ': 'ፗ',
                    };
                    const labialPronunciationByFamily = <String, String>{
                      'ለ': 'lwa',
                      'ሐ': 'hwa',
                      'መ': 'mwa',
                      'ሠ': 'swa',
                      'ረ': 'rwa',
                      'ሰ': 'swa',
                      'ሸ': 'shwa',
                      'ቀ': 'qwa',
                      'በ': 'bwa',
                      'ቨ': 'vwa',
                      'ተ': 'twa',
                      'ቸ': 'chwa',
                      'ኀ': 'hwa',
                      'ነ': 'nwa',
                      'ኘ': 'gnwa',
                      'ከ': 'kwa',
                      'ኸ': 'khwa',
                      'ዘ': 'zwa',
                      'ዠ': 'zhwa',
                      'ደ': 'dwa',
                      'ጀ': 'jwa',
                      'ገ': 'gwa',
                      'ጠ': 'twa',
                      'ጨ': 'chwa',
                      'ጰ': 'pwa',
                      'ጸ': 'tswa',
                      'ፈ': 'fwa',
                      'ፐ': 'pwa',
                    };

                    final baseLetter = families[index][0];
                    final consonant = consonants[index];
                    final pronunciations = baseLetter == 'አ' ||
                            baseLetter == 'ዐ'
                        ? ['a', 'u', 'i', 'aa', 'ee', 'e', 'o']
                        : baseLetter == 'ኘ'
                            ? ['gne', 'gnu', 'gni', 'gna', 'gnie', 'gn', 'gno']
                            : baseLetter == 'ጠ'
                                ? ['te', 'tu', 'ti', 'ta', 'tie', 't', 'to']
                                : baseLetter == 'ጨ'
                                    ? [
                                        'che',
                                        'chu',
                                        'chi',
                                        'cha',
                                        'chie',
                                        'ch',
                                        'cho'
                                      ]
                                    : baseLetter == 'ጰ'
                                        ? [
                                            'pe',
                                            'pu',
                                            'pi',
                                            'pa',
                                            'pie',
                                            'p',
                                            'po'
                                          ]
                                        : baseLetter == 'ጸ' || baseLetter == 'ፀ'
                                            ? [
                                                'tse',
                                                'tsu',
                                                'tsi',
                                                'tsa',
                                                'tsie',
                                                'ts',
                                                'tso'
                                              ]
                                            : baseLetter == 'ፈ'
                                                ? [
                                                    'fe',
                                                    'fu',
                                                    'fi',
                                                    'fa',
                                                    'fie',
                                                    'f',
                                                    'fo'
                                                  ]
                                                : baseLetter == 'ፐ'
                                                    ? [
                                                        'pe',
                                                        'pu',
                                                        'pi',
                                                        'pa',
                                                        'pie',
                                                        'p',
                                                        'po'
                                                      ]
                                                    : [
                                                        '${consonant}e',
                                                        '${consonant}u',
                                                        '${consonant}i',
                                                        '${consonant}a',
                                                        '${consonant}ie',
                                                        consonant,
                                                        '${consonant}o',
                                                      ];

                    return DataRow(
                      cells: [
                        ...[0, 1, 2, 3, 4, 5, 6].map((columnIndex) {
                          return DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(families[index][columnIndex]),
                                Text(
                                  pronunciations[columnIndex],
                                  style: TextStyle(
                                    color: widget.dync.onPrimaryContainer
                                        .withValues(alpha: 0.75),
                                    fontSize: 12,
                                    height: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(labializedByFamily[baseLetter] ?? '—'),
                              if (labializedByFamily.containsKey(baseLetter))
                                Text(
                                  labialPronunciationByFamily[baseLetter] ?? '',
                                  style: const TextStyle(fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      }

      final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');

      return Scaffold(
        backgroundColor: widget.dync.surface,
        appBar: AppBar(
          title: const Text('Learning the alphabet'),
          backgroundColor: widget.dync.primary,
          foregroundColor: widget.dync.onPrimary,
        ),
        body: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: letters.length,
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                color: widget.dync.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  letters[index],
                  style: TextStyle(
                    color: widget.dync.onPrimaryContainer,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
        backgroundColor: widget.dync.surface,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              child: Center(
                child: Text(
                  widget.data == 'Vocabulary'
                      ? context
                          .watch<AppLanguageController>()
                          .language
                          .interfaceText('vocabulary')
                      : widget.data,
                  style: TextStyle(
                      color: widget.dync.onPrimary,
                      fontSize: 34,
                      fontWeight: FontWeight.bold),
                ),
              ),
              height: MediaQuery.of(context).size.height / 4,
              color: widget.dync.primary,
            ),
            Expanded(
              child: AlignedGridView.count(
                  padding: EdgeInsets.all(8),
                  crossAxisCount: 2,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                  itemCount: Vocabulary.length,
                  itemBuilder: (context, Index) {
                    return GestureDetector(
                      onTap: () {
                        !(Index <= prog.progress_get()[0])
                            ? {print("nothing")}
                            : {
                                Navigator.of(context)
                                    .pushReplacement(MaterialPageRoute(
                                        builder: (context) => questionsUi(
                                              topic: Vocabulary_Key[Index],
                                              dync: widget.dync,
                                            )))
                              };
                      },
                      child: !(Index <= prog.progress_get()[0])
                          ? Stack(
                              children: [
                                Container(
                                  margin: EdgeInsets.all(10),
                                  height:
                                      MediaQuery.of(context).size.height / 5,
                                  decoration: BoxDecoration(
                                      color: widget.dync.primaryContainer,
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(20))),
                                  child: Center(
                                    child: Text(
                                      _vocabularyLabel(Vocabulary[Index]),
                                      style: TextStyle(
                                          color: widget.dync.onPrimaryContainer,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                Opacity(
                                  opacity: 0.5,
                                  child: Container(
                                    margin: EdgeInsets.all(10),
                                    height:
                                        MediaQuery.of(context).size.height / 5,
                                    decoration: BoxDecoration(
                                        color: widget.dync.onPrimary,
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(20))),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 50),
                                      child: Align(
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.lock,
                                            size: 25,
                                            color: widget.dync.primaryContainer,
                                          )),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Container(
                              margin: EdgeInsets.all(10),
                              height: MediaQuery.of(context).size.height / 5,
                              decoration: BoxDecoration(
                                  color: widget.dync.primaryContainer,
                                  border: Border.all(
                                      color: widget.dync.outline
                                          .withValues(alpha: 0.25),
                                      width: 1),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(20))),
                              child: Center(
                                child: Text(
                                  _vocabularyLabel(Vocabulary[Index]),
                                  style: TextStyle(
                                      color: widget.dync.onPrimaryContainer,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                    );
                  }),
            )
          ],
        ));
  }
}

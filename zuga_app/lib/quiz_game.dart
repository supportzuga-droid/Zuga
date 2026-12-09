import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class QuizGamePage extends StatefulWidget {
  const QuizGamePage({super.key});

  @override
  State<QuizGamePage> createState() => _QuizGamePageState();
}

class _QuizGamePageState extends State<QuizGamePage> {
  final Random _random = Random();

  static const int totalTimeSeconds = 10;
  static const int questionsPerRound = 10;

  // Яг 10 ангилал x 10 асуулт = 100 асуулт
  // Зөв хариултын индекс (0=A, 1=B, 2=C, 3=D) 100 асуултад яг 25, 25, 25, 25 байхаар тэнцүүлэгдсэн
  final List<_QuizQuestion> _allQuestions = const [
    // ==================== 1. МАТЕМАТИК (10) ====================
    _QuizQuestion(
      category: 'Математик',
      question: '15 + 27 хэд вэ?',
      options: ['40', '42', '44', '38'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Математик',
      question: '12 × 8-ийн утга хэд вэ?',
      options: ['86', '92', '96', '104'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Математик',
      question: '144-ийн квадрат язгуур хэд вэ?',
      options: ['11', '13', '14', '12'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Математик',
      question: 'Гурвалжны дотоод өнцгүүдийн нийлбэр хэдэн градус байдаг вэ?',
      options: ['180°', '90°', '270°', '360°'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Математик',
      question: '100-ын 25 хувь хэд вэ?',
      options: ['15', '25', '20', '50'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Математик',
      question: '2-ын 5 зэрэг (2^5) хэд вэ?',
      options: ['16', '25', '32', '64'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Математик',
      question: 'Тэгш өнцөгтийн урт 10 см, өргөн 4 см бол талбай нь хэд вэ?',
      options: ['14 см²', '28 см²', '80 см²', '40 см²'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Математик',
      question: '81-ийг 9-д хуваахад хэд гарах вэ?',
      options: ['9', '7', '8', '11'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Математик',
      question: 'Пи (π) тооны ойролцоо утга аль нь вэ?',
      options: ['2.71', '3.14', '1.62', '4.13'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Математик',
      question: '0-ээс 10 хүртэлх бүх бүхэл тооны нийлбэр хэд вэ?',
      options: ['45', '50', '55', '60'],
      correctIndex: 2, // C
    ),

    // ==================== 2. ХИМИ (10) ====================
    _QuizQuestion(
      category: 'Хими',
      question: 'Усны химийн томьёо аль нь вэ?',
      options: ['CO2', 'NaCl', 'CH4', 'H2O'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Натрийн хлорид (NaCl)-ийн ахуйн нэршил юу вэ?',
      options: ['Хоолны давс', 'Хүнсний сода', 'Шохойн чулуу', 'Гипс'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Алмаз болон бал чулуу аль нэг химийн элементээс тогтдог вэ?',
      options: ['Хүхэр', 'Нүүрстөрөгч', 'Төмөр', 'Цахиур'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Үелэх системийн "Au" тэмдэгтэй элемент аль вэ?',
      options: ['Мөнгө', 'Хөнгөнцагаан', 'Алт', 'Аргон'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Устөрөгчийн химийн тэмдэг аль нь вэ?',
      options: ['He', 'Hg', 'O', 'H'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Ургамлын фотосинтез явагдахад аль хийг шингээдэг вэ?',
      options: ['Нүүрсхүчлийн хий', 'Хүчилтөрөгч', 'Азот', 'Устөрөгч'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Хүчиллэг, суурилаг чанарыг хэмждэг шкалыг юу гэдэг вэ?',
      options: ['Кельвиний шкал', 'pH шкал', 'Рихтерийн шкал', 'Моосын шкал'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Агаарын найрлагад хамгийн их хувийг эзэлдэг хий аль вэ?',
      options: ['Хүчилтөрөгч', 'Нүүрсхүчлийн хий', 'Азот', 'Гели'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Төмрийн химийн тэмдэг аль нь вэ?',
      options: ['Ir', 'Ti', 'Zn', 'Fe'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Хими',
      question: 'Цэвэр ус хэвийн даралтад хэдэн хэмд хөлддөг вэ?',
      options: ['0°C', '-10°C', '4°C', '100°C'],
      correctIndex: 0, // A
    ),

    // ==================== 3. ТҮҮХ (10) ====================
    _QuizQuestion(
      category: 'Түүх',
      question: 'Их Монгол Улс хэзээ байгуулагдсан бэ?',
      options: ['1189 он', '1206 он', '1227 он', '1260 он'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: 'Чингис хааны төрсөн нэр хэн байсан бэ?',
      options: ['Жамуха', 'Хасар', 'Тэмүжин', 'Өгэдэй'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: 'Монгол Улсын Үндэсний эрх чөлөө, тусгаар тогтнолоо сэргээсэн он аль нь вэ?',
      options: ['1921 он', '1924 он', '1990 он', '1911 он'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: 'Хүннү гүрний алдартай шаньюй хэн бэ?',
      options: ['Модун', 'Атилла', 'Занданбазар', 'Галдан'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: 'Анхдугаар Богд Жибзундамба хутагт хэн байсан бэ?',
      options: ['Тойн лам', 'Өндөр гэгээн Занабазар', 'Чингүнжав', 'Амарсанаа'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: '"Монголын нууц товчоо" ямар зохиол вэ?',
      options: ['Шинжлэх ухааны толь', 'Одон орны судар', 'Түүхэн сурвалж зохиол', 'Хуулийн эмхэтгэл'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: 'Хубилай хаан Юань гүрнийг аль онд тунхагласан бэ?',
      options: ['1251 он', '1294 он', '1368 он', '1271 он'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: 'Дэлхийн II дайн хэдэн онд дууссан бэ?',
      options: ['1945 он', '1939 он', '1941 он', '1950 он'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: '1755-1758 оны Чин улсын эсрэг тусгаар тогтнолын тэмцлийн удирдагч хэн бэ?',
      options: ['Сүхбаатар', 'Амарсанаа', 'Манлайбаатар Дамдинсүрэн', 'Цогт тайж'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Түүх',
      question: 'Монгол Улс хэзээ НҮБ-д элссэн бэ?',
      options: ['1946 он', '1972 он', '1961 он', '1991 он'],
      correctIndex: 2, // C
    ),

    // ==================== 4. ГАЗАР ЗҮЙ (10) ====================
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Дэлхийн хамгийн том далай аль вэ?',
      options: ['Энэтхэгийн далай', 'Атлантын далай', 'Хойд мөсөн далай', 'Номхон далай'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Дэлхийн хамгийн өндөр уул аль вэ?',
      options: ['Эверест', 'К2', 'Килиманжаро', 'Монблан'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Экваторын шугам дэлхийг хэдэн хагас бөмбөрцөгт хуваадаг вэ?',
      options: ['3', '2', '4', '6'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Дэлхийн хамгийн том тив аль вэ?',
      options: ['Африк', 'Хойд Америк', 'Ази', 'Европ'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Газрын зургийн масштабыг юунд ашигладаг вэ?',
      options: ['Агаарын температур хэмжих', 'Далайн гүн хэмжих', 'Цагийн бүс тогтоох', 'Бодит зайг тооцоолох'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Амазонка мөрөн аль тивд оршдог вэ?',
      options: ['Өмнөд Америк', 'Африк', 'Австрали', 'Ази'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Сахарын цөл аль тивд байдаг вэ?',
      options: ['Ази', 'Африк', 'Австрали', 'Өмнөд Америк'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Япон улс ямар хэлбэрийн газар нутагтай вэ?',
      options: ['Далайд гарцгүй улс', 'Цөлийн улс', 'Арлын улс', 'Тэгш талын улс'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Дэлхийн хамгийн гүн нуур аль вэ?',
      options: ['Виктория', 'Титикака', 'Каспийн тэнгис', 'Байгал'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Газар зүй',
      question: 'Луужингийн соронзон зүү үндсэндээ аль зүгийг заадаг вэ?',
      options: ['Умард', 'Өмнөд', 'Дорнод', 'Өрнөд'],
      correctIndex: 0, // A
    ),

    // ==================== 5. ГЭР БҮЛ (10) ====================
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Гэр бүлийн үндсэн гишүүдэд аль нь багтдаг вэ?',
      options: ['Зөвхөн хөршүүд', 'Эцэг, эх, хүүхэд', 'Сургуулийн ангийнхан', 'Ажлын хамтрагчид'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Аав, ээжийн аавыг юу гэж дууддаг вэ?',
      options: ['Авга ах', 'Нагац ах', 'Өвөө', 'Хүргэн ах'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Аав, ээжийн ээжийг юу гэж дууддаг вэ?',
      options: ['Эгч', 'Бэр', 'Авга эгч', 'Эмээ'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Эрэгтэй дүүг юу гэж нэрлэдэг вэ?',
      options: ['Дүү', 'Ах', 'Ач', 'Зээ'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Гэр бүлийн эв нэгдэл, харилцааны хамгийн чухал суурь юу вэ?',
      options: ['Зөвхөн эд хөрөнгө', 'Хүндлэл ба ойлголцол', 'Уулзахгүй байх', 'Маргалдах'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Монгол уламжлалд айл гэрийн голомтыг юугаар бэлгэддэг вэ?',
      options: ['Цонх', 'Хаалга', 'Тулга ба гал', 'Шат'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Хүүхдийн хүмүүжилд үлгэр дуурайлал үзүүлдэг хамгийн эхний орчин аль вэ?',
      options: ['Телевиз', 'Гудамж', 'Дэлгүүр', 'Гэр бүл'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Ах, эгч, дүү нарын хоорондын холбоог юу гэдэг вэ?',
      options: ['Төрсөн ах дүүгийн холбоо', 'Хөршийн холбоо', 'Албан холбоо', 'Түншлэлийн холбоо'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Гэр бүлийн баярт мөчүүдэд хамтдаа цаг өнгөрөөхийн ач холбогдол юу вэ?',
      options: ['Ямар ч нөлөөгүй', 'Дурсамж ба дотнослыг бэхжүүлнэ', 'Зөвхөн зардал нэмнэ', 'Холбоог сулруулна'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Гэр бүл',
      question: 'Ээжийн охин нь таны хэн болох вэ?',
      options: ['Эмээ', 'Авга эгч', 'Эгч эсвэл дүү', 'Нагац эгч'],
      correctIndex: 2, // C
    ),

    // ==================== 6. ХАМААТАН (10) ====================
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Ээжийн талын ах, дүү нарыг монгол уламжлалд хэн гэдэг вэ?',
      options: ['Авга', 'Бэр', 'Хүргэн', 'Нагац'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Аавын талын ах, дүү нарыг монгол уламжлалд хэн гэдэг вэ?',
      options: ['Авга', 'Нагац', 'Зээ', 'Худаа'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Эрэгтэй хүний хүүхдийг өвөө, эмээгийн хувьд хэн гэдэг вэ?',
      options: ['Зээ', 'Ач', 'Нагац', 'Худаа'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Эмэгтэй хүний (охины) хүүхдийг өвөө, эмээгийн хувьд хэн гэдэг вэ?',
      options: ['Ач', 'Авга', 'Зээ', 'Бэр'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Хүүгийн эхнэрийг эцэг, эхийн хувьд хэн гэдэг вэ?',
      options: ['Хүргэн', 'Авга', 'Нагац', 'Бэр'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Охины нөхрийг эцэг, эхийн хувьд хэн гэдэг вэ?',
      options: ['Хүргэн', 'Бэр', 'Ач', 'Зээ'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Хоёр гэр бүлийн эцэг, эхчүүд бие биедээ хэн болох вэ?',
      options: ['Авга, нагац', 'Худаа, худгуй', 'Ач, зээ', 'Бэр, хүргэн'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Авга ахын хүүхэд таны хэн болох вэ?',
      options: ['Эмээ', 'Худаа', 'Үеэл', 'Нагац өвөө'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Нагац ахын хүүхэд таны хэн болох вэ?',
      options: ['Ач', 'Бэр', 'Хүргэн', 'Үеэл'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Хамаатан',
      question: 'Хамаатан садныхаа ургийг мэдэхийн чухал учир юу вэ?',
      options: ['Угийн бичиг ба ураг төрлийн ёсыг хадгалах', 'Зөвхөн баяр ёслолд урих', 'Онцгой шаардлагагүй', 'Тэмдэглэл хөтлөхгүй байх'],
      correctIndex: 0, // A
    ),

    // ==================== 7. ӨВӨГ ДЭЭДЭС (10) ====================
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Удмын хэлхээг үе үеэр нь тэмдэглэж хөтөлдөг бичгийг юу гэдэг вэ?',
      options: ['Судар ном', 'Угийн бичиг', 'Цаг тооны бичиг', 'Газрын зураг'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Монголчууд өвөг дээдсээ хүндэтгэн дурсахдаа ямар зарчмыг эрхэмлэдэг вэ?',
      options: ['Түүхээ мартах', 'Нэрээ нуух', 'Угийн хэлхээгээ цэвэр ариун байлгах', 'Ёс заншлаа гээх'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Өвөг дээдсийн сургаал, ухааны үгс ихэвчлэн ямар хэлбэрээр уламжлагдсан байдаг вэ?',
      options: ['Зөвхөн математик томьёо', 'Компьютерын код', 'Гадаад хэлний толь', 'Сургаал үгс ба зүйр цэцэн үг'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Нүүдэлчин өвөг дээдсийн байгальтай харьцах гол хандлага юу байсан бэ?',
      options: ['Байгалиа хайрлан хамгаалж зохицон амьдрах', 'Байгалийг дураараа сүйтгэх', 'Усны эхийг бохирдуулах', 'Модыг хайр найргүй огтлох'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Монголчуудын уламжлалт мэндчилгээнд ахмад настныг хүндэтгэх ёс ямар ач холбогдолтой вэ?',
      options: ['Зөвхөн албан ёсны байдал', 'Туршлага, сургаалыг нь хүндэтгэх', 'Нас ялгаварлах', 'Заавал бэлэг өгөх'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Удам судрын долоон үеийг мэдэх уламжлал юуг харуулдаг вэ?',
      options: ['Зөвхөн хүн амын тооллого', 'Цаг агаарын мэдээ', 'Түүхэн уламжлал ба төрөл садангийн хэлхээ', 'Худалдааны гэрээ'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Өвөг дээдсийн өв соёлыг хойч үедээ дамжуулах гол арга юу вэ?',
      options: ['Мартах', 'Хааж нуух', 'Хэрэглэхгүй байх', 'Яриа, сургаал, баримт ба уламжлалт заншил'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Монгол гэрийн хана, тооно, багана нь ямар бэлгэдэлтэй вэ?',
      options: ['Орчлон ертөнц ба эв нэгдлийн бэлгэдэл', 'Зөвхөн тээврийн хэрэгсэл', 'Агуулахын байгууламж', 'Сургуулийн танхим'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Ахмад өвөг дээдэстээ "Амар байна уу?" хэмээн мэндчилэх нь ямар утгатай вэ?',
      options: ['Цаг асуух', 'Амар амгалан, эрүүл энхийг нь эрэх', 'Зам асуух', 'Мөнгө зээлэх'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Өвөг дээдэс',
      question: 'Өвөг дээдсийн түүхэн дурсгалт газруудыг хамгаалах нь хэний үүрэг вэ?',
      options: ['Зөвхөн гадаадын жуулчдын', 'Хэний ч биш', 'Нийт иргэн, хойч үеийн хамтын үүрэг', 'Зөвхөн нэг айлын'],
      correctIndex: 2, // C
    ),

    // ==================== 8. МОНГОЛ ОРОН (10) ====================
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монгол Улсын нийслэл хот аль вэ?',
      options: ['Дархан', 'Эрдэнэт', 'Хөвсгөл', 'Улаанбаатар'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монгол Улсын хамгийн том нуур аль вэ?',
      options: ['Увс нуур', 'Хөвсгөл нуур', 'Хар ус нуур', 'Тэрхийн цагаан нуур'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монгол Улсын хамгийн гүн цэнгэг уст нуур аль вэ?',
      options: ['Увс нуур', 'Хөвсгөл нуур', 'Буйр нуур', 'Бөөн цагаан нуур'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монгол Улсын хамгийн урт гол аль вэ?',
      options: ['Туул гол', 'Хэрлэн гол', 'Орхон гол', 'Сэлэнгэ мөрөн'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монгол Улс хэдэн аймагтай вэ?',
      options: ['18', '22', '24', '21'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монгол Улсын үндэсний мөнгөн тэмдэгт юу вэ?',
      options: ['Төгрөг', 'Юань', 'Рубль', 'Доллар'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монгол Улсын нутаг дэвсгэрт орших говь аль нь вэ?',
      options: ['Сахарын говь', 'Говийн бүс (Өмнөговь, Дорноговь)', 'Атакамын говь', 'Калахарийн говь'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монгол Улсын хил залгаа хоёр хөрш улс аль вэ?',
      options: ['Япон ба Солонгос', 'Казахстан ба Энэтхэг', 'ОХУ ба БНХАУ', 'ОХУ ба Япон'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Монголын уламжлалт "Эрийн гурван наадам"-д аль нь ордог вэ?',
      options: ['Сагс, хөлбөмбөг, теннис', 'Шатар, даам, боулинг', 'Усанд сэлэлт, гүйлт, дугуй', 'Бөх, морь, сур'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Монгол орон',
      question: 'Улаанбаатар хот ямар голын хөвөөнд оршдог вэ?',
      options: ['Туул гол', 'Завхан гол', 'Онон гол', 'Ховд гол'],
      correctIndex: 0, // A
    ),

    // ==================== 9. САНСАР (10) ====================
    _QuizQuestion(
      category: 'Сансар',
      question: 'Нарны аймгийн Наранд хамгийн ойр гараг аль вэ?',
      options: ['Сугар', 'Буд', 'Ангараг', 'Дэлхий'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: '"Улаан гараг" хэмээн нэрлэгддэг гараг аль вэ?',
      options: ['Сугар', 'Бархасбадь', 'Ангараг', 'Санчир'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: 'Нарны аймгийн хамгийн том гараг аль вэ?',
      options: ['Санчир', 'Тэнгэрийн ван', 'Далайн ван', 'Бархасбадь'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: 'Тод цагирагаараа алдартай гараг аль вэ?',
      options: ['Санчир', 'Буд', 'Сугар', 'Ангараг'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: 'Дэлхийн цорын ганц байгалийн дагуул юу вэ?',
      options: ['Фобос', 'Сар', 'Титан', 'Европа'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: 'Манай галактикийн нэр юу вэ?',
      options: ['Андромеда', 'Сомбреро', 'Сүүн зам', 'Гурвалжин'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: 'Сансарт ниссэн анхны хүн хэн бэ?',
      options: ['Нил Армстронг', 'Валентина Терешкова', 'Жүрэгдэмдийн Гүррагчаа', 'Юрий Гагарин'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: 'Монгол хүн сансарт ниссэн түүхэн үйл явдал хэдэн онд болсон бэ?',
      options: ['1981 он', '1971 он', '1991 он', '2001 он'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: 'Дэлхий Нарыг бүтэн тойроход ойролцоогоор хэр хугацаа зарцуулдаг вэ?',
      options: ['24 цаг', '365.25 хоног', '29.5 хоног', '10 жил'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Сансар',
      question: 'Нар нь ямар төрлийн сансрын биет вэ?',
      options: ['Гараг', 'Сүүлт од', 'Од', 'Солир'],
      correctIndex: 2, // C
    ),

    // ==================== 10. БАЙГАЛЬ, ЦАГ УУР (10) ====================
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Жилийн дөрвөн улирлын дарааллыг зөв нэрлэсэн хэсэг аль вэ?',
      options: [
        'Зун, Хавар, Өвөл, Намар',
        'Намар, Өвөл, Зун, Хавар',
        'Өвөл, Хавар, Намар, Зун',
        'Хавар, Зун, Намар, Өвөл'
      ],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Агаарын температурыг хэмждэг багажийг юу гэдэг вэ?',
      options: ['Термометр', 'Барометр', 'Гигрометр', 'Анемометр'],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Салхины хурдыг хэмждэг багажийг юу гэдэг вэ?',
      options: ['Термометр', 'Анемометр', 'Компас', 'Сейсмограф'],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Агаарын даралтыг хэмждэг багаж аль нь вэ?',
      options: ['Люксметр', 'Одометр', 'Барометр', 'Калориметр'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Усны байгаль дахь эргэлтийн үе шатад аль нь ордог вэ?',
      options: ['Цахилгаан гагнуур', 'Төмөр хайлуулалт', 'Радио долгион', 'Ууршилт ба хур тунадас'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Солонго ихэвчлэн ямар нөхцөлд үүсдэг вэ?',
      options: [
        'Борооны дараа нарны гэрэл чийгтэй агаарт хугарахад',
        'Шөнө дунд харанхуйд',
        'Өвлийн хүйтэн жаварт',
        'Газар хөдлөлтийн үед'
      ],
      correctIndex: 0, // A
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Аянга цахилгааны үед дуу нь гэрлээс яагаад хожим сонсогддог вэ?',
      options: [
        'Дуу агаарт уусдаг',
        'Гэрлийн хурд дууны хурдаас хамаагүй хурдан',
        'Гэрэл удаан тархдаг',
        'Дуу зөвхөн усаар явдаг'
      ],
      correctIndex: 1, // B
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Ойн түймэр, ган, зуд зэрэг нь ямар үзэгдэлд хамаарах вэ?',
      options: ['Сансрын хөлөг', 'Хотын тээвэр', 'Байгалийн аюулт үзэгдэл', 'Спортын тэмцээн'],
      correctIndex: 2, // C
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Ургамал, амьтдын амьдрах орчныг хамгаалахын гол зорилго юу вэ?',
      options: ['Усыг ширгээх', 'Хөрсийг эвдлэх', 'Агаарыг бохирдуулах', 'Биологийн олон янз байдлыг хадгалах'],
      correctIndex: 3, // D
    ),
    _QuizQuestion(
      category: 'Байгаль, цаг уур',
      question: 'Дэлхийн агаар мандлын озоны давхарга юунаас хамгаалдаг вэ?',
      options: [
        'Нарны хэт ягаан туяанаас',
        'Салхины шуурганаас',
        'Далайн давалгаанаас',
        'Цасан нурангиас'
      ],
      correctIndex: 0, // A
    ),
  ];

  List<_QuizQuestion> _roundQuestions = [];
  int _currentIndex = 0;
  int _score = 0;
  int _bestScore = 0;
  int _streak = 0;
  int _correctCount = 0;
  int _timeLeft = totalTimeSeconds;
  int? _selectedIndex;
  bool _isRoundOver = false;
  bool _isLocked = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _prepareRound(autoStartTimer: false);
  }

  void _prepareRound({bool autoStartTimer = true}) {
    _timer?.cancel();
    final shuffled = List<_QuizQuestion>.from(_allQuestions)..shuffle(_random);
    setState(() {
      _roundQuestions = shuffled.take(questionsPerRound).toList();
      _currentIndex = 0;
      _score = 0;
      _streak = 0;
      _correctCount = 0;
      _timeLeft = totalTimeSeconds;
      _selectedIndex = null;
      _isRoundOver = false;
      _isLocked = false;
    });
    if (autoStartTimer) {
      _startQuestionTimer();
    }
  }

  void _startQuestionTimer() {
    _timer?.cancel();
    setState(() {
      _timeLeft = totalTimeSeconds;
      _selectedIndex = null;
      _isLocked = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_timeLeft > 1) {
        setState(() => _timeLeft--);
      } else {
        timer.cancel();
        _handleAnswer(-1);
      }
    });
  }

  void _handleAnswer(int index) {
    if (_isLocked || _isRoundOver) return;
    _timer?.cancel();

    final question = _roundQuestions[_currentIndex];
    final bool isCorrect = index == question.correctIndex;

    setState(() {
      _isLocked = true;
      _selectedIndex = index;

      if (isCorrect) {
        _streak++;
        _correctCount++;
        final int multiplier = 1 + ((_streak - 1) ~/ 2);
        final int timeBonus = _timeLeft * 10;
        _score += (100 + timeBonus) * multiplier;
        if (_score > _bestScore) {
          _bestScore = _score;
        }
      } else {
        _streak = 0;
      }
    });

    Future.delayed(const Duration(milliseconds: 950), () {
      if (!mounted) return;
      if (_currentIndex + 1 < _roundQuestions.length) {
        setState(() => _currentIndex++);
        _startQuestionTimer();
      } else {
        setState(() => _isRoundOver = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color _optionColor(int index, _QuizQuestion q) {
    if (!_isLocked) {
      return const Color(0xFF1E293B);
    }
    if (index == q.correctIndex) {
      return const Color(0xFF15803D);
    }
    if (index == _selectedIndex && index != q.correctIndex) {
      return const Color(0xFFB91C1C);
    }
    return const Color(0xFF1E293B).withValues(alpha: 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final question = _roundQuestions[_currentIndex];
    final int multiplier = _streak == 0 ? 1 : 1 + ((_streak - 1) ~/ 2);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A0B2E),
        foregroundColor: Colors.white,
        title: const Text(
          'Асуулт Хариулт',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                'РЕКОРД: $_bestScore',
                style: const TextStyle(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isRoundOver
            ? _buildSummaryCard()
            : _buildQuestionView(question, multiplier),
      ),
    );
  }

  Widget _buildQuestionView(_QuizQuestion question, int multiplier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'АСУУЛТ ${_currentIndex + 1}/${_roundQuestions.length} • ${question.category}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            Row(
              children: [
                if (_streak > 1)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6D00),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'x$multiplier COMBO',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                Text(
                  'ОНОО: $_score',
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _timeLeft / totalTimeSeconds,
            minHeight: 8,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(
              _timeLeft <= 3 ? Colors.redAccent : Colors.cyanAccent,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Үлдсэн хугацаа: $_timeLeft сек',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: _timeLeft <= 3 ? Colors.redAccent : Colors.white60,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A0B2E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white12),
          ),
          child: Text(
            question.question,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              height: 1.35,
            ),
          ),
        ),
        const SizedBox(height: 20),
        ...List.generate(question.options.length, (index) {
          final label = String.fromCharCode(65 + index);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: _isLocked ? null : () => _handleAnswer(index),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                decoration: BoxDecoration(
                  color: _optionColor(index, question),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white12,
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        question.options[index],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        if (!_isLocked &&
            _currentIndex == 0 &&
            _score == 0 &&
            _timeLeft == totalTimeSeconds)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ElevatedButton(
              onPressed: _startQuestionTimer,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6D00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('ЦАГ ЭХЛҮҮЛЭХ'),
            ),
          ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1A0B2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.cyanAccent, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'ТОЙРОГ ДУУСЛАА!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Нийт оноо: $_score',
              style: const TextStyle(
                color: Colors.cyanAccent,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Зөв хариулсан: $_correctCount / ${_roundQuestions.length}\nДээд рекорд: $_bestScore',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: () => _prepareRound(autoStartTimer: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: const Color(0xFF0F172A),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text(
                'ДАХИН ТОГЛОХ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizQuestion {
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;

  const _QuizQuestion({
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

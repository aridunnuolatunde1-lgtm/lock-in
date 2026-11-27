import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ---------------------------------------------------------------------------
// HELPERS
// ---------------------------------------------------------------------------
Color solid(int v) => Color(0xFF000000 | v);
Color tint(int v, int a) => Color((a << 24) | v);
const Color kCard = Color(0x14FFFFFF);
const Color kBg = Color(0xFF0B0B14);
final messengerKey = GlobalKey<ScaffoldMessengerState>();

BoxDecoration glass({int? c, double r = 18, bool on = false}) => BoxDecoration(
      color: on && c != null ? tint(c, 0x44) : kCard,
      borderRadius: BorderRadius.circular(r),
      border: Border.all(
        color: c == null ? const Color(0x22FFFFFF) : tint(c, on ? 0xFF : 0x55),
        width: on ? 2 : 1,
      ),
    );

String greeting() {
  final h = DateTime.now().hour;
  if (h < 5) return 'Late night';
  if (h < 12) return 'Good morning';
  if (h < 18) return 'Good afternoon';
  return 'Good evening';
}

String fmt(int s) =>
    '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

String ago(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes}m ago';
  if (d.inHours < 24) return '${d.inHours}h ago';
  return '${d.inDays}d ago';
}

void toast(String msg) => messengerKey.currentState
  ?..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));

Future<String?> askText(BuildContext c, String title, String hint) {
  final ctl = TextEditingController();
  return showDialog<String>(
    context: c,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(controller: ctl, autofocus: true, decoration: InputDecoration(hintText: hint)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text.trim()), child: const Text('Add')),
      ],
    ),
  );
}

Future<(String, String)?> askCard(BuildContext c) {
  final f = TextEditingController(), b = TextEditingController();
  return showDialog<(String, String)>(
    context: c,
    builder: (ctx) => AlertDialog(
      title: const Text('New flashcard'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: f, autofocus: true, decoration: const InputDecoration(hintText: 'Front (question)')),
          TextField(controller: b, decoration: const InputDecoration(hintText: 'Back (answer)')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, (f.text.trim(), b.text.trim())), child: const Text('Add')),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// DATA
// ---------------------------------------------------------------------------
class Subject {
  final String name, emoji;
  final int color;
  const Subject(this.name, this.emoji, this.color);
}

const subjects = [
  Subject('Maths', '🧮', 0x4F8CFF),
  Subject('English', '📚', 0xFF7A59),
  Subject('Biology', '🧬', 0x2ECC71),
  Subject('Chemistry', '⚗️', 0xB26BFF),
  Subject('Physics', '⚛️', 0x22D3EE),
  Subject('History', '🏛️', 0xD9A441),
  Subject('Geography', '🌍', 0x3DD6A0),
  Subject('Computer Sci', '💻', 0x7C5CFF),
  Subject('Spanish', '💃', 0xFF4D6D),
  Subject('French', '🥐', 0x5B8DEF),
  Subject('Art', '🎨', 0xFF4DA6),
  Subject('Music', '🎵', 0xFFC83D),
  Subject('Business', '💼', 0x8D99AE),
  Subject('Psychology', '🧠', 0xF472B6),
  Subject('Economics', '📈', 0x34D399),
  Subject('Law', '⚖️', 0xA78BFA),
  Subject('Medicine', '🩺', 0xFB7185),
  Subject('Other', '✏️', 0xA3A3FF),
];

class ShopItem {
  final String name;
  final int cost, color;
  const ShopItem(this.name, this.cost, this.color);
}

const shop = [
  ShopItem('Violet', 0, 0x7C5CFF),
  ShopItem('Neon Green', 60, 0x39FF88),
  ShopItem('Hot Pink', 100, 0xFF4DA6),
  ShopItem('Mint', 120, 0x2DD4BF),
  ShopItem('Ocean Cyan', 150, 0x22D3EE),
  ShopItem('Ice', 200, 0x7DD3FC),
  ShopItem('Gold', 250, 0xFFC83D),
  ShopItem('Crimson', 300, 0xE11D48),
  ShopItem('Sunset', 350, 0xFF8A3D),
  ShopItem('Fire', 400, 0xFF5A36),
];

class Achievement {
  final String emoji, name, desc;
  final bool Function() ok;
  Achievement(this.emoji, this.name, this.desc, this.ok);
}

class SessionLog {
  final Subject subject;
  final String task;
  final int mins, distractions, coins;
  final DateTime at;
  int rating = 0;
  SessionLog(this.subject, this.task, this.mins, this.distractions, this.coins, this.at);
}

class Todo {
  String text;
  bool done = false, paid = false;
  Todo(this.text);
}

class Exam {
  final String name;
  final DateTime date;
  Exam(this.name, this.date);

  int get daysLeft {
    final n = DateTime.now();
    return DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
  }
}

const titles = <String, int>{
  'Newcomer': 0,
  'Focus Fanatic': 150,
  'Night Owl': 200,
  'Quiz Master': 300,
  'Grandmaster': 600,
};

const premiumAvatars = ['🐉', '🦄', '🤖', '👾', '🧙', '🥷', '🦅', '💎'];

String tierOf(int m) => m < 30
    ? 'Novice'
    : m < 120
        ? 'Apprentice'
        : m < 300
            ? 'Skilled'
            : m < 600
                ? 'Expert'
                : 'Master';

class Deck {
  final String name;
  final List<(String, String)> cards;
  Deck(this.name, this.cards);
}

// ---------------------------------------------------------------------------
// STUDY GUIDES + TOPIC QUESTIONS
// Question = (question, correct answer, [3 wrong answers])
// ---------------------------------------------------------------------------
typedef Q = (String, String, List<String>);

const studyTips = <(String, String)>[
  ('Active recall', 'Close the book and write down everything you remember, then check. Testing yourself beats rereading.'),
  ('Spaced repetition', 'Review new material after 1 day, 3 days, 1 week and 2 weeks. Short, spread-out sessions beat cramming.'),
  ('The Feynman technique', 'Explain the topic out loud in simple words as if teaching a friend. Wherever you get stuck is what to revise.'),
  ('Breaks matter', 'Focus for 25-50 minutes, then rest for 5-10. Sleep, water and movement help your memory.'),
];

const guides = <String, List<(String, String)>>{
  'Maths': [
    ('Core formulas', 'Area of a circle = πr². Pythagoras: a² + b² = c². Quadratic formula: x = (−b ± √(b² − 4ac)) / 2a. Gradient = rise ÷ run.'),
    ('Order of operations', 'BIDMAS: Brackets, Indices, Division and Multiplication, Addition and Subtraction (working left to right).'),
    ('Study tip', 'Do problems instead of only reading solutions. Redo the ones you got wrong two days later.'),
  ],
  'English': [
    ('PEEL paragraphs', 'Point, Evidence, Explain, Link back to the question. Always say the effect on the reader.'),
    ('Techniques to spot', 'Metaphor, simile, alliteration, personification, irony, imagery. Name it, quote it, explain why the writer used it.'),
    ('Essay structure', 'Introduction answers the question, each paragraph makes one idea, conclusion gives a judgement rather than repeating yourself.'),
  ],
  'Biology': [
    ('Cell basics', 'Nucleus holds the DNA, mitochondria release energy, ribosomes make proteins, chloroplasts (plants) carry out photosynthesis.'),
    ('Key equations', 'Photosynthesis: carbon dioxide + water → glucose + oxygen (needs light). Respiration: glucose + oxygen → carbon dioxide + water + energy.'),
    ('DNA', 'DNA is a double helix. Bases pair A with T and C with G. Genes are sections of DNA that code for proteins.'),
  ],
  'Chemistry': [
    ('Atoms', 'Protons (+) and neutrons sit in the nucleus, electrons (−) in shells. Atomic number = number of protons.'),
    ('pH scale', 'Below 7 is acidic, 7 is neutral, above 7 is alkaline. Acid + base → salt + water.'),
    ('Bonding', 'Ionic: electrons are transferred (metal + non-metal). Covalent: electrons are shared (non-metals).'),
  ],
  'Physics': [
    ('Key equations', 'speed = distance ÷ time. F = m × a. V = I × R. density = mass ÷ volume.'),
    ('Energy', 'Energy is never created or destroyed, only transferred. Kinetic energy = ½mv². Gravitational potential energy = mgh.'),
    ('Waves', 'Wave speed = frequency × wavelength. Light travels at about 3 × 10⁸ m/s.'),
  ],
  'History': [
    ('Source analysis', 'Check origin, purpose, content and context. Who made it, why, and when?'),
    ('Cause and consequence', 'Split short-term from long-term causes, then rank which mattered most and explain why.'),
    ('Timelines', 'Learn about 10 key dates and link every event to a cause and a result.'),
  ],
  'Geography': [
    ('Physical vs human', 'Physical = natural features and processes (rivers, tectonics). Human = people, settlements and economies.'),
    ('Water cycle', 'Evaporation → condensation → precipitation → collection and run-off.'),
    ('Case studies', 'Learn one real example per topic, with a place name and a few facts and figures.'),
  ],
  'Computer Sci': [
    ('Core ideas', 'An algorithm is step-by-step instructions. Programs use sequence, selection (if) and iteration (loops).'),
    ('Binary', 'Computers use base 2. For example 1011 = 8 + 0 + 2 + 1 = 11.'),
    ('Debugging', 'Read the error, reproduce it, test small pieces and explain the code out loud.'),
  ],
  'Spanish': [
    ('Ser vs estar', 'Ser is for identity and lasting traits. Estar is for feelings, states and locations.'),
    ('Regular -ar verbs', 'hablar → hablo, hablas, habla, hablamos, habláis, hablan.'),
    ('Study tip', 'Practise a little every day, speak out loud and label objects around your home.'),
  ],
  'French': [
    ('Être and avoir', "être: je suis, tu es, il est, nous sommes, vous êtes, ils sont. avoir: j'ai, tu as, il a, nous avons, vous avez, ils ont."),
    ('Gender', 'Nouns are masculine (le/un) or feminine (la/une). Learn the article together with each noun.'),
    ('Study tip', 'Listen to French songs or podcasts and repeat phrases to train your pronunciation.'),
  ],
  'Art': [
    ('Elements of art', 'Line, shape, form, colour, tone, texture and space.'),
    ('Colour theory', 'Primary paint colours are red, yellow and blue. Complementary colours sit opposite each other on the colour wheel.'),
    ('Analysing artwork', 'Describe what you see, analyse how it was made, interpret the meaning, then judge it.'),
  ],
  'Music': [
    ('Note values', 'Semibreve = 4 beats, minim = 2, crotchet = 1, quaver = ½.'),
    ('Major scale', 'Pattern: tone, tone, semitone, tone, tone, tone, semitone. C major has no sharps or flats.'),
    ('Dynamics', 'p = quiet, f = loud, crescendo = getting louder, diminuendo = getting quieter.'),
  ],
  'Business': [
    ('Key formulas', 'Profit = revenue − costs. Revenue = price × quantity sold.'),
    ('SWOT', 'Strengths and Weaknesses are internal. Opportunities and Threats are external.'),
    ('Marketing mix', 'The 4 Ps: product, price, place, promotion.'),
  ],
  'Psychology': [
    ('Memory', 'Multi-store model: sensory register → short-term memory → long-term memory.'),
    ('Research methods', 'Experiments test cause and effect. Correlations show a relationship, not causation.'),
    ('Ethics', 'Informed consent, right to withdraw, confidentiality, debriefing and protection from harm.'),
  ],
  'Economics': [
    ('Supply and demand', 'Higher price → lower quantity demanded. Higher price → higher quantity supplied. The market settles where they meet.'),
    ('Key terms', 'Opportunity cost = the next best alternative given up. Inflation = a general rise in prices.'),
    ('GDP', 'GDP is the total value of goods and services produced in an economy.'),
  ],
  'Law': [
    ('Sources of law', 'Statute law is made by parliament. Case law (common law) is made by judges.'),
    ('Criminal vs civil', 'Criminal: the state prosecutes, proof beyond reasonable doubt. Civil: one party sues another, balance of probabilities.'),
    ('Problem questions', 'Use IRAC: Issue, Rule, Application, Conclusion.'),
  ],
  'Medicine': [
    ('Body systems', 'Circulatory, respiratory, digestive, nervous, endocrine, immune and musculoskeletal.'),
    ('Typical adult vitals at rest', 'Heart rate about 60-100 bpm, breathing 12-20 per minute, temperature about 37°C.'),
    ('Study tip', 'Use mnemonics and draw diagrams from memory to test yourself.'),
  ],
  'Other': [
    ('Make your own guide', 'Write down the 5 key ideas of your topic, then turn each one into a question to test yourself.'),
    ('Break it down', 'Split a big topic into small chunks and master one chunk per session.'),
  ],
};

const qbank = <String, List<Q>>{
  'Maths': [
    ('What is 7 × 8?', '56', ['54', '48', '63']),
    ('Solve: 3x + 5 = 20. What is x?', '5', ['4', '6', '15']),
    ('Two angles of a triangle are 50° and 60°. What is the third?', '70°', ['60°', '80°', '110°']),
    ('What is 15% of 200?', '30', ['15', '20', '25']),
    ('Area of a circle with radius 3?', '9π', ['6π', '3π', '12π']),
  ],
  'English': [
    ('A comparison using "like" or "as" is a…', 'Simile', ['Metaphor', 'Irony', 'Oxymoron']),
    ('Which word is an adverb?', 'Quickly', ['Quick', 'Speed', 'Runner']),
    ('"The wind whispered" is an example of…', 'Personification', ['Simile', 'Alliteration', 'Hyperbole']),
    ('What does PEEL stand for?', 'Point, Evidence, Explain, Link', ['Plan, Edit, End, Learn', 'Point, Edit, Explain, List', 'Paragraph, Evidence, Example, Link']),
    ('Which is spelled correctly?', 'Necessary', ['Neccessary', 'Necesary', 'Neccesary']),
  ],
  'Biology': [
    ('Which organelle releases energy in respiration?', 'Mitochondria', ['Nucleus', 'Ribosome', 'Vacuole']),
    ('Plants take in which gas for photosynthesis?', 'Carbon dioxide', ['Oxygen', 'Nitrogen', 'Hydrogen']),
    ('Which DNA base pairs with adenine?', 'Thymine', ['Cytosine', 'Guanine', 'Uracil']),
    ('Which blood cells carry oxygen?', 'Red blood cells', ['White blood cells', 'Platelets', 'Plasma']),
    ('What is the basic unit of life?', 'The cell', ['The atom', 'The organ', 'The tissue']),
  ],
  'Chemistry': [
    ('Atomic number is the number of…', 'Protons', ['Neutrons', 'Shells', 'Molecules']),
    ('What is the pH of a neutral solution?', '7', ['0', '1', '14']),
    ('Chemical formula of table salt?', 'NaCl', ['KCl', 'NaOH', 'HCl']),
    ('Most abundant gas in the air?', 'Nitrogen', ['Oxygen', 'Carbon dioxide', 'Argon']),
    ('Bonding where electrons are shared is…', 'Covalent', ['Ionic', 'Metallic', 'Hydrogen']),
  ],
  'Physics': [
    ('What is the unit of force?', 'Newton', ['Joule', 'Watt', 'Pascal']),
    ('Speed = distance ÷ ?', 'Time', ['Mass', 'Force', 'Energy']),
    ('A car travels 100 m in 20 s. What is its speed?', '5 m/s', ['2 m/s', '20 m/s', '120 m/s']),
    ('Which law states F = ma?', "Newton's second law", ["Newton's first law", "Newton's third law", "Ohm's law"]),
    ('What is the unit of electrical resistance?', 'Ohm', ['Volt', 'Amp', 'Watt']),
  ],
  'History': [
    ('In which year did World War 1 begin?', '1914', ['1905', '1918', '1939']),
    ('Who was the first US President?', 'George Washington', ['Abraham Lincoln', 'Thomas Jefferson', 'John Adams']),
    ('The Berlin Wall fell in…', '1989', ['1961', '1975', '1991']),
    ('Ancient Egyptians built pyramids as…', 'Tombs for pharaohs', ['Markets', 'Fortresses', 'Observatories']),
    ('The Renaissance began in which country?', 'Italy', ['France', 'England', 'Spain']),
  ],
  'Geography': [
    ('Which is the longest river in Africa?', 'The Nile', ['The Congo', 'The Niger', 'The Zambezi']),
    ('Which is the largest ocean?', 'Pacific', ['Atlantic', 'Indian', 'Arctic']),
    ('Mountains often form at which type of plate boundary?', 'Convergent', ['Divergent', 'Conservative', 'Passive']),
    ('What is the capital of Canada?', 'Ottawa', ['Toronto', 'Vancouver', 'Montreal']),
    ('Water turning into vapour is called…', 'Evaporation', ['Condensation', 'Precipitation', 'Infiltration']),
  ],
  'Computer Sci': [
    ('Binary 1010 equals…', '10', ['8', '12', '5']),
    ('Which of these is a loop?', 'for', ['if', 'print', 'return']),
    ('What does CPU stand for?', 'Central Processing Unit', ['Central Program Utility', 'Computer Power Unit', 'Core Processing Utility']),
    ('Which data structure is first-in, first-out?', 'Queue', ['Stack', 'Tree', 'Array']),
    ('HTML is used to…', 'Structure web pages', ['Store databases', 'Compile programs', 'Encrypt data']),
  ],
  'Spanish': [
    ('"Gracias" means…', 'Thank you', ['Please', 'Goodbye', 'Sorry']),
    ('"Yo ___ estudiante" (I am a student)', 'soy', ['estoy', 'eres', 'es']),
    ('"Perro" means…', 'Dog', ['Cat', 'Bird', 'Horse']),
    ('How do you say "good morning"?', 'Buenos días', ['Buenas noches', 'Hasta luego', 'Por favor']),
    ('Tres + cuatro = ?', 'Siete', ['Seis', 'Ocho', 'Cinco']),
  ],
  'French': [
    ('"Merci" means…', 'Thank you', ['Please', 'Hello', 'Sorry']),
    ('"Je ___ français" (I am French)', 'suis', ['ai', 'es', 'est']),
    ('"Chat" means…', 'Cat', ['Dog', 'Hat', 'Bird']),
    ('"Bonjour" means…', 'Hello', ['Goodbye', 'Thanks', 'Night']),
    ('"Trois" is the number…', '3', ['2', '4', '13']),
  ],
  'Art': [
    ('Which are the primary paint colours?', 'Red, yellow, blue', ['Red, green, blue', 'Orange, green, purple', 'Black, white, grey']),
    ('Who painted "The Starry Night"?', 'Vincent van Gogh', ['Claude Monet', 'Pablo Picasso', 'Salvador Dalí']),
    ('Mixing a colour with white makes a…', 'Tint', ['Shade', 'Tone', 'Hue']),
    ('Blue and orange are…', 'Complementary', ['Analogous', 'Primary', 'Monochrome']),
    ('Cubism was pioneered by Picasso and…', 'Braque', ['Monet', 'Dalí', 'Warhol']),
  ],
  'Music': [
    ('How many beats is a crotchet?', '1', ['2', '4', '½']),
    ('Which dynamic marking is the loudest?', 'ff', ['p', 'mp', 'pp']),
    ('How many lines does a musical stave have?', '5', ['4', '6', '3']),
    ('A flute belongs to which instrument family?', 'Woodwind', ['Brass', 'Strings', 'Percussion']),
    ('How many sharps are in the C major scale?', 'None', ['One', 'Two', 'Three']),
  ],
  'Business': [
    ('Profit = revenue − ?', 'Costs', ['Price', 'Demand', 'Interest']),
    ('Which is one of the 4 Ps of marketing?', 'Price', ['Profit', 'People', 'Paper']),
    ('In SWOT, the "O" stands for…', 'Opportunities', ['Objectives', 'Operations', 'Outputs']),
    ('A business owned by shareholders is a…', 'Limited company', ['Sole trader', 'Partnership', 'Charity']),
    ('Revenue = price × ?', 'Quantity sold', ['Costs', 'Profit', 'Wages']),
  ],
  'Psychology': [
    ('Pavlov is famous for…', 'Classical conditioning', ['Operant conditioning', 'Social learning', 'Cognitive dissonance']),
    ('Which brain part is key for forming memories?', 'Hippocampus', ['Cerebellum', 'Medulla', 'Occipital lobe']),
    ('A correlation shows…', 'A relationship between variables', ['Proof of cause and effect', 'A random result', 'An ethical rule']),
    ('Who developed psychoanalysis?', 'Sigmund Freud', ['Carl Rogers', 'B.F. Skinner', 'Jean Piaget']),
    ('Informed consent means participants…', 'Know what they are agreeing to', ['Are paid', 'Are never told the aim', 'Cannot leave']),
  ],
  'Economics': [
    ('Opportunity cost is…', 'The next best alternative given up', ['The price paid', 'Total profit', 'Tax paid']),
    ('If demand rises and supply is fixed, price usually…', 'Rises', ['Falls', 'Stays zero', 'Is unaffected']),
    ('GDP measures…', 'Total output of an economy', ['Population', 'Inflation only', 'Unemployment']),
    ('Inflation is a general rise in…', 'Prices', ['Wages only', 'Taxes only', 'Employment']),
    ('A market with only one seller is a…', 'Monopoly', ['Oligopoly', 'Duopoly', 'Perfect competition']),
  ],
  'Law': [
    ('Laws made by parliament are called…', 'Statutes', ['Precedents', 'Customs', 'Treaties']),
    ('Criminal cases require proof…', 'Beyond reasonable doubt', ['On balance of probabilities', 'By majority vote', 'Without evidence']),
    ('What does IRAC stand for?', 'Issue, Rule, Application, Conclusion', ['Idea, Reason, Argument, Case', 'Issue, Reason, Answer, Case', 'Inquiry, Rule, Appeal, Court']),
    ('Civil law usually settles disputes between…', 'Individuals or organisations', ['The state and criminals', 'Only governments', 'Only police']),
    ("A judge's earlier decision that guides later cases is a…", 'Precedent', ['Statute', 'Verdict', 'Amendment']),
  ],
  'Medicine': [
    ('Normal adult resting heart rate?', '60-100 bpm', ['20-40 bpm', '120-160 bpm', '200+ bpm']),
    ('Which organ pumps blood around the body?', 'Heart', ['Liver', 'Kidney', 'Lung']),
    ('Sunlight helps skin make which vitamin?', 'Vitamin D', ['Vitamin C', 'Vitamin A', 'Vitamin K']),
    ('The smallest bones in the body are in the…', 'Ear', ['Hand', 'Foot', 'Spine']),
    ('Antibiotics treat…', 'Bacterial infections', ['Viral infections', 'Broken bones', 'Allergies']),
  ],
  'Other': [
    ('What is the capital of France?', 'Paris', ['Lyon', 'Marseille', 'Nice']),
    ('How many continents are there?', '7', ['5', '6', '8']),
    ('Which planet is known as the Red Planet?', 'Mars', ['Venus', 'Jupiter', 'Mercury']),
    ('What is 12 × 12?', '144', ['124', '122', '154']),
    ('Which study technique uses self-testing?', 'Active recall', ['Highlighting only', 'Rereading', 'Cramming']),
  ],
};

// Extra questions (merged with qbank, so every subject has 8 to pick from)
const qbankExtra = <String, List<Q>>{
  'Maths': [
    ('What is the square root of 81?', '9', ['8', '7', '11']),
    ('Simplify 3(x + 4).', '3x + 12', ['3x + 4', 'x + 12', '3x + 7']),
    ('What is the mean of 4, 6 and 8?', '6', ['5', '7', '18']),
  ],
  'English': [
    ('Which of these is a conjunction?', 'But', ['Under', 'Quietly', 'Tall']),
    ('A story told using "I" is in which person?', 'First person', ['Second person', 'Third person', 'Omniscient']),
    ('What is an antonym of "generous"?', 'Selfish', ['Kind', 'Giving', 'Noble']),
  ],
  'Biology': [
    ('Which part of a cell controls what enters and leaves?', 'Cell membrane', ['Cell wall', 'Nucleus', 'Cytoplasm']),
    ('Which system includes the brain and spinal cord?', 'Nervous system', ['Digestive system', 'Circulatory system', 'Endocrine system']),
    ('Enzymes are made of…', 'Protein', ['Fat', 'Starch', 'Minerals']),
  ],
  'Chemistry': [
    ('What is the symbol for sodium?', 'Na', ['So', 'S', 'Sn']),
    ('Elements in the same group have the same number of…', 'Outer electrons', ['Protons', 'Neutrons', 'Shells']),
    ('Which gas is made when a metal reacts with acid?', 'Hydrogen', ['Oxygen', 'Carbon dioxide', 'Nitrogen']),
  ],
  'Physics': [
    ('Which of these is a vector quantity?', 'Velocity', ['Speed', 'Mass', 'Time']),
    ('What is the unit of energy?', 'Joule', ['Newton', 'Watt', 'Hertz']),
    ('Sound cannot travel through a…', 'Vacuum', ['Solid', 'Liquid', 'Gas']),
  ],
  'History': [
    ('Which empire built the Colosseum?', 'Roman', ['Greek', 'Ottoman', 'Persian']),
    ('The Magna Carta was sealed in…', '1215', ['1066', '1415', '1666']),
    ('Who was the first person to walk on the Moon?', 'Neil Armstrong', ['Buzz Aldrin', 'Yuri Gagarin', 'John Glenn']),
  ],
  'Geography': [
    ('Which continent is the Sahara Desert in?', 'Africa', ['Asia', 'Australia', 'South America']),
    ('What is the line of 0° latitude called?', 'The Equator', ['Prime Meridian', 'Tropic of Cancer', 'Arctic Circle']),
    ('Which of these countries has the largest population?', 'India', ['USA', 'Brazil', 'Indonesia']),
  ],
  'Computer Sci': [
    ('Which is a high-level programming language?', 'Python', ['Binary', 'Machine code', 'Assembly']),
    ('What does RAM stand for?', 'Random Access Memory', ['Read Access Memory', 'Rapid Action Module', 'Run Allocated Memory']),
    ('How many bits are in a byte?', '8', ['4', '16', '2']),
  ],
  'Spanish': [
    ('"Casa" means…', 'House', ['Car', 'Cheese', 'Cat']),
    ('How do you say "I am hungry"?', 'Tengo hambre', ['Soy hambre', 'Estoy hambre', 'Hay hambre']),
    ('"Rojo" is the colour…', 'Red', ['Green', 'Yellow', 'Blue']),
  ],
  'French': [
    ('"Pomme" means…', 'Apple', ['Pear', 'Bread', 'Potato']),
    ('How do you say "good evening"?', 'Bonsoir', ['Bonjour', 'Bonne nuit', 'Salut']),
    ('"Rouge" is the colour…', 'Red', ['Green', 'Blue', 'Black']),
  ],
  'Art': [
    ('Which of these is a secondary colour?', 'Green', ['Red', 'Blue', 'Yellow']),
    ('Who painted the ceiling of the Sistine Chapel?', 'Michelangelo', ['Raphael', 'Leonardo da Vinci', 'Botticelli']),
    ('Perspective in drawing creates the illusion of…', 'Depth', ['Speed', 'Sound', 'Temperature']),
  ],
  'Music': [
    ('How many beats is a minim?', '2', ['1', '4', '3']),
    ('A group of four singers or players is a…', 'Quartet', ['Trio', 'Quintet', 'Duet']),
    ('Which clef is normally used for higher notes?', 'Treble clef', ['Bass clef', 'Alto clef', 'Tenor clef']),
  ],
  'Business': [
    ('A business owned and run by one person is a…', 'Sole trader', ['Partnership', 'Public limited company', 'Co-operative']),
    ('Break-even is where…', 'Revenue equals costs', ['Profit is highest', 'Costs are zero', 'Sales stop']),
    ('Which of these is a fixed cost?', 'Rent', ['Raw materials', 'Sales commission', 'Packaging']),
  ],
  'Psychology': [
    ('Which approach focuses on observable behaviour?', 'Behaviourism', ['Psychodynamic', 'Humanistic', 'Biological']),
    ('What is a hypothesis?', 'A testable prediction', ['A proven fact', 'A type of graph', 'An ethical rule']),
    ('Short-term memory lasts roughly…', 'Up to 30 seconds', ['Several hours', 'A lifetime', 'Several days']),
  ],
  'Economics': [
    ('If price rises, quantity demanded usually…', 'Falls', ['Rises', 'Doubles', 'Stays the same']),
    ('Which of these is a factor of production?', 'Labour', ['Profit', 'Tax', 'Inflation']),
    ('A recession is a period of…', 'Falling economic output', ['Rising prices', 'Higher exports', 'Lower taxes']),
  ],
  'Law': [
    ('The highest court in the UK is the…', 'Supreme Court', ['Crown Court', "Magistrates' Court", 'High Court']),
    ('The person who brings a civil case is the…', 'Claimant', ['Defendant', 'Witness', 'Prosecutor']),
    ('"Mens rea" means…', 'Guilty mind', ['Guilty act', 'Reasonable doubt', 'Legal duty']),
  ],
  'Medicine': [
    ('Which vessels carry blood away from the heart?', 'Arteries', ['Veins', 'Capillaries', 'Lymph vessels']),
    ('Which organ filters the blood to make urine?', 'Kidney', ['Liver', 'Spleen', 'Pancreas']),
    ('About how many bones does an adult have?', '206', ['106', '306', '412']),
  ],
  'Other': [
    ('What is the largest mammal?', 'Blue whale', ['Elephant', 'Giraffe', 'Hippo']),
    ('How many minutes are in a day?', '1,440', ['1,240', '2,400', '1,140']),
    ('Which technique spreads revision out over time?', 'Spaced repetition', ['Cramming', 'Highlighting', 'Rereading']),
  ],
};

// Extra study guide cards (merged with guides)
const guidesExtra = <String, List<(String, String)>>{
  'Maths': [('Fractions, decimals and percentages', 'Divide to turn a fraction into a decimal, multiply by 100 for a percentage. 1/4 = 0.25 = 25%.')],
  'English': [('Spelling, punctuation and grammar', 'Use apostrophes for possession or missing letters, commas to separate clauses, and check that subjects and verbs agree.')],
  'Biology': [('Enzymes', 'Enzymes are biological catalysts made of protein. They work best at an optimum temperature and pH and denature if it gets too hot.')],
  'Chemistry': [('Reactivity series', 'Potassium, sodium, lithium, calcium, magnesium, aluminium, (carbon), zinc, iron, copper. A more reactive metal displaces a less reactive one.')],
  'Physics': [('Electricity', 'Series circuits have one path and the same current everywhere. Parallel circuits have branches and the same voltage across each. Power = current × voltage.')],
  'History': [('Essay tip', 'Argue a clear line, back it up with specific evidence (names, dates, figures) and finish with a supported judgement.')],
  'Geography': [('Map skills', 'Use the scale to work out distance, give grid references with eastings before northings, and read contour lines for height and steepness.')],
  'Computer Sci': [('Searching and sorting', 'Bubble sort swaps neighbours. Binary search halves a sorted list every step, so it is much faster than linear search.')],
  'Spanish': [('Question words', '¿Qué? what, ¿Quién? who, ¿Dónde? where, ¿Cuándo? when, ¿Por qué? why, ¿Cómo? how.')],
  'French': [('Question words', 'Qui? who, Que? what, Où? where, Quand? when, Pourquoi? why, Comment? how.')],
  'Art': [('Sketchbook habits', 'Draw a little every day, annotate your ideas and try the same subject in different materials.')],
  'Music': [('Time signatures', '4/4 has four crotchet beats per bar, 3/4 has three (a waltz feel) and 6/8 has two groups of three quavers.')],
  'Business': [('Finance basics', 'Cash flow is money in and out. Gross profit = revenue − cost of sales. Net profit = gross profit − overheads.')],
  'Psychology': [('Key approaches', 'Behaviourist, cognitive, biological, psychodynamic and humanistic. Learn one strength and one weakness of each.')],
  'Economics': [('Economic systems', 'Market economies rely on price signals, planned economies on government decisions, and mixed economies combine both.')],
  'Law': [('Court system', 'Cases usually start in the Magistrates or Crown Court. Appeals go up to higher courts, whose decisions bind the courts below them.')],
  'Medicine': [('Infection control', 'Hand hygiene is the best way to stop infections spreading. Know the difference between bacteria, viruses and fungi.')],
  'Other': [('Plan your week', 'Split your time between subjects, do the hardest one first and schedule short reviews.')],
};

// NEW: bite-sized facts shown on the focus timer for the chosen subject
const subjectFacts = <String, List<(String, String)>>{
  'Maths': [
    ('Zero is even', 'Zero divides by 2 with no remainder, so it counts as an even number.'),
    ('Pi never ends', 'π has infinite, non-repeating decimals: 3.14159… and it appears in every circle.'),
    ('Prime time', '2 is the only even prime number. Every other even number has 2 as a factor.'),
  ],
  'English': [
    ('Shortest sentence', '"I am." is a complete sentence: a subject plus a verb is all you need.'),
    ('Oxymorons', 'Phrases like "deafening silence" put opposite ideas together for effect.'),
    ("Show, don't tell", 'Strong writers show feelings through actions and images instead of naming the emotion.'),
  ],
  'Biology': [
    ('DNA is long', 'The DNA in a single human cell would stretch about 2 metres if you unwound it.'),
    ('Your gut crew', 'Your body hosts trillions of bacteria, and many of them help you digest food.'),
    ('Busy heart', 'Your heart beats roughly 100,000 times every day without you thinking about it.'),
  ],
  'Chemistry': [
    ('Ice floats', 'Water expands when it freezes, which makes ice less dense than liquid water.'),
    ('Noble gases', 'Helium, neon and argon rarely react because their outer shells are full.'),
    ('Mostly empty', 'Atoms are mostly empty space: the nucleus is tiny compared with the electron cloud.'),
  ],
  'Physics': [
    ('Sunlight delay', 'Light takes about 8 minutes to travel from the Sun to the Earth.'),
    ('Falling together', 'With no air resistance, a feather and a hammer fall at exactly the same rate.'),
    ('Sound needs stuff', 'Sound is vibrations in matter, so it cannot travel through a vacuum.'),
  ],
  'History': [
    ("Cleopatra's timeline", 'Cleopatra lived closer in time to the Moon landing than to the building of the Great Pyramid.'),
    ('Printing press', "Gutenberg's press (around 1450) helped ideas spread across Europe far faster than before."),
    ('Primary sources', 'A primary source comes from the time you are studying, like a diary, letter or photograph.'),
  ],
  'Geography': [
    ('Watery planet', 'About 71% of the Earth is covered by water.'),
    ('Ring of Fire', 'Most earthquakes and volcanoes happen around the Pacific Ring of Fire.'),
    ('Mighty Amazon', 'The Amazon carries more water than any other river on Earth.'),
  ],
  'Computer Sci': [
    ('The first bug', 'In 1947 engineers found a real moth stuck in a computer, which popularised the word "bug".'),
    ('Binary everywhere', 'Photos, music and apps on your phone are all stored as 1s and 0s.'),
    ('Ada Lovelace', 'In the 1840s Ada Lovelace wrote what is often called the first computer program.'),
  ],
  'Spanish': [
    ('Upside-down marks', 'Spanish puts ¿ and ¡ at the start of questions and exclamations.'),
    ('Silent h', 'The letter h is silent in Spanish: "hola" sounds like "ola".'),
    ('Spoken widely', 'Nearly 500 million people speak Spanish as a first language, across 20+ countries.'),
  ],
  'French': [
    ('Silent endings', 'Many final consonants are silent in French: "petit" sounds like "puh-tee".'),
    ('English loves French', 'English borrowed words like restaurant, ballet and cuisine from French.'),
    ('Counting oddly', 'The French for 80 is quatre-vingts, literally "four twenties".'),
  ],
  'Art': [
    ('Smaller than you think', 'The Mona Lisa is only about 77 cm by 53 cm.'),
    ('Warm and cool', 'Warm colours (red, orange) feel close while cool colours (blue, green) seem to fall back.'),
    ('Rule of thirds', 'Putting key points on the lines of a 3×3 grid makes a picture feel balanced.'),
  ],
  'Music': [
    ('Seven letters', 'Western music names notes A to G, then the pattern repeats an octave higher.'),
    ('Tempo words', 'Allegro means fast and lively, adagio means slow and calm.'),
    ('Beethoven', 'Beethoven kept composing masterpieces after losing most of his hearing.'),
  ],
  'Business': [
    ('Revenue vs profit', 'A company can have huge revenue and still make a loss if its costs are higher.'),
    ('USP', 'A unique selling point is what makes a product different from its rivals.'),
    ('Supply chain', 'A supply chain is every step from raw materials to the customer.'),
  ],
  'Psychology': [
    ('Spacing effect', 'You remember more when you spread study over several days than when you cram.'),
    ('Bystander effect', 'People are less likely to help in an emergency when others are around.'),
    ('Sleep and memory', 'Sleep helps your brain move memories from short-term into long-term storage.'),
  ],
  'Economics': [
    ('Scarcity', 'Resources are limited but wants are unlimited, so choices have to be made.'),
    ('Inflation maths', 'At 2% inflation, something costing £100 today costs about £102 next year.'),
    ('Specialise', 'Countries gain by making what they produce at the lowest opportunity cost.'),
  ],
  'Law': [
    ('Burden of proof', 'In criminal cases the prosecution must prove guilt; the accused does not have to prove innocence.'),
    ('Magna Carta', 'Sealed in 1215, it helped establish that even the king was under the law.'),
    ('Precedent', 'Judges follow earlier decisions on similar facts, which keeps the law consistent.'),
  ],
  'Medicine': [
    ('Hand washing', 'Washing hands properly for 20 seconds prevents many infections.'),
    ('Biggest organ', 'The skin is the largest organ of the body.'),
    ('Pulse check', 'A resting adult heart beats about 60-100 times a minute.'),
  ],
  'Other': [
    ('Learn by teaching', 'Explaining a topic to someone else is one of the fastest ways to learn it.'),
    ('Sleep on it', 'A good night of sleep after studying boosts memory.'),
    ('Chunking', 'Grouping information into small chunks makes it much easier to remember.'),
  ],
};

// Picks a question not asked yet (resets once all have been used).
Q pickQ(String subject, Set<int> seen) {
  final list = <Q>[...(qbank[subject] ?? qbank['Other']!), ...(qbankExtra[subject] ?? const <Q>[])];
  if (seen.length >= list.length) seen.clear();
  final open = [for (int i = 0; i < list.length; i++) if (!seen.contains(i)) i];
  final i = open[Random().nextInt(open.length)];
  seen.add(i);
  return list[i];
}

List<Widget> guideCards(Subject s) {
  Widget card(String t, String b, int c) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: glass(c: c, r: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 4),
            Text(b, style: const TextStyle(color: Colors.white70, height: 1.35)),
          ],
        ),
      );
  return [
    for (final g in <(String, String)>[...?guides[s.name], ...?guidesExtra[s.name]]) card(g.$1, g.$2, s.color),
    const Padding(
      padding: EdgeInsets.only(top: 8, bottom: 8),
      child: Text('🧠 How to study well', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
    ),
    for (final g in studyTips) card(g.$1, g.$2, 0xA3A3FF),
  ];
}

class QuizDialog extends StatefulWidget {
  final Subject subject;
  final Q q;
  final bool reward;
  final String? note;
  const QuizDialog({super.key, required this.subject, required this.q, this.reward = true, this.note});

  @override
  State<QuizDialog> createState() => _QuizDialogState();
}

class _QuizDialogState extends State<QuizDialog> {
  late final List<String> _opts = [widget.q.$2, ...widget.q.$3]..shuffle();
  int _picked = -1;

  bool get _right => _picked != -1 && _opts[_picked] == widget.q.$2;

  @override
  Widget build(BuildContext context) {
    final s = widget.subject;
    return AlertDialog(
      title: Text('${s.emoji} ${s.name} question', style: const TextStyle(fontSize: 16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.q.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          for (int k = 0; k < _opts.length; k++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: SizedBox(
                width: double.infinity,
                height: 40,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _picked == -1
                        ? null
                        : (_opts[k] == widget.q.$2
                            ? Colors.green
                            : (k == _picked ? Colors.redAccent : const Color(0x33FFFFFF))),
                  ),
                  onPressed: () {
                    if (_picked != -1) return;
                    HapticFeedback.selectionClick();
                    setState(() => _picked = k);
                  },
                  child: Text(_opts[k], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          if (_picked != -1)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _right
                    ? (widget.reward ? '✅ Correct! +3 coins' : '✅ Correct!')
                    : '❌ The answer is: ${widget.q.$2}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          if (!widget.reward)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(widget.note ?? 'Practice mode · no coins',
                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, _picked == -1 ? null : _right),
          child: Text(_picked == -1 ? 'Skip' : 'Continue'),
        ),
      ],
    );
  }
}

class GuidesView extends StatefulWidget {
  const GuidesView({super.key});

  @override
  State<GuidesView> createState() => _GuidesViewState();
}

class _GuidesViewState extends State<GuidesView> {
  int _i = 0;
  final _seen = <String, Set<int>>{};

  @override
  Widget build(BuildContext context) {
    final s = subjects[_i];
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (int i = 0; i < subjects.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${subjects[i].emoji} ${subjects[i].name}'),
                    selected: _i == i,
                    onSelected: (_) => setState(() => _i = i),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => showDialog<bool>(
            context: context,
            builder: (_) => QuizDialog(
              subject: s,
              q: pickQ(s.name, _seen.putIfAbsent(s.name, () => <int>{})),
              reward: false,
            ),
          ),
          icon: const Icon(Icons.quiz),
          label: Text('Quiz me on ${s.name} (practice)'),
        ),
        const SizedBox(height: 14),
        ...guideCards(s),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// APP STATE (in memory, resets when the app closes)
// ---------------------------------------------------------------------------
class AppState extends ChangeNotifier {
  int coins = 0, xp = 0, sessions = 0, minutes = 0, games = 0, clean = 0;
  int combo = 0, bestCombo = 0, goalHits = 0, todosDone = 0, cardsReviewed = 0;
  int qAsked = 0, qRight = 0;
  int accent = 0x7C5CFF, dailyGoal = 60, boostEvery = 300;
  bool doubleNext = false, boostOn = true, quizOn = true;
  final Set<int> owned = {0x7C5CFF};
  final history = <SessionLog>[];
  final bySubject = <String, int>{};
  final todos = <Todo>[];
  final decks = <Deck>[
    Deck('Spanish basics', [('Hello', 'Hola'), ('Thank you', 'Gracias'), ('Water', 'Agua'), ('Friend', 'Amigo')]),
    Deck('Science basics', [
      ('Powerhouse of the cell', 'Mitochondria'),
      ('Unit of force', 'Newton'),
      ('Process plants use to make food', 'Photosynthesis'),
      ('Atomic number is the number of…', 'Protons'),
      ('Speed formula', 'distance ÷ time'),
    ]),
    Deck('Maths formulas', [
      ('Area of a circle', 'πr²'),
      ('Pythagoras', 'a² + b² = c²'),
      ('Gradient', 'rise ÷ run'),
      ('Area of a triangle', '½ × base × height'),
    ]),
  ];

  // ---- account ----
  String? email, name;
  bool guest = false;
  String avatar = '🧑‍🎓';
  bool comboShield = false;

  void setProfile(String n, String a) {
    name = n;
    avatar = a;
    notifyListeners();
    toast('Profile updated ✨');
  }

  // ---- streaks + weekly stats (worked out from session history) ----
  Set<DateTime> get _studyDays => {
        for (final h in history) DateTime.utc(h.at.year, h.at.month, h.at.day),
      };

  int get streak {
    final days = _studyDays;
    final n = DateTime.now();
    var d = DateTime.utc(n.year, n.month, n.day);
    if (!days.contains(d)) d = d.subtract(const Duration(days: 1)); // today not studied yet
    int c = 0;
    while (days.contains(d)) {
      c++;
      d = d.subtract(const Duration(days: 1));
    }
    return c;
  }

  int get bestStreak {
    final days = _studyDays.toList()..sort();
    int best = 0, run = 0;
    DateTime? prev;
    for (final d in days) {
      run = (prev != null && d.difference(prev).inDays == 1) ? run + 1 : 1;
      best = max(best, run);
      prev = d;
    }
    return best;
  }

  /// Minutes studied on each of the last 7 days (oldest first, today last).
  List<int> get weeklyMinutes {
    final n = DateTime.now();
    return [
      for (int i = 6; i >= 0; i--)
        history
            .where((h) {
              final d = DateTime(n.year, n.month, n.day - i);
              return h.at.year == d.year && h.at.month == d.month && h.at.day == d.day;
            })
            .fold(0, (s, h) => s + h.mins),
    ];
  }

  void breakCombo() {
    if (comboShield) {
      comboShield = false;
      toast('🛡️ Combo shield saved your combo!');
    } else {
      combo = 0;
    }
    notifyListeners();
  }

  String buyShield() {
    if (comboShield) return 'Shield is already active';
    if (coins < 60) return 'Need ${60 - coins} more coins';
    coins -= 60;
    comboShield = true;
    notifyListeners();
    return '🛡️ Shield ready: protects your combo once';
  }

  bool get signedIn => email != null || guest;
  String get displayName =>
      (name?.isNotEmpty ?? false) ? name! : (email?.split('@').first ?? 'Guest');
  String get initial => displayName.isEmpty ? '?' : displayName[0].toUpperCase();

  void signIn(String e, String n) {
    email = e.toLowerCase();
    name = n;
    guest = false;
    notifyListeners();
    toast('Welcome, $displayName 👋');
  }

  void continueAsGuest() {
    guest = true;
    notifyListeners();
  }

  void signOut() {
    email = null;
    name = null;
    guest = false;
    notifyListeners();
  }

  // ---- extra features state ----
  int questsDone = 0, chests = 0, scrambleWins = 0, seqWins = 0, tfBest = 0;
  int challengePerfect = 0, fiveStars = 0, strictDone = 0, weeklyHits = 0, longest = 0;
  int ratingSum = 0, ratings = 0, magnetLeft = 0, loginStreak = 0, weeklyGoal = 300;
  int dayCorrect = 0, dayActs = 0;
  int factsLearned = 0; // NEW: facts seen during focus sessions
  bool earlyBird = false, nightOwl = false, strict = false, breakPrompt = true;
  String loginKey = '', weekClaimed = '', challengeKey = '', dayStamp = '', activeTitle = 'Newcomer';
  List<bool> questClaimed = [false, false, false];
  final ownedTitles = <String>{'Newcomer'};
  final ownedAvatars = <String>{};
  final exams = <Exam>[];

  String _k(DateTime d) => '${d.year}-${d.month}-${d.day}';
  String get todayKey => _k(DateTime.now());

  void ensureDay() {
    if (dayStamp != todayKey) {
      dayStamp = todayKey;
      dayCorrect = 0;
      dayActs = 0;
      questClaimed = [false, false, false];
    }
  }

  // daily login bonus
  bool get canClaimLogin => loginKey != todayKey;

  int get nextLoginBonus {
    final n = DateTime.now();
    final y = _k(DateTime(n.year, n.month, n.day - 1));
    final next = loginKey == y ? loginStreak + 1 : (loginKey == todayKey ? loginStreak : 1);
    return 10 + min(next, 7) * 5;
  }

  String claimLogin() {
    if (!canClaimLogin) return 'Come back tomorrow for more';
    final n = DateTime.now();
    final y = _k(DateTime(n.year, n.month, n.day - 1));
    loginStreak = loginKey == y ? loginStreak + 1 : 1;
    loginKey = todayKey;
    final b = 10 + min(loginStreak, 7) * 5;
    addCoins(b);
    return '🎁 Daily bonus +$b coins (day $loginStreak)';
  }

  // daily quests: (title, progress, target, reward)
  List<(String, int, int, int)> get quests {
    ensureDay();
    return [
      ('Focus for 25 minutes today', todayMinutes, 25, 15),
      ('Answer 3 questions correctly', dayCorrect, 3, 15),
      ('Finish a to-do, game or deck', dayActs, 1, 10),
    ];
  }

  String claimQuest(int i) {
    ensureDay();
    final q = quests[i];
    if (questClaimed[i]) return 'Already claimed';
    if (q.$2 < q.$3) return 'Not done yet';
    questClaimed[i] = true;
    questsDone++;
    addCoins(q.$4);
    if (questClaimed.every((c) => c)) {
      addCoins(20);
      return '🎉 All quests done! +${q.$4} +20 bonus coins';
    }
    return '📜 Quest complete +${q.$4} coins';
  }

  // weekly goal
  DateTime get _monday {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day - (n.weekday - 1));
  }

  int get weekMinutes => history.where((h) => !h.at.isBefore(_monday)).fold(0, (s, h) => s + h.mins);
  bool get weeklyClaimed => weekClaimed == _k(_monday);

  String claimWeekly() {
    if (weeklyClaimed) return 'Already claimed this week';
    if (weekMinutes < weeklyGoal) return '${weeklyGoal - weekMinutes} more minutes to go';
    weekClaimed = _k(_monday);
    weeklyHits++;
    addCoins(60);
    return '📆 Weekly goal reached +60 coins';
  }

  int minutesOn(DateTime d) => history
      .where((h) => h.at.year == d.year && h.at.month == d.month && h.at.day == d.day)
      .fold(0, (s, h) => s + h.mins);

  // daily challenge
  bool get challengeDone => challengeKey == todayKey;

  void finishChallenge(int right) {
    ensureDay();
    challengeKey = todayKey;
    qAsked += 5;
    qRight += right;
    dayCorrect += right;
    final r = right * 4 + (right == 5 ? 15 : 0);
    if (right == 5) challengePerfect++;
    addCoins(r);
    toast('🏁 Challenge: $right/5 · +$r coins');
  }

  // leaderboard against friendly bots (changes every week)
  List<(String, int, bool)> get board {
    final m = _monday;
    final seed = m.year * 400 + m.month * 31 + m.day;
    const names = ['Maya', 'Jordan', 'Sam', 'Priya', 'Leo'];
    final rows = <(String, int, bool)>[
      for (int i = 0; i < names.length; i++) (names[i], 30 + ((seed * (i + 3) * 7919) % 260), false),
      (displayName, weekMinutes, true),
    ];
    rows.sort((a, b) => b.$2.compareTo(a.$2));
    return rows;
  }

  bool get isTopRival => weekMinutes > 0 && board.first.$3;

  // focus rating
  void rate(int stars) {
    ratings++;
    ratingSum += stars;
    if (stars == 5) fiveStars++;
    if (history.isNotEmpty) history.first.rating = stars;
    notifyListeners();
  }

  // exams
  void addExam(String n, DateTime d) {
    exams.add(Exam(n, d));
    exams.sort((a, b) => a.date.compareTo(b.date));
    notifyListeners();
    toast('📅 Added $n');
  }

  void removeExam(Exam e) {
    exams.remove(e);
    notifyListeners();
  }

  // extra rewards
  String openChest() {
    if (coins < 50) return 'Need ${50 - coins} more coins';
    coins -= 50;
    chests++;
    final r = 10 + Random().nextInt(101);
    coins += r;
    notifyListeners();
    return '📦 Chest opened: +$r coins${r >= 90 ? ' 🎉 Jackpot!' : ''}';
  }

  String buyMagnet() {
    if (magnetLeft > 0) return 'Magnet already active';
    if (coins < 120) return 'Need ${120 - coins} more coins';
    coins -= 120;
    magnetLeft = 3;
    notifyListeners();
    return '🧲 +50% coins for your next 3 sessions!';
  }

  String pickTitle(String t) {
    if (ownedTitles.contains(t)) {
      activeTitle = t;
      notifyListeners();
      return '🎖️ Title set: $t';
    }
    final c = titles[t] ?? 0;
    if (coins < c) return 'Need ${c - coins} more coins';
    coins -= c;
    ownedTitles.add(t);
    activeTitle = t;
    notifyListeners();
    return '🎖️ Unlocked title: $t';
  }

  String pickAvatar(String a) {
    if (ownedAvatars.contains(a)) {
      avatar = a;
      notifyListeners();
      return '$a equipped';
    }
    if (coins < 40) return 'Need ${40 - coins} more coins';
    coins -= 40;
    ownedAvatars.add(a);
    avatar = a;
    notifyListeners();
    return '$a unlocked!';
  }

  void giveUp() {
    breakCombo();
    if (strict) {
      final p = min(coins, 10);
      coins -= p;
      if (p > 0) toast('🔒 Strict mode: -$p coins');
      notifyListeners();
    }
  }

  String get summary =>
      '🔒 Lock In stats\nLevel $level $title · 🎖️ $activeTitle\n⏱ ${minutes ~/ 60}h ${minutes % 60}m focused in $sessions sessions\n📅 Streak: $streak days (best $bestStreak)\n🪙 $xp coins earned · 🏅 ${achievements.where((a) => a.ok()).length}/${achievements.length} badges';

  void resetAll() {
    coins = xp = sessions = minutes = games = clean = 0;
    combo = bestCombo = goalHits = todosDone = cardsReviewed = 0;
    qAsked = qRight = 0;
    questsDone = chests = scrambleWins = seqWins = tfBest = 0;
    factsLearned = 0;
    challengePerfect = fiveStars = strictDone = weeklyHits = longest = 0;
    ratingSum = ratings = magnetLeft = loginStreak = dayCorrect = dayActs = 0;
    earlyBird = nightOwl = doubleNext = comboShield = false;
    loginKey = weekClaimed = challengeKey = dayStamp = '';
    activeTitle = 'Newcomer';
    accent = 0x7C5CFF;
    owned
      ..clear()
      ..add(0x7C5CFF);
    ownedTitles
      ..clear()
      ..add('Newcomer');
    ownedAvatars.clear();
    history.clear();
    bySubject.clear();
    todos.clear();
    exams.clear();
    notifyListeners();
    toast('Progress reset');
  }

  int get level => xp ~/ 100 + 1;
  String get title => const ['Rookie', 'Focused', 'Scholar', 'Brainiac', 'Genius', 'Legend'][min((level - 1) ~/ 2, 5)];

  int get todayMinutes {
    final n = DateTime.now();
    return history
        .where((h) => h.at.year == n.year && h.at.month == n.month && h.at.day == n.day)
        .fold(0, (s, h) => s + h.mins);
  }

  void touch() => notifyListeners();

  // NEW: save a fact from the focus timer into a flashcard deck
  void saveFact(String front, String back) {
    var d = decks.where((x) => x.name == 'Saved facts').firstOrNull;
    if (d == null) {
      d = Deck('Saved facts', []);
      decks.add(d);
    }
    if (d.cards.any((c) => c.$1 == front)) {
      toast('Already in your Saved facts deck 🃏');
      return;
    }
    d.cards.add((front, back));
    notifyListeners();
    toast('Saved to your "Saved facts" deck 🃏');
  }

  void addCoins(int n) {
    final before = level;
    coins += n;
    xp += n;
    final up = level > before;
    if (up) coins += level * 10; // level-up bonus
    notifyListeners();
    if (up) toast('⬆️ Level up! Level $level · $title · +${level * 10} bonus coins 🎁');
  }

  void gameDone(int n) {
    ensureDay();
    dayActs++;
    games++;
    addCoins(n);
    if (n > 0) toast('+$n coins 🪙');
  }

  void reviewDone(int reviewed, int n) {
    ensureDay();
    dayActs++;
    cardsReviewed += reviewed;
    addCoins(n);
    toast('Deck reviewed +$n coins 🃏');
  }

  void answerQ(bool right) {
    ensureDay();
    qAsked++;
    if (right) {
      qRight++;
      dayCorrect++;
      addCoins(3);
      toast('Correct! +3 coins ❓');
    } else {
      notifyListeners();
      toast('Not quite, keep going 💪');
    }
  }

  void toggleTodo(Todo t) {
    t.done = !t.done;
    if (t.done && !t.paid) {
      t.paid = true;
      ensureDay();
      dayActs++;
      todosDone++;
      addCoins(5);
      toast('Task done +5 coins ✅');
    } else {
      notifyListeners();
    }
  }

  (int, List<String>) completeSession(Subject s, int mins, int d, String task) {
    final lines = <String>['⏱ Focus time +${mins * 2}'];
    final wasToday = todayMinutes;
    int r = mins * 2;
    sessions++;
    minutes += mins;
    bySubject[s.name] = (bySubject[s.name] ?? 0) + mins;
    if (d == 0) {
      clean++;
      combo++;
      bestCombo = max(bestCombo, combo);
      r += 10;
      lines.add('🧘 Zero distractions +10');
      if (combo > 1) {
        final b = min(combo, 6) * 3;
        r += b;
        lines.add('🔥 Combo x$combo +$b');
      }
    } else if (comboShield) {
      comboShield = false;
      lines.add('🛡️ Combo shield protected your combo');
    } else {
      combo = 0;
    }
    if (wasToday < dailyGoal && wasToday + mins >= dailyGoal) {
      goalHits++;
      r += 25;
      lines.add('🎯 Daily goal hit +25');
    }
    final hr = DateTime.now().hour;
    if (hr < 8) earlyBird = true;
    if (hr >= 22) nightOwl = true;
    longest = max(longest, mins);
    ensureDay();
    if (strict) {
      final b = (r * 0.2).round();
      r += b;
      strictDone++;
      lines.add('🔒 Strict mode +$b');
    }
    if (magnetLeft > 0) {
      final b = (r * 0.5).round();
      r += b;
      magnetLeft--;
      lines.add('🧲 Coin magnet +$b');
    }
    if (doubleNext) {
      r *= 2;
      doubleNext = false;
      lines.add('⚡ 2x power-up doubled it!');
    }
    history.insert(0, SessionLog(s, task, mins, d, r, DateTime.now()));
    addCoins(r);
    return (r, lines);
  }

  String pick(ShopItem i) {
    if (owned.contains(i.color)) {
      accent = i.color;
      notifyListeners();
      return '${i.name} equipped';
    }
    if (coins < i.cost) return 'Need ${i.cost - coins} more coins';
    coins -= i.cost;
    owned.add(i.color);
    accent = i.color;
    notifyListeners();
    return '${i.name} unlocked!';
  }

  String buyDouble() {
    if (doubleNext) return '2x is already active';
    if (coins < 80) return 'Need ${80 - coins} more coins';
    coins -= 80;
    doubleNext = true;
    notifyListeners();
    return '⚡ Your next session earns 2x coins!';
  }
}

final app = AppState();

final achievements = <Achievement>[
  Achievement('🔒', 'First Lock-In', 'Finish a session', () => app.sessions >= 1),
  Achievement('🔥', 'On a Roll', 'Finish 5 sessions', () => app.sessions >= 5),
  Achievement('💎', 'Diamond Mind', 'Finish 15 sessions', () => app.sessions >= 15),
  Achievement('⏱️', '100 Minutes', 'Focus for 100 min', () => app.minutes >= 100),
  Achievement('🚀', '500 Minutes', 'Focus for 500 min', () => app.minutes >= 500),
  Achievement('🧘', 'Zero Distractions', 'Session with no app exits', () => app.clean >= 1),
  Achievement('⚡', 'Combo King', '3 clean sessions in a row', () => app.bestCombo >= 3),
  Achievement('🎯', 'Goal Getter', 'Hit your daily goal', () => app.goalHits >= 1),
  Achievement('🎮', 'Gamer Brain', 'Play 3 minigames', () => app.games >= 3),
  Achievement('🕹️', 'Arcade Pro', 'Play 10 minigames', () => app.games >= 10),
  Achievement('✅', 'Task Master', 'Finish 5 to-dos', () => app.todosDone >= 5),
  Achievement('🃏', 'Card Shark', 'Review 20 flashcards', () => app.cardsReviewed >= 20),
  Achievement('❓', 'Topic Expert', 'Answer 10 topic questions right', () => app.qRight >= 10),
  Achievement('🧠', 'Big Brain', 'Answer 30 topic questions right', () => app.qRight >= 30),
  Achievement('🪙', 'Rich', 'Earn 500 coins', () => app.xp >= 500),
  Achievement('📅', '3-Day Streak', 'Study 3 days in a row', () => app.bestStreak >= 3),
  Achievement('🗓️', 'Week Warrior', 'Study 7 days in a row', () => app.bestStreak >= 7),
  Achievement('💯', 'Quiz Whiz', '80%+ right over 10+ questions', () => app.qAsked >= 10 && app.qRight / app.qAsked >= 0.8),
  Achievement('📇', 'Deck Builder', 'Have 3 flashcard decks', () => app.decks.length >= 3),
  Achievement('🎨', 'Style Icon', 'Own 3 themes', () => app.owned.length >= 3),
  Achievement('👤', 'Account Created', 'Sign in with your email', () => app.email != null),
  Achievement('🐦', 'Early Bird', 'Finish a session before 8am', () => app.earlyBird),
  Achievement('🦉', 'Night Owl', 'Finish a session after 10pm', () => app.nightOwl),
  Achievement('🏃', 'Marathon', 'Do a 90+ minute session', () => app.longest >= 90),
  Achievement('📜', 'Quest Master', 'Complete 5 daily quests', () => app.questsDone >= 5),
  Achievement('🏰', 'Quest Legend', 'Complete 25 daily quests', () => app.questsDone >= 25),
  Achievement('📦', 'Chest Opener', 'Open 3 mystery chests', () => app.chests >= 3),
  Achievement('📅', 'Exam Ready', 'Add an exam countdown', () => app.exams.isNotEmpty),
  Achievement('🔤', 'Word Wizard', 'Win Word Scramble 3 times', () => app.scrambleWins >= 3),
  Achievement('🔢', 'Sequence Sage', 'Win Number Sequence 3 times', () => app.seqWins >= 3),
  Achievement('⚖️', 'Quick Judge', 'Score 10+ in True or False', () => app.tfBest >= 10),
  Achievement('🏁', 'Perfectionist', 'Get 5/5 in a daily challenge', () => app.challengePerfect >= 1),
  Achievement('⭐', 'Five Stars', 'Rate 5 sessions 5 stars', () => app.fiveStars >= 5),
  Achievement('📈', 'Level 5', 'Reach level 5', () => app.level >= 5),
  Achievement('🚀', 'Level 10', 'Reach level 10', () => app.level >= 10),
  Achievement('🛍️', 'Collector', 'Own 5 themes', () => app.owned.length >= 5),
  Achievement('💰', 'Big Spender', 'Earn 1000 coins', () => app.xp >= 1000),
  Achievement('🏅', 'Two-Week Streak', 'Study 14 days in a row', () => app.bestStreak >= 14),
  Achievement('🔒', 'Strict Scholar', 'Finish 3 strict sessions', () => app.strictDone >= 3),
  Achievement('📆', 'Weekly Winner', 'Hit your weekly goal', () => app.weeklyHits >= 1),
  Achievement('👑', 'Top of the Board', 'Beat every rival this week', () => app.isTopRival),
  Achievement('🎭', 'Fashionista', 'Unlock a premium avatar', () => app.ownedAvatars.isNotEmpty),
  Achievement('🎖️', 'Title Holder', 'Own 3 titles', () => app.ownedTitles.length >= 3),
  Achievement('🎁', 'Daily Visitor', '3-day login streak', () => app.loginStreak >= 3),
  Achievement('💎', 'Loyal Learner', '7-day login streak', () => app.loginStreak >= 7),
  Achievement('💡', 'Curious Mind', 'Learn 10 facts while focusing', () => app.factsLearned >= 10),
  Achievement('🔭', 'Knowledge Hoarder', 'Learn 50 facts while focusing', () => app.factsLearned >= 50),
];

// ---------------------------------------------------------------------------
// ACCOUNT: sign-in screen + account card
// ---------------------------------------------------------------------------
final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final e = _email.text.trim();
    if (!_emailRe.hasMatch(e)) {
      setState(() => _error = 'Enter a valid email, e.g. you@example.com');
      return;
    }
    HapticFeedback.mediumImpact();
    app.signIn(e, _name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final c = app.accent;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tint(c, 0x77), kBg, kBg],
            stops: const [0, 0.5, 1],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('LOCK IN 🔒',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  const SizedBox(height: 6),
                  const Text('Sign in to create your account',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final f in const ['⏱️ Focus timer', '💡 Learn while you focus', '🎮 Arcade', '🃏 Flashcards', '❓ Quizzes', '📊 Stats', '🏅 Badges'])
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: glass(r: 20),
                          child: Text(f, style: const TextStyle(fontSize: 12, color: Colors.white70)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: glass(c: c, r: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.person_outline),
                            hintText: 'Your name (optional)',
                            filled: true,
                            fillColor: kCard,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.email_outlined),
                            hintText: 'Email address',
                            errorText: _error,
                            filled: true,
                            fillColor: kCard,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 50,
                          child: FilledButton(
                            onPressed: _submit,
                            child: const Text('Sign in / Create account',
                                style: TextStyle(fontWeight: FontWeight.w900)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Your email is only used for your profile on this device.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11)),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: app.continueAsGuest,
                    child: const Text('Continue as guest', style: TextStyle(color: Colors.white54)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Shows who is signed in, with a sign out button.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => GestureDetector(
        onTap: () => editProfile(context),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: glass(c: app.accent),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: tint(app.accent, 0x55),
                child: Text(app.avatar, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.displayName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(app.email ?? 'Guest · progress is not linked to an account',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text('🎖️ ${app.activeTitle} · Level ${app.level} ${app.title} · 📅 ${app.streak}-day streak',
                        style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    const Text('Tap to edit profile', style: TextStyle(color: Colors.white38, fontSize: 10)),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => confirmSignOut(context),
                child: Text(app.email == null ? 'Sign in' : 'Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const avatars = ['🧑‍🎓', '🦊', '🐼', '🦁', '🐯', '🐸', '🦉', '🐙', '🚀', '🔥', '⚡', '🧠', '🎯', '👑', '🌟', '🎧'];

Future<void> editProfile(BuildContext context) {
  final ctl = TextEditingController(text: app.name ?? '');
  String pick = app.avatar;
  return showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: const Text('Edit profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Display name', hintText: 'e.g. Alex'),
              ),
              const SizedBox(height: 14),
              const Text('Choose an avatar', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in [...avatars, ...premiumAvatars.where(app.ownedAvatars.contains)])
                    GestureDetector(
                      onTap: () => setS(() => pick = a),
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: glass(c: app.accent, r: 12, on: pick == a),
                        child: Text(a, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              app.setProfile(ctl.text.trim(), pick);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

Future<void> confirmSignOut(BuildContext context) async {
  if (app.email == null) {
    app.signOut(); // guests just go back to the sign-in screen
    return;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Sign out?'),
      content: const Text('You will return to the sign-in screen. Progress is only stored while the app is open.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
      ],
    ),
  );
  if (ok == true) app.signOut();
}

// ---------------------------------------------------------------------------
// APP + SHELL
// ---------------------------------------------------------------------------
void main() => runApp(const LockInApp());

class LockInApp extends StatelessWidget {
  const LockInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => MaterialApp(
        title: 'Lock In',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: kBg,
          colorScheme: ColorScheme.fromSeed(seedColor: solid(app.accent), brightness: Brightness.dark),
        ),
        home: app.signedIn ? const Shell() : const AuthScreen(),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tint(app.accent, 0x55), kBg, kBg],
              stops: const [0, 0.4, 1],
            ),
          ),
          child: SafeArea(
            child: IndexedStack(
              index: _index,
              children: const [HomeTab(), ArcadeTab(), StudyTab(), StatsTab(), RewardsTab()],
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: const Color(0xFF12121F),
          indicatorColor: tint(app.accent, 0x66),
          selectedIndex: _index,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.lock_clock), label: 'Focus'),
            NavigationDestination(icon: Icon(Icons.sports_esports), label: 'Arcade'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Study'),
            NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Stats'),
            NavigationDestination(icon: Icon(Icons.emoji_events), label: 'Rewards'),
          ],
        ),
      ),
    );
  }
}

class StatsBar extends StatelessWidget {
  const StatsBar({super.key});

  Widget pill(String text) => Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: const Color(0x44000000), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [solid(app.accent), solid(0x1A1030)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [BoxShadow(color: tint(app.accent, 0x77), blurRadius: 22, offset: const Offset(0, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('LOCK IN 🔒',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
                const Spacer(),
                if (app.doubleNext) pill('⚡ 2x'),
                if (app.comboShield) pill('🛡️'),
                if (app.magnetLeft > 0) pill('🧲 ${app.magnetLeft}'),
                if (app.streak > 0) pill('📅 ${app.streak}'),
                if (app.combo > 0) pill('🔥 ${app.combo}'),
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0x44000000), borderRadius: BorderRadius.circular(20)),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: app.coins.toDouble()),
                    duration: const Duration(milliseconds: 600),
                    builder: (_, v, _) => Text('🪙 ${v.round()}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('Level ${app.level} · ${app.title}', style: const TextStyle(fontWeight: FontWeight.w800)),
                const Spacer(),
                Text('${app.xp % 100}/100 XP', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(end: (app.xp % 100) / 100),
              duration: const Duration(milliseconds: 600),
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                backgroundColor: const Color(0x44000000),
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GoalCard extends StatelessWidget {
  const GoalCard({super.key});

  void _pick(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Daily focus goal'),
        content: Wrap(
          spacing: 8,
          children: [
            for (final g in [30, 60, 90, 120, 180])
              ChoiceChip(
                label: Text('$g min'),
                selected: app.dailyGoal == g,
                onSelected: (_) {
                  app.dailyGoal = g;
                  app.touch();
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final t = app.todayMinutes;
        final p = (t / app.dailyGoal).clamp(0.0, 1.0).toDouble();
        return GestureDetector(
          onTap: () => _pick(context),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: glass(c: app.accent),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: p,
                        strokeWidth: 5,
                        strokeCap: StrokeCap.round,
                        color: solid(app.accent),
                        backgroundColor: const Color(0x22FFFFFF),
                      ),
                      Text(p >= 1 ? '✅' : '🎯', style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Today's goal: $t / ${app.dailyGoal} min",
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const Text('Hit it for +25 bonus coins · tap to change',
                          style: TextStyle(color: Colors.white54, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// NEW: shown on the home screen once a subject and length are picked
class LearnPreview extends StatelessWidget {
  final Subject subject;
  final int minutes;
  const LearnPreview({super.key, required this.subject, required this.minutes});

  @override
  Widget build(BuildContext context) {
    final f = subjectFacts[subject.name] ?? const <(String, String)>[];
    final g = guides[subject.name] ?? const <(String, String)>[];
    final n = max(1, minutes * 60 ~/ 50);
    final topics = [...f.map((e) => e.$1), ...g.map((e) => e.$1)].take(4).join(' · ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: glass(c: subject.color, r: 14, on: true),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('📚', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("You'll learn while you focus", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 2),
                Text('About $n ${subject.name} facts plus pop quizzes will appear during this $minutes min session. Topics: $topics',
                    style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// HOME TAB
// ---------------------------------------------------------------------------
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int _subject = 0, _minutes = 25;
  final _task = TextEditingController();

  @override
  void dispose() {
    _task.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = subjects[_subject];
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ListenableBuilder(
                listenable: app,
                builder: (context, _) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('${greeting()}, ${app.displayName} ${app.avatar}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                ),
              ),
              const StatsBar(),
              const SizedBox(height: 12),
              const GoalCard(),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: glass(c: app.accent, r: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tip of the day: ${studyTips[DateTime.now().day % studyTips.length].$1}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(studyTips[DateTime.now().day % studyTips.length].$2,
                              style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.3)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const DailyHub(),
              ListenableBuilder(
                listenable: app,
                builder: (context, _) {
                  if (app.history.isEmpty) return const SizedBox.shrink();
                  final h = app.history.first;
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => FocusScreen(subject: h.subject, minutes: h.mins, task: h.task)),
                      ),
                      icon: const Icon(Icons.replay),
                      label: Text('Repeat last: ${h.subject.emoji} ${h.subject.name} · ${h.mins} min'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              const Text('Pick your subject', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < subjects.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => _subject = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                        decoration: glass(c: subjects[i].color, r: 14, on: i == _subject),
                        child: Text('${subjects[i].emoji} ${subjects[i].name}',
                            style: TextStyle(
                                fontSize: 13, fontWeight: i == _subject ? FontWeight.w800 : FontWeight.w500)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _task,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.edit_note),
                  hintText: 'What are you working on? (optional)',
                  filled: true,
                  fillColor: kCard,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Text('How long?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Text('$_minutes min', style: TextStyle(fontWeight: FontWeight.w900, color: solid(s.color))),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in [5, 15, 25, 45, 60, 90])
                    ChoiceChip(
                      label: Text('$m'),
                      selected: _minutes == m,
                      onSelected: (_) => setState(() => _minutes = m),
                    ),
                ],
              ),
              Slider(
                value: _minutes.toDouble(),
                min: 5,
                max: 120,
                divisions: 23,
                label: '$_minutes min',
                activeColor: solid(s.color),
                onChanged: (v) => setState(() => _minutes = v.round()),
              ),
              LearnPreview(subject: s, minutes: _minutes),
              const SizedBox(height: 10),
              Text('Earn ${_minutes * 2}+ coins · +10 zero distractions · combo bonuses',
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 14),
              ListenableBuilder(
                listenable: app,
                builder: (context, _) => Container(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                  decoration: glass(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text('❓ Topic questions', style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: const Text('Random questions about your subject during a session (+3 coins each)',
                            style: TextStyle(fontSize: 11)),
                        value: app.quizOn,
                        onChanged: (v) {
                          app.quizOn = v;
                          app.touch();
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text('🔒 Strict mode', style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: const Text('+20% coins, but giving up costs 10 coins', style: TextStyle(fontSize: 11)),
                        value: app.strict,
                        onChanged: (v) {
                          app.strict = v;
                          app.touch();
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: const Text('🎮 Brain boost minigames', style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: const Text('A quick game pops up during long sessions',
                            style: TextStyle(fontSize: 11)),
                        value: app.boostOn,
                        onChanged: (v) {
                          app.boostOn = v;
                          app.touch();
                        },
                      ),
                      if (app.boostOn)
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final m in [3, 5, 10])
                              ChoiceChip(
                                label: Text('every $m min'),
                                selected: app.boostEvery == m * 60,
                                onSelected: (_) {
                                  app.boostEvery = m * 60;
                                  app.touch();
                                },
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FocusScreen(subject: s, minutes: _minutes, task: _task.text.trim()),
                ),
              );
            },
            child: Container(
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(colors: [solid(s.color), tint(s.color, 0xAA)]),
                boxShadow: [BoxShadow(color: tint(s.color, 0x88), blurRadius: 20, offset: const Offset(0, 6))],
              ),
              child: Text('LOCK IN  ${s.emoji}  ${s.name.toUpperCase()}',
                  style: const TextStyle(
                      color: Colors.black, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// FOCUS SCREEN
// ---------------------------------------------------------------------------
class FocusScreen extends StatefulWidget {
  final Subject subject;
  final int minutes;
  final String task;
  const FocusScreen({super.key, required this.subject, required this.minutes, this.task = ''});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  // NEW: educational facts for the chosen subject, rotated every 50 seconds
  late final List<(String, String)> _facts = <(String, String)>[
    ...?subjectFacts[widget.subject.name],
    ...?guides[widget.subject.name],
    ...?guidesExtra[widget.subject.name],
  ]..shuffle();
  int _fi = 0;
  final _shown = <int>{0};

  late final int _total;
  late int _remaining;
  late final AnimationController _pulse;
  int _sinceBoost = 0, _left = 0, _qa = 0, _qr = 0;
  final _milestones = <int>{};
  final _asked = <int>{};
  final _rnd = Random();
  bool _busy = false;
  late int _nextQ;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _total = widget.minutes * 60;
    _remaining = _total;
    _nextQ = 60 + _rnd.nextInt(90); // first question 1-2.5 min in
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) setState(() => _left++);
  }

  void _tick(Timer t) {
    if (_remaining <= 1) {
      t.cancel();
      _finish();
    } else {
      setState(() {
        _remaining--;
        _sinceBoost++;
      });
      final pct = (_total - _remaining) * 100 ~/ _total;
      const msgs = {25: 'Quarter done 💪', 50: 'Halfway there 🔥', 75: 'Final stretch 🏁'};
      for (final m in msgs.entries) {
        if (pct >= m.key && _milestones.add(m.key)) toast(m.value);
      }
      if ((_total - _remaining) % 50 == 0) _nextFact();
      if (app.quizOn && !_busy && (_total - _remaining) >= _nextQ && _remaining > 20) _ask();
    }
  }

  void _nextFact() {
    if (_facts.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _fi++;
      _shown.add(_fi % _facts.length);
    });
  }

  // The plant grows as your session progresses.
  String get _stage {
    final p = 1 - _remaining / _total;
    return p < 0.25 ? '🌱' : p < 0.5 ? '🌿' : p < 0.75 ? '🪴' : p < 1 ? '🌳' : '🍎';
  }

  Widget _factCard() {
    if (_facts.isEmpty) return const SizedBox.shrink();
    final f = _facts[_fi % _facts.length];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: Container(
        key: ValueKey(_fi),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 10),
        decoration: glass(c: widget.subject.color, r: 16, on: true),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('💡 ${f.$1}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                ),
                IconButton(
                  tooltip: 'Save to flashcards',
                  visualDensity: VisualDensity.compact,
                  iconSize: 20,
                  onPressed: () => app.saveFact(f.$1, f.$2),
                  icon: const Icon(Icons.bookmark_add_outlined),
                ),
                IconButton(
                  tooltip: 'Next fact',
                  visualDensity: VisualDensity.compact,
                  iconSize: 22,
                  onPressed: _nextFact,
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(f.$2,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.35)),
            ),
          ],
        ),
      ),
    );
  }

  // A topic question about the chosen subject. Practice mode (the Quiz me button) gives no coins.
  Future<void> _ask({bool practice = false}) async {
    _busy = true;
    HapticFeedback.mediumImpact();
    final q = pickQ(widget.subject.name, _asked);
    final r = await showDialog<bool>(
      context: context,
      builder: (_) => QuizDialog(subject: widget.subject, q: q, reward: !practice),
    );
    if (r != null && !practice) {
      app.answerQ(r);
      _qa++;
      if (r) _qr++;
    }
    if (!practice) _nextQ = (_total - _remaining) + 90 + _rnd.nextInt(120);
    _busy = false;
  }

  void _openGuide() {
    final s = widget.subject;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF12121F),
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text('${s.emoji} ${s.name} study guide',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            ...guideCards(s),
          ],
        ),
      ),
    );
  }

  Future<void> _boost() async {
    _busy = true;
    final g = games[Random().nextInt(games.length)];
    final c = await Navigator.of(context).push<int>(MaterialPageRoute(builder: (_) => g.build()));
    if (c != null) app.gameDone(c);
    _busy = false;
    if (mounted) setState(() => _sinceBoost = 0);
  }

  Future<void> _finish() async {
    if (!mounted) return;
    final me = ModalRoute.of(context);
    Navigator.of(context).popUntil((r) => r == me); // close any open question, guide or game
    HapticFeedback.heavyImpact();
    final s = widget.subject;
    final before = achievements.where((a) => a.ok()).map((a) => a.name).toSet();
    app.factsLearned += _shown.length;
    final (reward, lines) = app.completeSession(s, widget.minutes, _left, widget.task);
    final fresh = achievements.where((a) => a.ok() && !before.contains(a.name)).toList();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Session complete! 🔥'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s.emoji} ${widget.minutes} min of ${s.name}', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final l in lines) Text(l),
            if (_left > 0) Text('📵 You left the app $_left time(s)'),
            if (_qa > 0) Text('❓ Questions: $_qr/$_qa right'),
            if (_facts.isNotEmpty) Text('💡 Facts learned: ${_shown.length}'),
            if (_facts.isNotEmpty)
              for (final i in _shown.take(3))
                Text('   • ${_facts[i % _facts.length].$1}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12)),
            if (app.streak > 0) Text('📅 Day streak: ${app.streak}'),
            const Divider(),
            Text('Total +$reward coins 🪙', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            for (final a in fresh) Text('🏅 New badge: ${a.emoji} ${a.name}'),
          ],
        ),
        actions: [FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Claim'))],
      ),
    );
    if (mounted) {
      final star = await askRating(context);
      if (star != null) app.rate(star);
    }
    if (mounted && app.breakPrompt) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Take a break? ☕'),
          content: const Text('A short 5-minute break helps your brain absorb what you just learned.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Skip')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Start break')),
          ],
        ),
      );
      if (go == true && mounted) {
        await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const BreakScreen()));
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmGiveUp() async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Give up?'),
        content: Text(app.strict
            ? "Strict mode is on: you'll lose 10 coins and your combo resets. Stay locked in."
            : "You won't earn any coins and your combo resets. Stay locked in."),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Keep going')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Give up', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (quit == true && mounted) {
      _timer?.cancel();
      app.giveUp();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.subject;
    final every = app.boostEvery;
    final ready = _sinceBoost >= every;
    final prog = 1 - _remaining / _total;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmGiveUp();
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tint(s.color, 0x77), kBg],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Text('${s.emoji}  ${s.name.toUpperCase()}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  if (widget.task.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text('📝 ${widget.task}',
                          textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ),
                  const Spacer(),
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, child) => Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: tint(s.color, 0x66), blurRadius: 30 + 30 * _pulse.value)],
                      ),
                      child: child,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        SizedBox(
                          width: 210,
                          height: 210,
                          child: CircularProgressIndicator(
                            value: prog,
                            strokeWidth: 10,
                            strokeCap: StrokeCap.round,
                            color: solid(s.color),
                            backgroundColor: const Color(0x22FFFFFF),
                          ),
                        ),
                        // subject emoji rides the progress ring
                        Transform.translate(
                          offset: Offset(cos(-pi / 2 + 2 * pi * prog) * 100, sin(-pi / 2 + 2 * pi * prog) * 100),
                          child: Text(s.emoji, style: const TextStyle(fontSize: 22)),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_stage, style: const TextStyle(fontSize: 30)),
                            Text(fmt(_remaining), style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w900)),
                            Text('${(prog * 100).round()}% done',
                                style: const TextStyle(color: Colors.white54, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _factCard(),
                  const SizedBox(height: 6),
                  Text('Distractions: $_left   ·   🔥 Combo: ${app.combo}',
                      style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _openGuide,
                        icon: const Icon(Icons.menu_book, size: 18),
                        label: const Text('Guide'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _ask(practice: true),
                        icon: const Icon(Icons.quiz, size: 18),
                        label: const Text('Quiz'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => SearchScreen(subject: widget.subject.name)),
                        ),
                        icon: const Icon(Icons.search, size: 18),
                        label: const Text('Search'),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (app.boostOn)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: ready ? _boost : null,
                        child: Text(
                          ready ? '🎮 Brain boost ready! Tap to play' : 'Brain boost in ${fmt(every - _sinceBoost)}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  TextButton(
                    onPressed: _confirmGiveUp,
                    child: const Text('Give up', style: TextStyle(color: Colors.white38)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ARCADE TAB + GAME LIST
// ---------------------------------------------------------------------------
class Game {
  final String emoji, title, desc;
  final int color;
  final Widget Function() build;
  Game(this.emoji, this.title, this.desc, this.color, this.build);
}

final games = <Game>[
  Game('🧮', 'Quick Maths', '5 questions, up to 20 coins', 0x4F8CFF, () => const MathGame()),
  Game('🎯', 'Tap Rush', 'Hit the target for 10 seconds', 0xFF4DA6, () => const TapRushGame()),
  Game('❓', 'Trivia', '5 general knowledge questions', 0xB26BFF, () => const TriviaGame()),
  Game('🧠', 'Memory Pads', 'Repeat the growing pattern', 0x2ECC71, () => const SimonGame()),
  Game('⚡', 'Reaction', 'Tap the moment it turns green', 0xFFC83D, () => const ReactionGame()),
  Game('🎨', 'Colour Clash', 'Does the colour match the word?', 0x22D3EE, () => const ColorGame()),
  Game('🔤', 'Word Scramble', 'Unscramble 5 study words', 0xFF7A59, () => const ScrambleGame()),
  Game('🔢', 'Number Sequence', 'Find the next number', 0x34D399, () => const SequenceGame()),
  Game('⚖️', 'True or False', '20 second sprint', 0xA78BFA, () => const TrueFalseGame()),
  Game('🚀', 'Subject Blitz', '8 mixed questions from every subject', 0xFF8A3D, () => const BlitzGame()),
];

class ArcadeTab extends StatelessWidget {
  const ArcadeTab({super.key});

  Future<void> _play(BuildContext context, Game g) async {
    final c = await Navigator.of(context).push<int>(MaterialPageRoute(builder: (_) => g.build()));
    if (c != null) app.gameDone(c);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const StatsBar(),
        const SizedBox(height: 18),
        const Text('Arcade 🎮', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const Text('Quick brain games. Win coins.', style: TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 12),
        for (final g in games)
          GestureDetector(
            onTap: () => _play(context, g),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(colors: [tint(g.color, 0xCC), solid(0x1A1030)]),
                boxShadow: [BoxShadow(color: tint(g.color, 0x33), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Text(g.emoji, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                        Text(g.desc, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.play_circle_fill, color: Colors.white70),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// SHARED GAME WIDGETS
// ---------------------------------------------------------------------------
class GameScaffold extends StatelessWidget {
  final String title;
  final Widget child;
  const GameScaffold({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), backgroundColor: kBg),
        body: Padding(padding: const EdgeInsets.all(22), child: child),
      );
}

class ResultView extends StatelessWidget {
  final String big;
  final int coins;
  const ResultView({super.key, required this.big, required this.coins});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(big, style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('+$coins coins 🪙', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 22),
            FilledButton(onPressed: () => Navigator.of(context).pop(coins), child: const Text('Collect')),
          ],
        ),
      );
}

// ---------------------------------------------------------------------------
// GAME 1: QUICK MATHS (small buttons, gets harder each question)
// ---------------------------------------------------------------------------
class MathGame extends StatefulWidget {
  const MathGame({super.key});

  @override
  State<MathGame> createState() => _MathGameState();
}

class _MathGameState extends State<MathGame> {
  final _r = Random();
  int _q = 0, _score = 0, _a = 0, _b = 0, _ans = 0;
  String _op = '+';
  List<int> _opts = [];

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _a = _r.nextInt(10 + _q * 3) + 2;
    _b = _r.nextInt(10 + _q * 3) + 2;
    final k = _r.nextInt(3);
    _op = ['+', '-', '×'][k];
    _ans = k == 0 ? _a + _b : (k == 1 ? _a - _b : _a * _b);
    final s = <int>{_ans};
    while (s.length < 4) {
      s.add(_ans + _r.nextInt(11) - 5);
    }
    _opts = s.toList()..shuffle(_r);
  }

  void _pick(int v) {
    if (v == _ans) {
      _score++;
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.vibrate();
    }
    setState(() {
      _q++;
      if (_q < 5) _next();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Quick Maths 🧮',
      child: _q >= 5
          ? ResultView(big: '$_score / 5', coins: _score * 4)
          : Column(
              children: [
                Text('Question ${_q + 1} of 5', style: const TextStyle(color: Colors.white54)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _q / 5,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                ),
                const Spacer(),
                Text('$_a $_op $_b = ?', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900)),
                const Spacer(),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: _opts
                      .map((o) => SizedBox(
                            width: 84,
                            height: 40,
                            child: FilledButton(
                              style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                              onPressed: () => _pick(o),
                              child: Text('$o', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 40),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// GAME 2: TAP RUSH
// ---------------------------------------------------------------------------
class TapRushGame extends StatefulWidget {
  const TapRushGame({super.key});

  @override
  State<TapRushGame> createState() => _TapRushGameState();
}

class _TapRushGameState extends State<TapRushGame> {
  final _r = Random();
  int _time = 10, _score = 0;
  Alignment _pos = Alignment.center;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_time <= 1) t.cancel();
      setState(() => _time--);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _hit() {
    if (_time <= 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      _score++;
      _pos = Alignment(_r.nextDouble() * 1.8 - 0.9, _r.nextDouble() * 1.8 - 0.9);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Tap Rush 🎯',
      child: _time <= 0
          ? ResultView(big: '$_score taps', coins: _score ~/ 2)
          : Column(
              children: [
                Text('⏱ $_time     🎯 $_score', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Expanded(
                  child: Align(
                    alignment: _pos,
                    child: GestureDetector(
                      onTapDown: (_) => _hit(),
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: solid(app.accent),
                          boxShadow: [BoxShadow(color: tint(app.accent, 0x99), blurRadius: 22)],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// GAME 3: TRIVIA
// ---------------------------------------------------------------------------
const _bank = <(String, List<String>, int)>[
  ('Chemical symbol for gold?', ['Au', 'Ag', 'Gd', 'Go'], 0),
  ('Powerhouse of the cell?', ['Nucleus', 'Mitochondria', 'Ribosome', 'Golgi'], 1),
  ('Capital of Australia?', ['Sydney', 'Melbourne', 'Canberra', 'Perth'], 2),
  ('Who wrote Romeo and Juliet?', ['Dickens', 'Austen', 'Shakespeare', 'Orwell'], 2),
  ('Speed of light is about…', ['300,000 km/s', '30,000 km/s', '3,000 km/s', '3 million km/s'], 0),
  ('"Hola" is which language?', ['French', 'Italian', 'Portuguese', 'Spanish'], 3),
  ('Binary 101 equals…', ['3', '5', '6', '7'], 1),
  ('Year WW2 ended?', ['1943', '1944', '1945', '1946'], 2),
  ('Largest planet?', ['Saturn', 'Jupiter', 'Neptune', 'Earth'], 1),
  ('Primary colours of light?', ['RYB', 'RGB', 'CMY', 'RBW'], 1),
  ('Square root of 144?', ['10', '11', '12', '14'], 2),
  ('Study of the mind is…', ['Sociology', 'Psychology', 'Biology', 'Geology'], 1),
  ('H2O is…', ['Salt', 'Water', 'Hydrogen', 'Oxygen'], 1),
  ('Which is a prime number?', ['21', '27', '29', '33'], 2),
  ('Who painted the Mona Lisa?', ['Van Gogh', 'Picasso', 'Da Vinci', 'Monet'], 2),
  ('Opposite of supply in economics?', ['Demand', 'Price', 'Profit', 'Tax'], 0),
];

class TriviaGame extends StatefulWidget {
  const TriviaGame({super.key});

  @override
  State<TriviaGame> createState() => _TriviaGameState();
}

class _TriviaGameState extends State<TriviaGame> {
  final _r = Random();
  late final List<(String, List<String>, int)> _qs = ([..._bank]..shuffle(_r)).take(5).toList();
  int _i = 0, _score = 0, _picked = -1;
  late List<String> _opts;
  late String _answer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final q = _qs[_i];
    _answer = q.$2[q.$3];
    _opts = [...q.$2]..shuffle(_r);
    _picked = -1;
  }

  Future<void> _pick(int i) async {
    if (_picked != -1) return;
    setState(() {
      _picked = i;
      if (_opts[i] == _answer) _score++;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _i++;
      if (_i < 5) _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_i >= 5) {
      return GameScaffold(title: 'Trivia ❓', child: ResultView(big: '$_score / 5', coins: _score * 4));
    }
    return GameScaffold(
      title: 'Trivia ❓',
      child: Column(
        children: [
          Text('Question ${_i + 1} of 5', style: const TextStyle(color: Colors.white54)),
          const Spacer(),
          Text(_qs[_i].$1,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const Spacer(),
          for (int k = 0; k < 4; k++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _picked == -1
                        ? null
                        : (_opts[k] == _answer
                            ? Colors.green
                            : (k == _picked ? Colors.redAccent : const Color(0x33FFFFFF))),
                  ),
                  onPressed: () => _pick(k),
                  child: Text(_opts[k], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// GAME 4: MEMORY PADS (Simon)
// ---------------------------------------------------------------------------
class SimonGame extends StatefulWidget {
  const SimonGame({super.key});

  @override
  State<SimonGame> createState() => _SimonGameState();
}

class _SimonGameState extends State<SimonGame> {
  static const cols = [0xFF4D6D, 0x2ECC71, 0x4F8CFF, 0xFFC83D];
  final _r = Random();
  final _seq = <int>[];
  int _step = 0, _lit = -1, _score = 0;
  bool _showing = true, _over = false;

  @override
  void initState() {
    super.initState();
    _round();
  }

  Future<void> _round() async {
    _seq.add(_r.nextInt(4));
    _step = 0;
    setState(() => _showing = true);
    await Future.delayed(const Duration(milliseconds: 600));
    for (final i in _seq) {
      if (!mounted) return;
      setState(() => _lit = i);
      await Future.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() => _lit = -1);
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (mounted) setState(() => _showing = false);
  }

  void _tap(int i) {
    if (_showing || _over) return;
    HapticFeedback.selectionClick();
    setState(() => _lit = i);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _lit = -1);
    });
    if (i != _seq[_step]) {
      setState(() => _over = true);
      return;
    }
    _step++;
    if (_step == _seq.length) {
      _score = _seq.length;
      if (_score >= 8) {
        setState(() => _over = true);
      } else {
        _round();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Memory Pads 🧠',
      child: _over
          ? ResultView(big: 'Round $_score', coins: _score * 3)
          : Column(
              children: [
                Text(_showing ? 'Watch…' : 'Your turn!',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (int i = 0; i < 4; i++)
                        GestureDetector(
                          onTap: () => _tap(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              color: tint(cols[i], _lit == i ? 0xFF : 0x55),
                              boxShadow: _lit == i ? [BoxShadow(color: solid(cols[i]), blurRadius: 24)] : [],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// GAME 5: REACTION
// ---------------------------------------------------------------------------
class ReactionGame extends StatefulWidget {
  const ReactionGame({super.key});

  @override
  State<ReactionGame> createState() => _ReactionGameState();
}

class _ReactionGameState extends State<ReactionGame> {
  final _r = Random();
  int _state = 0; // 0 wait, 1 go, 2 too early, 3 done
  int _ms = 0;
  DateTime _start = DateTime.now();
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _arm() {
    _state = 0;
    _t = Timer(Duration(milliseconds: 1500 + _r.nextInt(3000)), () {
      if (!mounted) return;
      setState(() {
        _state = 1;
        _start = DateTime.now();
      });
    });
  }

  void _tap() {
    if (_state == 0) {
      _t?.cancel();
      setState(() => _state = 2);
    } else if (_state == 1) {
      setState(() {
        _ms = DateTime.now().difference(_start).inMilliseconds;
        _state = 3;
      });
    }
  }

  int get _coins => _ms < 250 ? 20 : (_ms < 350 ? 15 : (_ms < 500 ? 10 : 5));

  @override
  Widget build(BuildContext context) {
    if (_state == 3) {
      return GameScaffold(title: 'Reaction ⚡', child: ResultView(big: '$_ms ms', coins: _coins));
    }
    final go = _state == 1;
    return GameScaffold(
      title: 'Reaction ⚡',
      child: _state == 2
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Too early! 😅', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: () => setState(_arm), child: const Text('Try again')),
                ],
              ),
            )
          : GestureDetector(
              onTapDown: (_) => _tap(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: go ? const Color(0xFF2ECC71) : const Color(0xFFD9344B),
                ),
                child: Text(go ? 'TAP!' : 'Wait for green…',
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// GAME 6: COLOUR CLASH
// ---------------------------------------------------------------------------
class ColorGame extends StatefulWidget {
  const ColorGame({super.key});

  @override
  State<ColorGame> createState() => _ColorGameState();
}

class _ColorGameState extends State<ColorGame> {
  static const names = ['RED', 'GREEN', 'BLUE', 'YELLOW'];
  static const cols = [0xFF4D6D, 0x2ECC71, 0x4F8CFF, 0xFFC83D];
  final _r = Random();
  int _w = 0, _c = 0, _time = 15, _score = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _roll();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_time <= 1) t.cancel();
      setState(() => _time--);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _roll() {
    _w = _r.nextInt(4);
    _c = _r.nextBool() ? _w : _r.nextInt(4);
  }

  void _ans(bool yes) {
    if (_time <= 0) return;
    setState(() {
      if (yes == (_w == _c)) _score++;
      _roll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Colour Clash 🎨',
      child: _time <= 0
          ? ResultView(big: '$_score right', coins: _score ~/ 2)
          : Column(
              children: [
                Text('⏱ $_time     ✅ $_score', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                const Text('Does the text colour match the word?', style: TextStyle(color: Colors.white54)),
                const Spacer(),
                Text(names[_w], style: TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: solid(cols[_c]))),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton(onPressed: () => _ans(true), child: const Text('✔ Match')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton(onPressed: () => _ans(false), child: const Text('✖ No')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// STUDY TAB: TO-DO LIST + FLASHCARDS
// ---------------------------------------------------------------------------
class StudyTab extends StatelessWidget {
  const StudyTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 5,
      child: Column(
        children: [
          TabBar(tabs: [Tab(text: '✅ To-Do'), Tab(text: '🃏 Cards'), Tab(text: '📖 Guides'), Tab(text: '📅 Exams'), Tab(text: '🔍 Search')]),
          Expanded(child: TabBarView(children: [TodoView(), DecksView(), GuidesView(), ExamsView(), SearchView()])),
        ],
      ),
    );
  }
}

class TodoView extends StatefulWidget {
  const TodoView({super.key});

  @override
  State<TodoView> createState() => _TodoViewState();
}

class _TodoViewState extends State<TodoView> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _add(String s) {
    if (s.trim().isEmpty) return;
    app.todos.insert(0, Todo(s.trim()));
    _c.clear();
    app.touch();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _c,
                  onSubmitted: _add,
                  decoration: InputDecoration(
                    hintText: 'Add homework / revision task…',
                    filled: true,
                    fillColor: kCard,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: () => _add(_c.text), icon: const Icon(Icons.add)),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Tick a task for +5 coins · swipe to delete',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 10),
          if (app.todos.isNotEmpty) ...[
            Text('${app.todos.where((t) => t.done).length} of ${app.todos.length} done',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: app.todos.where((t) => t.done).length / app.todos.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: solid(app.accent),
              backgroundColor: const Color(0x22FFFFFF),
            ),
            const SizedBox(height: 12),
          ],
          if (app.todos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Text('No tasks yet. Add your first one! 📝',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white38)),
            ),
          for (final t in app.todos)
            Dismissible(
              key: ObjectKey(t),
              onDismissed: (_) {
                app.todos.remove(t);
                app.touch();
              },
              background: Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(14)),
              ),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: glass(c: app.accent, r: 14, on: t.done),
                child: CheckboxListTile(
                  value: t.done,
                  onChanged: (_) => app.toggleTodo(t),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(t.text,
                      style: TextStyle(
                          decoration: t.done ? TextDecoration.lineThrough : null,
                          color: t.done ? Colors.white54 : null)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class DecksView extends StatelessWidget {
  const DecksView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          FilledButton.icon(
            onPressed: () async {
              final n = await askText(context, 'New deck', 'e.g. Biology cells');
              if (n != null && n.isNotEmpty) {
                app.decks.add(Deck(n, []));
                app.touch();
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('New deck'),
          ),
          const SizedBox(height: 6),
          const Text('Review a deck to earn 2 coins per card you know',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 10),
          for (final d in app.decks)
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DeckScreen(deck: d))),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: glass(c: app.accent),
                child: Row(
                  children: [
                    const Text('🃏', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text('${d.cards.length} cards', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class DeckScreen extends StatelessWidget {
  final Deck deck;
  const DeckScreen({super.key, required this.deck});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(deck.name),
          backgroundColor: kBg,
          actions: [
            IconButton(
              tooltip: 'Delete deck',
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                app.decks.remove(deck);
                app.touch();
                Navigator.pop(context);
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final c = await askCard(context);
            if (c != null && c.$1.isNotEmpty && c.$2.isNotEmpty) {
              deck.cards.add(c);
              app.touch();
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Card'),
        ),
        body: Column(
          children: [
            Expanded(
              child: deck.cards.isEmpty
                  ? const Center(child: Text('No cards yet. Tap + Card', style: TextStyle(color: Colors.white38)))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (int i = 0; i < deck.cards.length; i++)
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: glass(r: 14),
                            child: ListTile(
                              title: Text(deck.cards[i].$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text(deck.cards[i].$2),
                              trailing: IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  deck.cards.removeAt(i);
                                  app.touch();
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            if (deck.cards.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () async {
                      final c = await Navigator.of(context)
                          .push<int>(MaterialPageRoute(builder: (_) => ReviewScreen(deck: deck)));
                      if (c != null) app.reviewDone(deck.cards.length, c);
                    },
                    child: const Text('▶ Review deck', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ReviewScreen extends StatefulWidget {
  final Deck deck;
  const ReviewScreen({super.key, required this.deck});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final List<(String, String)> _cards = ([...widget.deck.cards]..shuffle());
  int _i = 0, _known = 0;
  bool _flip = false;

  void _next(bool knew) {
    if (knew) _known++;
    HapticFeedback.selectionClick();
    setState(() {
      _i++;
      _flip = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_i >= _cards.length) {
      return GameScaffold(title: 'Review 🃏', child: ResultView(big: '$_known / ${_cards.length}', coins: _known * 2));
    }
    final c = _cards[_i];
    return GameScaffold(
      title: 'Review 🃏',
      child: Column(
        children: [
          Text('Card ${_i + 1} of ${_cards.length}', style: const TextStyle(color: Colors.white54)),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _flip = !_flip),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: double.infinity,
              height: 200,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(colors: [tint(app.accent, _flip ? 0xFF : 0x88), solid(0x1A1030)]),
                boxShadow: [BoxShadow(color: tint(app.accent, 0x55), blurRadius: 20)],
              ),
              child: Text(_flip ? c.$2 : c.$1,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 10),
          Text(_flip ? 'Did you know it?' : 'Tap card to flip', style: const TextStyle(color: Colors.white54)),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                    onPressed: _flip ? () => _next(false) : null,
                    child: const Text('Again'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: _flip ? () => _next(true) : null,
                    child: const Text('Got it'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// STATS TAB: summary, per-subject bars, session history
// ---------------------------------------------------------------------------
class StatsTab extends StatelessWidget {
  const StatsTab({super.key});

  Widget tile(String emoji, String label, String value, double w) => Container(
        width: w,
        padding: const EdgeInsets.all(12),
        decoration: glass(c: app.accent),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ],
        ),
      );

  Widget heatmap() {
    final t = DateTime.now();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: glass(c: app.accent),
      child: Column(
        children: [
          for (int row = 0; row < 4; row++)
            Padding(
              padding: EdgeInsets.only(bottom: row == 3 ? 0 : 6),
              child: Row(
                children: [
                  for (int col = 0; col < 7; col++)
                    Expanded(
                      child: Builder(builder: (_) {
                        final d = DateTime(t.year, t.month, t.day - 27 + row * 7 + col);
                        final m = app.minutesOn(d);
                        final a = m == 0 ? 0x18 : 0x55 + (0xAA * min(m, 90) / 90).round();
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: m == 0 ? const Color(0x18FFFFFF) : tint(app.accent, a),
                          ),
                          child: Text('${d.day}',
                              style: TextStyle(fontSize: 9, color: m == 0 ? Colors.white38 : Colors.white)),
                        );
                      }),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget weekChart() {
    final data = app.weeklyMinutes;
    final mx = max(1, data.reduce(max));
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      decoration: glass(c: app.accent),
      child: SizedBox(
        height: 120,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (int i = 0; i < 7; i++)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(data[i] == 0 ? '' : '${data[i]}', style: const TextStyle(fontSize: 10, color: Colors.white70)),
                    const SizedBox(height: 4),
                    Container(
                      height: 4 + 70 * data[i] / mx,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: i == 6 ? solid(app.accent) : tint(app.accent, 0x77),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(names[DateTime(now.year, now.month, now.day - (6 - i)).weekday - 1],
                        style: TextStyle(fontSize: 11, color: i == 6 ? Colors.white : Colors.white54)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = (MediaQuery.of(context).size.width - 46) / 2;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final subs = app.bySubject.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        final maxV = subs.isEmpty ? 1 : subs.first.value;
        final hrs = app.minutes ~/ 60, mins = app.minutes % 60;
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const StatsBar(),
            const SizedBox(height: 12),
            const GoalCard(),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                tile('⏱️', 'Total focus time', '${hrs}h ${mins}m', w),
                tile('🔒', 'Sessions', '${app.sessions}', w),
                tile('🔥', 'Best combo', '${app.bestCombo}', w),
                tile('🎮', 'Games played', '${app.games}', w),
                tile('✅', 'Tasks done', '${app.todosDone}', w),
                tile('🃏', 'Cards reviewed', '${app.cardsReviewed}', w),
                tile('❓', 'Questions right', '${app.qRight}/${app.qAsked}', w),
                tile('🪙', 'Total coins earned', '${app.xp}', w),
                tile('📅', 'Current streak', '${app.streak} days', w),
                tile('🏆', 'Best streak', '${app.bestStreak} days', w),
                tile('⏳', 'Avg session', app.sessions == 0 ? '–' : '${(app.minutes / app.sessions).round()} min', w),
                tile('🎯', 'Quiz accuracy', app.qAsked == 0 ? '–' : '${(app.qRight * 100 / app.qAsked).round()}%', w),
                tile('⭐', 'Avg focus rating', app.ratings == 0 ? '–' : (app.ratingSum / app.ratings).toStringAsFixed(1), w),
                tile('📜', 'Quests done', '${app.questsDone}', w),
                tile('💡', 'Facts learned', '${app.factsLearned}', w),
                tile('🏃', 'Longest session', '${app.longest} min', w),
                tile('📆', 'Weekly goals hit', '${app.weeklyHits}', w),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Last 7 days', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            weekChart(),
            const SizedBox(height: 18),
            const Text('Last 4 weeks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            heatmap(),
            const SizedBox(height: 18),
            const Text('Time by subject', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            if (subs.isEmpty)
              const Text('Finish a session to see your breakdown 📊', style: TextStyle(color: Colors.white38)),
            for (final e in subs)
              Builder(builder: (_) {
                final sub = subjects.firstWhere((s) => s.name == e.key, orElse: () => subjects.last);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(width: 110, child: Text('${sub.emoji} ${sub.name}', style: const TextStyle(fontSize: 13))),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: e.value / maxV,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(8),
                          color: solid(sub.color),
                          backgroundColor: const Color(0x22FFFFFF),
                        ),
                      ),
                      SizedBox(
                        width: 104,
                        child: Text('${e.value}m · ${tierOf(e.value)}',
                            textAlign: TextAlign.right, style: const TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 14),
            const Text('Weekly leaderboard 🏆', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const Text('Minutes studied since Monday vs friendly rivals',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 10),
            for (int i = 0; i < app.board.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: glass(c: app.accent, r: 14, on: app.board[i].$3),
                child: Row(
                  children: [
                    SizedBox(width: 30, child: Text(i == 0 ? '🥇' : (i == 1 ? '🥈' : (i == 2 ? '🥉' : '${i + 1}')))),
                    Expanded(
                      child: Text('${app.board[i].$1}${app.board[i].$3 ? ' (you)' : ''}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    Text('${app.board[i].$2} min', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            const Text('Recent sessions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            if (app.history.isEmpty)
              const Text('No sessions yet. Go lock in! 🔒', style: TextStyle(color: Colors.white38)),
            for (final h in app.history.take(15))
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: glass(c: h.subject.color, r: 14),
                child: Row(
                  children: [
                    Text(h.subject.emoji, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${h.subject.name} · ${h.mins} min', style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(
                            h.task.isNotEmpty
                                ? h.task
                                : (h.distractions == 0 ? 'Zero distractions 🧘' : '${h.distractions} distraction(s)'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('+${h.coins} 🪙', style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(ago(h.at), style: const TextStyle(color: Colors.white38, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// REWARDS TAB: account, themes, power-ups, badges
// ---------------------------------------------------------------------------
class RewardsTab extends StatelessWidget {
  const RewardsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final w = (MediaQuery.of(context).size.width - 46) / 2;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final got = achievements.where((a) => a.ok()).length;
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const StatsBar(),
            const SizedBox(height: 12),
            const AccountCard(),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                icon: const Icon(Icons.settings, size: 18),
                label: const Text('Settings'),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Theme shop 🛍️', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            for (final item in shop)
              GestureDetector(
                onTap: () => toast(app.pick(item)),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: glass(c: item.color, on: app.accent == item.color),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 12, backgroundColor: solid(item.color)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      ),
                      Text(
                        app.accent == item.color
                            ? 'Equipped ✓'
                            : app.owned.contains(item.color)
                                ? 'Equip'
                                : '🪙 ${item.cost}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: !app.owned.contains(item.color) && app.coins >= item.cost
                              ? Colors.greenAccent
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text('Power-ups ⚡', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => toast(app.buyDouble()),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: glass(c: 0xFFC83D, on: app.doubleNext),
                child: Row(
                  children: [
                    const Text('⚡', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('2x Coins', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text('Doubles the rewards of your next session',
                              style: TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Text(app.doubleNext ? 'Active ✓' : '🪙 80', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => toast(app.buyShield()),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: glass(c: 0x22D3EE, on: app.comboShield),
                child: Row(
                  children: [
                    const Text('🛡️', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Combo Shield', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text('Protects your combo once if you get distracted or give up',
                              style: TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Text(app.comboShield ? 'Active ✓' : '🪙 60', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Chest & boosts 🎲', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            perkTile('📦', 'Mystery Chest', 'Open it for 10-110 coins. Feeling lucky?', '🪙 50', false, 0xFFC83D,
                () => toast(app.openChest())),
            perkTile('🧲', 'Coin Magnet', '+50% coins on your next 3 sessions',
                app.magnetLeft > 0 ? '${app.magnetLeft} left ✓' : '🪙 120', app.magnetLeft > 0, 0xFF4DA6,
                () => toast(app.buyMagnet())),
            const SizedBox(height: 8),
            const Text('Titles 🎖️', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            for (final t in titles.entries)
              perkTile(
                  '🎖️',
                  t.key,
                  t.value == 0 ? 'Starter title' : 'Show it off on your profile',
                  app.activeTitle == t.key ? 'Equipped ✓' : (app.ownedTitles.contains(t.key) ? 'Equip' : '🪙 ${t.value}'),
                  app.activeTitle == t.key,
                  0xB26BFF,
                  () => toast(app.pickTitle(t.key))),
            const SizedBox(height: 8),
            const Text('Avatar shop 🎭', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final a in premiumAvatars)
                  GestureDetector(
                    onTap: () => toast(app.pickAvatar(a)),
                    child: Container(
                      width: 74,
                      padding: const EdgeInsets.all(10),
                      decoration: glass(c: app.accent, r: 14, on: app.avatar == a),
                      child: Column(
                        children: [
                          Text(a, style: const TextStyle(fontSize: 28)),
                          const SizedBox(height: 4),
                          Text(
                            app.ownedAvatars.contains(a) ? (app.avatar == a ? 'Equipped' : 'Equip') : '🪙 40',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Badges 🏅  $got/${achievements.length}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final a in achievements)
                  Container(
                    width: w,
                    padding: const EdgeInsets.all(12),
                    decoration: glass(c: app.accent, on: a.ok()),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.ok() ? a.emoji : '🔒', style: const TextStyle(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text(a.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        Text(a.desc, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}


// ---------------------------------------------------------------------------
// EXTRA FEATURES: helpers, daily hub, exams, break timer, settings, new games
// ---------------------------------------------------------------------------
Widget perkTile(String emoji, String title, String sub, String trailing, bool on, int color, VoidCallback onTap) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: glass(c: color, on: on),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            Text(trailing, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );

Future<int?> askRating(BuildContext c) => showDialog<int>(
      context: c,
      builder: (ctx) => AlertDialog(
        title: const Text('How focused were you?'),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 1; i <= 5; i++)
              IconButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.pop(ctx, i),
                icon: Text('$i⭐', style: const TextStyle(fontSize: 15)),
              ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Skip'))],
      ),
    );

Future<void> runDailyChallenge(BuildContext context) async {
  if (app.challengeDone) {
    toast('Come back tomorrow for a new challenge 🏁');
    return;
  }
  final pool = subjects.where((s) => s.name != 'Other').toList()..shuffle();
  final seen = <String, Set<int>>{};
  int right = 0;
  for (int i = 0; i < 5; i++) {
    if (!context.mounted) return;
    final s = pool[i];
    final q = pickQ(s.name, seen.putIfAbsent(s.name, () => <int>{}));
    final r = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => QuizDialog(
        subject: s,
        q: q,
        reward: false,
        note: 'Daily challenge ${i + 1}/5 · $right right so far',
      ),
    );
    if (r == true) right++;
  }
  app.finishChallenge(right);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Challenge complete! 🏁'),
      content: Text('You got $right / 5 right.${right == 5 ? '\nPerfect score bonus! 🌟' : ''}'),
      actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Nice'))],
    ),
  );
}

class DailyHub extends StatelessWidget {
  const DailyHub({super.key});

  Widget _div() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Divider(height: 1, color: Color(0x22FFFFFF)),
      );

  Widget _quest(int i, (String, int, int, int) q) {
    final claimed = app.questClaimed[i];
    final ready = q.$2 >= q.$3;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Text(claimed ? '✅' : (ready ? '🎉' : '⬜')),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(q.$1,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        decoration: claimed ? TextDecoration.lineThrough : null)),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: (q.$2 / q.$3).clamp(0.0, 1.0).toDouble(),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                  color: solid(app.accent),
                  backgroundColor: const Color(0x22FFFFFF),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: ready && !claimed ? () => toast(app.claimQuest(i)) : null,
            child: Text(claimed ? 'Done' : (ready ? 'Claim +${q.$4}' : '${min(q.$2, q.$3)}/${q.$3}')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final qs = app.quests;
        final wk = app.weekMinutes, wg = app.weeklyGoal;
        final up = app.exams.where((e) => e.daysLeft >= 0).toList();
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: glass(c: app.accent),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Daily hub 🎁', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Login bonus', style: TextStyle(fontWeight: FontWeight.w800)),
                        Text('Login streak: ${app.loginStreak} day(s) · bigger bonus each day',
                            style: const TextStyle(color: Colors.white54, fontSize: 11)),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: app.canClaimLogin ? () => toast(app.claimLogin()) : null,
                    child: Text(app.canClaimLogin ? 'Claim +${app.nextLoginBonus}' : 'Claimed ✓'),
                  ),
                ],
              ),
              _div(),
              const Text('Daily quests', style: TextStyle(fontWeight: FontWeight.w800)),
              for (int i = 0; i < qs.length; i++) _quest(i, qs[i]),
              _div(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Weekly goal: $wk / $wg min', style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: (wk / wg).clamp(0.0, 1.0).toDouble(),
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(6),
                          color: solid(app.accent),
                          backgroundColor: const Color(0x22FFFFFF),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: wk >= wg && !app.weeklyClaimed ? () => toast(app.claimWeekly()) : null,
                    child: Text(app.weeklyClaimed ? 'Claimed ✓' : 'Claim +60'),
                  ),
                ],
              ),
              _div(),
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily challenge 🏁', style: TextStyle(fontWeight: FontWeight.w800)),
                        Text('5 mixed questions · +4 per right, +15 for a perfect score',
                            style: TextStyle(color: Colors.white54, fontSize: 11)),
                      ],
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: () => runDailyChallenge(context),
                    child: Text(app.challengeDone ? 'Done ✓' : 'Start'),
                  ),
                ],
              ),
              if (up.isNotEmpty) ...[
                _div(),
                Text('📅 Next exam: ${up.first.name} in ${up.first.daysLeft} day(s)',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class ExamsView extends StatelessWidget {
  const ExamsView({super.key});

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _add(BuildContext context) async {
    final n = await askText(context, 'New exam or deadline', 'e.g. Biology mock');
    if (n == null || n.isEmpty) return;
    if (!context.mounted) return;
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 14)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (d != null) app.addExam(n, d);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          FilledButton.icon(
            onPressed: () => _add(context),
            icon: const Icon(Icons.add),
            label: const Text('Add exam or deadline'),
          ),
          const SizedBox(height: 6),
          const Text('Track how many days you have left to prepare',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 10),
          if (app.exams.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Text('No exams yet. Add one to start the countdown 📅',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white38)),
            ),
          for (final e in app.exams)
            Builder(builder: (_) {
              final d = e.daysLeft;
              final col = d < 0 ? 0x8D99AE : (d <= 3 ? 0xFF4D6D : (d <= 14 ? 0xFFC83D : 0x2ECC71));
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: glass(c: col, r: 14),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Text(d < 0 ? '✔' : '$d', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: solid(col))),
                        Text(d < 0 ? 'past' : (d == 1 ? 'day' : 'days'),
                            style: const TextStyle(color: Colors.white54, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(_date(e.date), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(onPressed: () => app.removeExam(e), icon: const Icon(Icons.close, size: 18)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class BreakScreen extends StatefulWidget {
  const BreakScreen({super.key});

  @override
  State<BreakScreen> createState() => _BreakScreenState();
}

class _BreakScreenState extends State<BreakScreen> {
  static const tips = [
    'Drink some water 💧',
    'Stand up and stretch 🧘',
    'Look at something far away for 20 seconds 👀',
    'Take 5 slow, deep breaths 🌬️',
    'Walk around for a minute 🚶',
    'Do not pick up your phone, rest your brain 🧠',
  ];
  int _left = 300;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        if (mounted) Navigator.of(context).pop();
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Break ☕',
      child: Column(
        children: [
          const Spacer(),
          const Text('Rest your brain', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          Text(fmt(_left), style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          Text(tips[((300 - _left) ~/ 50) % tips.length],
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16)),
          const Spacer(),
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('End break')),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Settings ⚙️'), backgroundColor: kBg),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            SwitchListTile(
              title: const Text('🔒 Strict mode', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('+20% coins, but giving up costs 10 coins'),
              value: app.strict,
              onChanged: (v) {
                app.strict = v;
                app.touch();
              },
            ),
            SwitchListTile(
              title: const Text('☕ Break prompts', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Offer a 5 minute break after each session'),
              value: app.breakPrompt,
              onChanged: (v) {
                app.breakPrompt = v;
                app.touch();
              },
            ),
            const SizedBox(height: 8),
            const Text('  Weekly goal', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final g in [150, 300, 500, 700])
                  ChoiceChip(
                    label: Text('$g min'),
                    selected: app.weeklyGoal == g,
                    onSelected: (_) {
                      app.weeklyGoal = g;
                      app.touch();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 18),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy my stats'),
              subtitle: const Text('Copies a summary you can paste to friends'),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: app.summary));
                toast('Stats copied 📋');
              },
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt, color: Colors.redAccent),
              title: const Text('Reset all progress', style: TextStyle(color: Colors.redAccent)),
              subtitle: const Text('Clears coins, sessions, badges and exams'),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Reset everything?'),
                    content: const Text('This cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Reset', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  ),
                );
                if (ok == true) app.resetAll();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ----- Game 7: Word Scramble -----
const _scrambleWords = <(String, String)>[
  ('PHOTOSYNTHESIS', 'How plants make food'),
  ('MITOCHONDRIA', 'Powerhouse of the cell'),
  ('ALGORITHM', 'Step-by-step instructions'),
  ('ECONOMICS', 'Study of scarcity and choices'),
  ('PYTHAGORAS', 'Famous triangle theorem'),
  ('METAPHOR', 'A figure of speech'),
  ('EVAPORATION', 'Liquid turning to gas'),
  ('ELECTRON', 'Negative particle'),
  ('GEOGRAPHY', 'Study of the Earth'),
  ('HYPOTHESIS', 'A testable prediction'),
  ('BINARY', 'Base 2'),
  ('RENAISSANCE', 'Rebirth of art and learning'),
  ('PERSPECTIVE', 'Gives drawings depth'),
  ('VOCABULARY', 'Words you know'),
  ('CHROMOSOME', 'Carries genes'),
];

class ScrambleGame extends StatefulWidget {
  const ScrambleGame({super.key});

  @override
  State<ScrambleGame> createState() => _ScrambleGameState();
}

class _ScrambleGameState extends State<ScrambleGame> {
  final _r = Random();
  late final List<(String, String)> _qs = ([..._scrambleWords]..shuffle(_r)).take(5).toList();
  final _ctl = TextEditingController();
  int _i = 0, _score = 0;
  String _mix = '';
  String? _fb;

  @override
  void initState() {
    super.initState();
    _mix = _scramble(_qs[0].$1);
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  String _scramble(String w) {
    final l = w.split('');
    var out = w;
    for (int n = 0; n < 10 && out == w; n++) {
      l.shuffle(_r);
      out = l.join();
    }
    return out;
  }

  void _submit() {
    if (_fb != null) return;
    final guess = _ctl.text.trim().toUpperCase();
    if (guess.isEmpty) return;
    final ok = guess == _qs[_i].$1;
    if (ok) _score++;
    HapticFeedback.selectionClick();
    setState(() => _fb = ok ? '✅ Correct!' : '❌ It was ${_qs[_i].$1}');
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      setState(() {
        _i++;
        _ctl.clear();
        _fb = null;
        if (_i < 5) {
          _mix = _scramble(_qs[_i].$1);
        } else if (_score >= 3) {
          app.scrambleWins++;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_i >= 5) {
      return GameScaffold(title: 'Word Scramble 🔤', child: ResultView(big: '$_score / 5', coins: _score * 5));
    }
    return GameScaffold(
      title: 'Word Scramble 🔤',
      child: ListView(
        children: [
          Text('Word ${_i + 1} of 5', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 28),
          Text('Hint: ${_qs[_i].$2}',
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 15)),
          const SizedBox(height: 18),
          Text(_mix.split('').join(' '),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 22),
          TextField(
            controller: _ctl,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Type the word',
              filled: true,
              fillColor: kCard,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          if (_fb != null)
            Text(_fb!, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 10),
          FilledButton(onPressed: _submit, child: const Text('Check')),
        ],
      ),
    );
  }
}

// ----- Game 8: Number Sequence -----
class SequenceGame extends StatefulWidget {
  const SequenceGame({super.key});

  @override
  State<SequenceGame> createState() => _SequenceGameState();
}

class _SequenceGameState extends State<SequenceGame> {
  final _r = Random();
  int _q = 0, _score = 0, _ans = 0;
  List<int> _seq = [], _opts = [];

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    final t = _r.nextInt(4);
    final List<int> s;
    if (t == 0) {
      final a = _r.nextInt(10) + 1, d = _r.nextInt(7) + 2;
      s = [for (int i = 0; i < 5; i++) a + d * i];
    } else if (t == 1) {
      final a = _r.nextInt(3) + 1, k = _r.nextBool() ? 2 : 3;
      s = [for (int i = 0; i < 5; i++) a * pow(k, i).toInt()];
    } else if (t == 2) {
      final n = _r.nextInt(6) + 1;
      s = [for (int i = 0; i < 5; i++) (n + i) * (n + i)];
    } else {
      s = [_r.nextInt(4) + 1, _r.nextInt(4) + 2];
      while (s.length < 5) {
        s.add(s[s.length - 1] + s[s.length - 2]);
      }
    }
    _seq = s.sublist(0, 4);
    _ans = s[4];
    final o = <int>{_ans};
    while (o.length < 4) {
      final v = _ans + _r.nextInt(13) - 6;
      if (v > 0) o.add(v);
    }
    _opts = o.toList()..shuffle(_r);
  }

  void _pick(int v) {
    if (v == _ans) {
      _score++;
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.vibrate();
    }
    setState(() {
      _q++;
      if (_q < 5) {
        _next();
      } else if (_score >= 3) {
        app.seqWins++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Number Sequence 🔢',
      child: _q >= 5
          ? ResultView(big: '$_score / 5', coins: _score * 4)
          : Column(
              children: [
                Text('Puzzle ${_q + 1} of 5', style: const TextStyle(color: Colors.white54)),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: _q / 5, minHeight: 6, borderRadius: BorderRadius.circular(6)),
                const Spacer(),
                Text('${_seq.join(',  ')},  ?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                const Text('What comes next?', style: TextStyle(color: Colors.white54)),
                const Spacer(),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final o in _opts)
                      SizedBox(
                        width: 84,
                        height: 44,
                        child: FilledButton(
                          style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: () => _pick(o),
                          child: Text('$o', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
    );
  }
}

// ----- Game 9: True or False sprint -----
const _tfBank = <(String, bool)>[
  ('The Sun is a star', true),
  ('Humans have three lungs', false),
  ('Water boils at 100°C at sea level', true),
  ('A triangle has four sides', false),
  ('Paris is the capital of Spain', false),
  ('Sound travels faster than light', false),
  ('7 × 6 = 42', true),
  ('DNA stands for deoxyribonucleic acid', true),
  ('The Pacific is the largest ocean', true),
  ('Mars is closer to the Sun than Earth', false),
  ('Shakespeare wrote Hamlet', true),
  ('Binary uses the digits 0 to 9', false),
  ('Oxygen has atomic number 8', true),
  ('A hexagon has six sides', true),
  ('Plants absorb oxygen for photosynthesis', false),
  ('The Berlin Wall fell in 1989', true),
  ('One kilometre is 1000 metres', true),
  ('Gold has the chemical symbol Ag', false),
  ('The heart has four chambers', true),
  ('"Gracias" means please in Spanish', false),
  ('15 is a prime number', false),
  ('The Nile flows through Egypt', true),
  ('Sharks are mammals', false),
  ('Bats are mammals', true),
];

class TrueFalseGame extends StatefulWidget {
  const TrueFalseGame({super.key});

  @override
  State<TrueFalseGame> createState() => _TrueFalseGameState();
}

class _TrueFalseGameState extends State<TrueFalseGame> {
  late final List<(String, bool)> _qs = [..._tfBank]..shuffle();
  int _i = 0, _time = 20, _right = 0, _wrong = 0;
  Timer? _t;

  int get _score => max(0, _right - _wrong);

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_time <= 1) {
        t.cancel();
        app.tfBest = max(app.tfBest, _score);
      }
      setState(() => _time--);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _ans(bool v) {
    if (_time <= 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (_qs[_i % _qs.length].$2 == v) {
        _right++;
      } else {
        _wrong++;
      }
      _i++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'True or False ⚖️',
      child: _time <= 0
          ? ResultView(big: '$_score points', coins: min(30, _score * 2))
          : Column(
              children: [
                Text('⏱ $_time     ✅ $_right     ❌ $_wrong',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('Right +1 · wrong -1', style: TextStyle(color: Colors.white54, fontSize: 12)),
                const Spacer(),
                Text(_qs[_i % _qs.length].$1,
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: Colors.green),
                          onPressed: () => _ans(true),
                          child: const Text('✔ True'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                          onPressed: () => _ans(false),
                          child: const Text('✖ False'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

// ----- Game 10 (NEW): Subject Blitz, mixed questions from every subject -----
class BlitzGame extends StatefulWidget {
  const BlitzGame({super.key});

  @override
  State<BlitzGame> createState() => _BlitzGameState();
}

class _BlitzGameState extends State<BlitzGame> {
  static const total = 8;
  final _r = Random();
  final _seen = <String, Set<int>>{};
  late Subject _s;
  late Q _q;
  late List<String> _opts;
  int _i = 0, _score = 0, _picked = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final pool = subjects.where((x) => x.name != 'Other').toList();
    _s = pool[_r.nextInt(pool.length)];
    _q = pickQ(_s.name, _seen.putIfAbsent(_s.name, () => <int>{}));
    _opts = [_q.$2, ..._q.$3]..shuffle(_r);
    _picked = -1;
  }

  Future<void> _pick(int k) async {
    if (_picked != -1) return;
    HapticFeedback.selectionClick();
    setState(() {
      _picked = k;
      if (_opts[k] == _q.$2) _score++;
    });
    await Future.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    setState(() {
      _i++;
      if (_i < total) _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_i >= total) {
      return GameScaffold(
        title: 'Subject Blitz 🚀',
        child: ResultView(big: '$_score / $total', coins: _score * 3 + (_score == total ? 10 : 0)),
      );
    }
    return GameScaffold(
      title: 'Subject Blitz 🚀',
      child: Column(
        children: [
          Text('Question ${_i + 1} of $total', style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
              value: _i / total, minHeight: 6, borderRadius: BorderRadius.circular(6), color: solid(_s.color)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: glass(c: _s.color, r: 20, on: true),
            child: Text('${_s.emoji} ${_s.name}', style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          const Spacer(),
          Text(_q.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const Spacer(),
          for (int k = 0; k < _opts.length; k++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _picked == -1
                        ? null
                        : (_opts[k] == _q.$2
                            ? Colors.green
                            : (k == _picked ? Colors.redAccent : const Color(0x33FFFFFF))),
                  ),
                  onPressed: () => _pick(k),
                  child: Text(_opts[k], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}


// ---------------------------------------------------------------------------
// SEARCH: find any topic across guides, facts, quiz questions and your cards
// ---------------------------------------------------------------------------
class SearchHit {
  final String kind, title, body, subject, emoji;
  final int color;
  const SearchHit(this.kind, this.title, this.body, this.subject, this.emoji, this.color);
}

List<SearchHit> buildCorpus() {
  final out = <SearchHit>[];
  for (final s in subjects) {
    for (final g in <(String, String)>[...?guides[s.name], ...?guidesExtra[s.name]]) {
      out.add(SearchHit('Guide', g.$1, g.$2, s.name, s.emoji, s.color));
    }
    for (final f in subjectFacts[s.name] ?? const <(String, String)>[]) {
      out.add(SearchHit('Fact', f.$1, f.$2, s.name, s.emoji, s.color));
    }
    for (final q in <Q>[...?qbank[s.name], ...?qbankExtra[s.name]]) {
      out.add(SearchHit('Question', q.$1, q.$2, s.name, s.emoji, s.color));
    }
  }
  for (final d in app.decks) {
    for (final c in d.cards) {
      out.add(SearchHit('Card', c.$1, c.$2, 'My cards', '🃏', app.accent));
    }
  }
  return out;
}

class SearchScreen extends StatelessWidget {
  final String? subject;
  const SearchScreen({super.key, this.subject});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Search 🔍'), backgroundColor: kBg),
        body: SearchView(initialSubject: subject),
      );
}

class SearchView extends StatefulWidget {
  final String? initialSubject;
  const SearchView({super.key, this.initialSubject});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _c = TextEditingController();
  late String? _sub = widget.initialSubject;
  final _open = <String>{};

  static const _ideas = ['photosynthesis', 'pythagoras', 'dna', 'inflation', 'binary', 'metaphor', 'ser vs estar', 'precedent'];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  List<SearchHit> _results(List<SearchHit> all) {
    final toks = _c.text.toLowerCase().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final pool = _sub == null ? all : all.where((h) => h.subject == _sub).toList();
    if (toks.isEmpty) return pool.where((h) => h.kind != 'Question').toList(); // browse topics
    final scored = <(int, SearchHit)>[];
    for (final h in pool) {
      final t = h.title.toLowerCase(), b = h.body.toLowerCase(), sj = h.subject.toLowerCase();
      int score = 0;
      bool ok = true;
      for (final k in toks) {
        if (t.contains(k)) {
          score += 3;
        } else if (b.contains(k) || sj.contains(k)) {
          score += 1;
        } else {
          ok = false;
          break;
        }
      }
      if (ok) scored.add((score, h));
    }
    scored.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final e in scored.take(50)) e.$2];
  }

  Widget _card(SearchHit h) {
    final key = '${h.kind}|${h.title}';
    final isQ = h.kind == 'Question';
    final open = _open.contains(key);
    return GestureDetector(
      onTap: isQ ? () => setState(() => open ? _open.remove(key) : _open.add(key)) : null,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: glass(c: h.color, r: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('${h.emoji} ${h.subject}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: tint(h.color, 0x44), borderRadius: BorderRadius.circular(10)),
                  child: Text(h.kind, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(h.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 3),
            Text(
              isQ ? (open ? '✅ ${h.body}' : 'Tap to reveal the answer') : h.body,
              style: TextStyle(color: isQ && !open ? Colors.white38 : Colors.white70, height: 1.35),
            ),
            if (h.kind == 'Fact' || h.kind == 'Guide')
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => app.saveFact(h.title, h.body),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: const Text('Save to cards'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final res = _results(buildCorpus());
    final browsing = _c.text.trim().isEmpty;
    final chips = <String?>[null, ...subjects.map((e) => e.name), 'My cards'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _c,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _c.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_c.clear),
                    ),
              hintText: 'Search a topic, e.g. "enzymes"',
              filled: true,
              fillColor: kCard,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final n in chips)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(n == null
                          ? '🌐 All'
                          : n == 'My cards'
                              ? '🃏 My cards'
                              : '${subjects.firstWhere((x) => x.name == n).emoji} $n'),
                      selected: _sub == n,
                      onSelected: (_) => setState(() => _sub = n),
                    ),
                  ),
              ],
            ),
          ),
          if (browsing)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final i in _ideas)
                    ActionChip(
                      label: Text(i, style: const TextStyle(fontSize: 12)),
                      onPressed: () => setState(() => _c.text = i),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              browsing
                  ? 'Browsing ${_sub ?? 'all subjects'} · ${res.length} topics'
                  : '${res.length} result${res.length == 1 ? '' : 's'}',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          Expanded(
            child: res.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text('No matches. Try a shorter keyword like "cell" or switch to 🌐 All.',
                          textAlign: TextAlign.center, style: TextStyle(color: Colors.white38)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: res.length,
                    itemBuilder: (_, i) => _card(res[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
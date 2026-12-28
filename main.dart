import 'package:flutter/material.dart';

void main() => runApp(const MedAceApp());

const bg = Color(0xFFF1F1F7);
const panel = Color(0xFFFFF3E2);
const panel2 = Color(0xFFFEC674);
const accent = Color(0xFFFBAB57);
const muted = Color(0xFF77736E);

class MedAceApp extends StatelessWidget {
  const MedAceApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PersonalOm',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.light(
          primary: accent, secondary: Color(0xFFFEC674), surface: panel,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [
    HomePage(), LearnPage(), PracticePage(), PlannerPage(), ProfilePage(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFFFFF3E2),
        indicatorColor: accent.withOpacity(.16),
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'Learn'),
          NavigationDestination(icon: Icon(Icons.quiz_rounded), label: 'Practice'),
          NavigationDestination(icon: Icon(Icons.calendar_month_rounded), label: 'Planner'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}


class DailyStatusBar extends StatelessWidget {
  const DailyStatusBar({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
    child: const Row(children: [
      Expanded(child: _DailyMetric(value: '0/3', label: 'Questions solved', icon: Icons.quiz_rounded)),
      Expanded(child: _DailyMetric(value: '0', label: 'Concepts learned', icon: Icons.lightbulb_rounded)),
      Expanded(child: _DailyMetric(value: '0%', label: 'Accuracy', icon: Icons.track_changes_rounded)),
    ]),
  );
}
class _DailyMetric extends StatelessWidget {
  final String value, label; final IconData icon;
  const _DailyMetric({required this.value, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: accent, size: 17), const SizedBox(height: 5),
    Text(value, style: const TextStyle(color: Color(0xFF222222), fontWeight: FontWeight.w900, fontSize: 16)),
    Text(label, style: const TextStyle(color: muted, fontSize: 9)),
  ]);
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
      Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: accent.withOpacity(.14), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.local_hospital_rounded, color: accent)),
        const SizedBox(width: 12),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('PERSONALOM', style: TextStyle(letterSpacing: 2.2, fontWeight: FontWeight.w900, fontSize: 17)),
          Text('Your medical study space', style: TextStyle(color: muted, fontSize: 11)),
        ]),
        const Spacer(), GestureDetector(
          onTap: () => openFeature(context, 'Notifications'),
          child: const CircleAvatar(backgroundColor: panel2, child: Icon(Icons.notifications_none_rounded)),
        ),
      ]),
      const SizedBox(height: 26),
      const Text('Good evening, Om 👋', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      const Text('Small steps. Strong concepts. Better ranks.', style: TextStyle(color: muted)),
      const SizedBox(height: 14),
      const DailyStatusBar(),
      const SizedBox(height: 16),
      GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyTargetPage())),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(19)),
          child: Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.today_rounded, color: Color(0xFF222222))),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DAILY TARGET', style: TextStyle(color: Color(0xFFFEC674), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
              SizedBox(height: 4), Text('3 questions • Learn a concept', style: TextStyle(color: Color(0xFFFFF3E2), fontWeight: FontWeight.bold, fontSize: 15)),
              Text('Answer, understand, and revise every day.', style: TextStyle(color: Colors.white70, fontSize: 11)),
            ])),
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFFEC674), size: 16),
          ]),
        ),
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(colors: [Color(0xFFFEC674), Color(0xFFFBAB57)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          border: Border.all(color: accent.withOpacity(.18)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.local_fire_department_rounded, color: accent), SizedBox(width: 7), Text('TODAY’S MOMENTUM', style: TextStyle(letterSpacing: 1.2, fontSize: 11, fontWeight: FontWeight.bold, color: accent))]),
          const SizedBox(height: 12),
          const Text('Keep your streak alive.', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          const Text('You have a fresh study day ahead.', style: TextStyle(color: Color(0xFF4A4038))),
          const SizedBox(height: 17),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: const LinearProgressIndicator(value: .35, minHeight: 7, backgroundColor: Color(0xFFFFDDAA), valueColor: AlwaysStoppedAnimation(accent))),
          const SizedBox(height: 8),
          const Text('1.5 / 4 hours planned', style: TextStyle(fontSize: 11, color: Color(0xFF4A4038))),
        ]),
      ),
      const SizedBox(height: 24),
      const SectionTitle('Quick access', action: 'VIEW ALL'),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.55,
        children: const [
          QuickTile(icon: Icons.quiz_rounded, title: 'Daily MCQs', subtitle: 'Test your recall', color: Color(0xFF62E6C5)),
          QuickTile(icon: Icons.style_rounded, title: 'Flashcards', subtitle: 'Revise actively', color: Color(0xFF9C8BFF)),
          QuickTile(icon: Icons.bookmark_rounded, title: 'Saved notes', subtitle: 'Your library', color: Color(0xFFFFC36A)),
          QuickTile(icon: Icons.auto_awesome_rounded, title: 'AI tutor', subtitle: 'Ask a concept', color: Color(0xFF6CB8FF)),
        ],
      ),
      const SizedBox(height: 24),
      const SectionTitle('Continue learning', action: 'MY SUBJECTS'),
      const SizedBox(height: 12),
      const SubjectTile(name: 'Medicine', detail: 'Cardiology · 18 topics', progress: .72, icon: Icons.favorite_rounded),
      const SubjectTile(name: 'Pathology', detail: 'General pathology · 12 topics', progress: .46, icon: Icons.biotech_rounded),
      const SubjectTile(name: 'Pharmacology', detail: 'Autonomic drugs · 8 topics', progress: .28, icon: Icons.medication_rounded),
    ]);
  }
}

const Map<String, List<List<String>>> flashData = {
 "General Medicine": [["Drug of choice in anaphylaxis","IM adrenaline"],["Test of choice to confirm H. pylori eradication","Urea breath test (or stool antigen)"],["Triad of normal pressure hydrocephalus","Gait disturbance, dementia, urinary incontinence"]],
 "General Surgery": [["Commonest cause of small bowel obstruction in adults","Postoperative adhesions"],["Parkland formula (first 24 h)","4 mL x kg x %TBSA, half in first 8 h from burn"],["Charcot triad","Fever, jaundice, right upper quadrant pain"]],
 "Obstetrics & Gynaecology": [["Drug of choice for eclamptic seizures","Magnesium sulfate"],["Antidote for magnesium toxicity","Calcium gluconate"],["Commonest cause of primary PPH","Uterine atony"]],
 "Pediatrics": [["Social smile appears at","About 2 months"],["Commonest cause of bronchiolitis","Respiratory syncytial virus"],["Birth weight triples by","1 year"]],
 "Orthopedics": [["Nerve injured in mid-shaft humerus fracture","Radial nerve"],["Commonest carpal bone fractured","Scaphoid"],["Earliest sign of compartment syndrome","Pain out of proportion, worse on passive stretch"]],
 "Ophthalmology": [["Cherry red spot with sudden painless vision loss","Central retinal artery occlusion"],["Commonest cause of reversible blindness","Cataract"],["Dendritic corneal ulcer","Herpes simplex keratitis"]],
 "ENT": [["Rinne negative on the right means","Conductive loss on right (or severe sensorineural false negative)"],["Commonest site of epistaxis","Little area (Kiesselbach plexus)"],["Triad of Meniere disease","Vertigo, tinnitus, fluctuating hearing loss"]],
 "Dermatology": [["Auspitz sign","Psoriasis"],["Nikolsky sign positive","Pemphigus vulgaris"],["Drug of choice for scabies","Permethrin 5% cream"]],
 "Psychiatry": [["First-line drug class for OCD","SSRIs"],["Drug for treatment-resistant schizophrenia","Clozapine"],["Antidote for benzodiazepine overdose","Flumazenil (use cautiously: seizure risk)"]],
 "Anesthesiology": [["Drug for malignant hyperthermia","Dantrolene"],["Mallampati class I shows","Soft palate, fauces, uvula, pillars"],["Induction agent that raises blood pressure","Ketamine"]],
 "Radiology": [["Investigation of choice in acute head injury","Non-contrast CT"],["Investigation of choice for gallstones","Ultrasound"],["Coffee bean sign","Sigmoid volvulus"]],
};
const Map<String, List<List<String>>> mcqData = {
 "General Medicine": [["A patient on spironolactone has tall T waves and wide QRS. First drug?","IV calcium gluconate","Oral binder","IV furosemide","Salbutamol","Calcium protects the myocardium first; it does not lower potassium."],["A diabetic has ketoacidosis with K+ 2.9 mmol/L. Next step?","Fluids and potassium before insulin","Insulin bolus","Bicarbonate","Phosphate only","Insulin drives K+ into cells; hold it until K+ is at least 3.3."]],
 "General Surgery": [["Trauma: absent breath sounds, tracheal shift, hypotension. Next step?","Immediate needle or finger decompression","Chest X-ray","CT chest","Pericardiocentesis","Tension pneumothorax is a clinical diagnosis."],["Commonest type of thyroid cancer?","Papillary","Follicular","Medullary","Anaplastic","Papillary carcinoma is commonest and has a good prognosis."]],
 "Obstetrics & Gynaecology": [["After delivery the uterus is soft and bleeding is heavy. First-line management?","Uterine massage and oxytocin","Hysterectomy","Internal iliac ligation","Observation","Atony is treated first with massage and uterotonics."],["Commonest site of ectopic pregnancy?","Ampulla of fallopian tube","Isthmus","Ovary","Cervix","Most tubal ectopics are ampullary."]],
 "Pediatrics": [["Newborn not breathing after drying and stimulation. Next step?","Positive pressure ventilation","Chest compressions","IV adrenaline","Free-flow oxygen only","Effective ventilation is the key step in neonatal resuscitation."],["A 9-month-old has currant jelly stool and a sausage-shaped mass. Diagnosis?","Intussusception","Hirschsprung disease","Pyloric stenosis","Meckel diverticulitis","Classic presentation; ultrasound shows a target sign."]],
 "Orthopedics": [["Fall on outstretched hand with tenderness in the anatomical snuffbox. Likely fracture?","Scaphoid","Lunate","Triquetrum","Hamate","Immobilise even if the first X-ray is normal."],["An elderly patient has a short, externally rotated leg after a fall. Likely?","Fracture neck of femur or intertrochanteric","Posterior hip dislocation","Patellar fracture","Ankle sprain","Posterior dislocation gives internal rotation."]],
 "Ophthalmology": [["Painful red eye, halos, mid-dilated fixed pupil. Diagnosis?","Acute angle closure glaucoma","Anterior uveitis","Conjunctivitis","Retinal detachment","Lower the intraocular pressure urgently."],["Flashes, floaters and a curtain across vision suggest?","Retinal detachment","Cataract","Keratoconus","Glaucoma","Needs urgent ophthalmic review."]],
 "ENT": [["Weber lateralises to the left, Rinne negative on the left. Loss is?","Left conductive","Left sensorineural","Right conductive","Normal","Weber goes to the side with conductive loss."],["Brief vertigo on turning in bed; diagnostic test?","Dix-Hallpike","Caloric test","Romberg","Tympanometry","It diagnoses posterior canal BPPV."]],
 "Dermatology": [["Tense subepidermal blisters in an elderly patient suggest?","Bullous pemphigoid","Pemphigus vulgaris","Impetigo","Psoriasis","Pemphigus blisters are flaccid and intraepidermal."],["Hypopigmented anaesthetic patch with a thickened nerve suggests?","Leprosy","Vitiligo","Tinea versicolor","Pityriasis alba","Sensory loss is the clue."]],
 "Psychiatry": [["Confused alcoholic with ataxia and ophthalmoplegia. Give first?","Thiamine","Glucose alone","Haloperidol","Naltrexone","Wernicke encephalopathy: thiamine before or with glucose."],["Important blood monitoring with clozapine?","Absolute neutrophil count","Platelets only","Serum sodium only","Prothrombin time","Risk of agranulocytosis."]],
 "Anesthesiology": [["Most reliable confirmation of tracheal intubation?","Sustained waveform capnography","Chest rise","Breath sounds","Tube misting","Persistent ETCO2 trace confirms tracheal placement."],["Which relaxant can cause hyperkalemia in burns?","Succinylcholine","Rocuronium","Atracurium","Vecuronium","Upregulated receptors release excess potassium."]],
 "Radiology": [["Biconvex hyperdensity on head CT indicates?","Extradural haematoma","Subdural haematoma","Subarachnoid haemorrhage","Infarct","Subdural bleeds are crescentic."],["Best test for early acute ischaemic stroke?","Diffusion-weighted MRI","Plain skull X-ray","Ultrasound","PET","DWI shows restriction within minutes."]],
};

class Verdict extends StatelessWidget {
  final bool right;
  final String answer;
  const Verdict({required this.right, required this.answer, super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(right ? 'CORRECT: $answer' : 'WRONG. Correct answer: $answer',
      style: TextStyle(color: right ? Colors.green.shade800 : Colors.red.shade800, fontWeight: FontWeight.w900, fontSize: 16)),
  );
}

class PickPage extends StatelessWidget {
  final bool flash;
  const PickPage({required this.flash, super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(flash ? 'Flashcards' : 'PYQ-style MCQs')),
    body: ListView(children: [
      for (final n in flashData.keys)
        ListTile(title: Text(n), trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudyPage(subject: n, flash: flash)))),
    ]),
  );
}

class StudyPage extends StatefulWidget {
  final String subject;
  final bool flash;
  const StudyPage({required this.subject, required this.flash, super.key});
  @override
  State<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends State<StudyPage> {
  int i = 0;
  String? picked;
  bool shown = false;
  List<String> options = [];

  List<List<String>> get items => (widget.flash ? flashData : mcqData)[widget.subject]!;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    picked = null;
    shown = false;
    if (!widget.flash) options = items[i].sublist(1, 5)..shuffle();
  }

  @override
  Widget build(BuildContext context) {
    final item = items[i];
    return Scaffold(
      appBar: AppBar(title: Text(widget.subject)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('${i + 1} / ${items.length}'),
        const SizedBox(height: 12),
        Text(item[0], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (widget.flash)
          shown ? InfoPanel(title: 'Answer', body: item[1])
                : FilledButton(onPressed: () => setState(() => shown = true), child: const Text('Show answer'))
        else ...[
          for (final o in options)
            Card(
              color: picked == null ? panel : o == item[1] ? Colors.green.shade100 : o == picked ? Colors.red.shade100 : panel,
              child: ListTile(title: Text(o, style: TextStyle(fontWeight: picked != null && (o == item[1] || o == picked) ? FontWeight.w900 : FontWeight.normal, color: picked == null ? null : o == item[1] ? Colors.green.shade900 : o == picked ? Colors.red.shade900 : null)), onTap: picked == null ? () => setState(() => picked = o) : null),
            ),
          if (picked != null) ...[
            Verdict(right: picked == item[1], answer: item[1]),
            InfoPanel(title: 'Explanation', body: item[5], bold: true),
          ],
        ],
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => setState(() { i = (i + 1) % items.length; load(); }),
          child: const Text('Next'),
        ),
      ]),
    );
  }
}

void openFeature(BuildContext context, String name, [String? subject]) {
  final Widget page;
  final isFlash = name == 'Flashcards';
  if (isFlash || name == 'PYQ practice' || name == 'PYQs + clinical scenarios') {
    page = subject != null && flashData.containsKey(subject)
        ? StudyPage(subject: subject, flash: isFlash)
        : PickPage(flash: isFlash);
  } else if (name == 'Daily MCQs' || name == 'MCQ practice + clinical scenarios') {
    page = const DailyTargetPage();
  } else if (name == 'Medicine') {
    page = const SubjectDetailPage(subject: 'General Medicine');
  } else if (name == 'Pathology' || name == 'Pharmacology') {
    page = SubjectDetailPage(subject: name);
  } else if (name == 'VIEW ALL' || name == 'MY SUBJECTS') {
    page = Scaffold(
      appBar: AppBar(backgroundColor: bg),
      body: const LearnPage(),
    );
  } else {
    page = Scaffold(
      appBar: AppBar(title: Text(name), backgroundColor: bg),
      body: const Center(child: Text('Coming soon: no content added yet.')),
    );
  }
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

class SectionTitle extends StatelessWidget {
  final String title, action;
  const SectionTitle(this.title, {required this.action, super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    const Spacer(), GestureDetector(
      onTap: () => openFeature(context, action),
      child: Text(action, style: const TextStyle(color: accent, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold)),
    ),
  ]);
}

class QuickTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final Color color;
  const QuickTile({required this.icon, required this.title, required this.subtitle, required this.color, super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => openFeature(context, title),
    child: _card(context),
  );

  Widget _card(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: Color(0xFF222222).withOpacity(.08))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, color: color, size: 22), const SizedBox(height: 8),
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
    ]),
  );
}

class SubjectTile extends StatelessWidget {
  final String name, detail; final double progress; final IconData icon;
  const SubjectTile({required this.name, required this.detail, required this.progress, required this.icon, super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => openFeature(context, name),
    child: _card(context),
  );

  Widget _card(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(color: accent.withOpacity(.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: accent)),
      const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(detail, style: const TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 8), ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: progress, minHeight: 4, backgroundColor: Colors.white10, valueColor: const AlwaysStoppedAnimation(accent))),
      ])),
      const SizedBox(width: 10), Text('${(progress * 100).round()}%', style: const TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 12)),
    ]),
  );
}

const basicSubjects = [
  'Anatomy', 'Physiology', 'Biochemistry', 'Pathology',
  'Pharmacology', 'Microbiology', 'Forensic Medicine',
  'Community Medicine (PSM)'
];
const clinicalSubjects = [
  'General Medicine', 'General Surgery', 'Obstetrics & Gynaecology',
  'Pediatrics', 'Orthopedics', 'Ophthalmology', 'ENT',
  'Dermatology', 'Psychiatry', 'Anesthesiology', 'Radiology'
];

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text('Subject library', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      const Text('All 19 MBBS subjects, organised for concept learning and exam revision.', style: TextStyle(color: muted)),
      const SizedBox(height: 20),
      const ModuleCard(icon: Icons.style_rounded, title: 'Flashcards', subtitle: 'Recall facts, images and classifications'),
      const ModuleCard(icon: Icons.account_tree_rounded, title: 'Flowchart notes', subtitle: 'Understand mechanisms and clinical algorithms'),
      const ModuleCard(icon: Icons.quiz_rounded, title: 'MCQ practice + clinical scenarios', subtitle: 'PYQs, image-based MCQs and case vignettes'),
      const SizedBox(height: 22),
      const GroupHeading(title: 'Basic & paraclinical sciences', count: '8 SUBJECTS'),
      const SizedBox(height: 10),
      ...basicSubjects.asMap().entries.map((e) => SubjectCard(number: e.key + 1, name: e.value, group: 'Basic & paraclinical')),
      const SizedBox(height: 20),
      const GroupHeading(title: 'Clinical medicine', count: '11 SUBJECTS'),
      const SizedBox(height: 10),
      ...clinicalSubjects.asMap().entries.map((e) => SubjectCard(number: e.key + 9, name: e.value, group: 'Clinical')),
      const SizedBox(height: 12),
      const Text('Topic coverage will be mapped against selected standard textbooks and the current MBBS/NEET PG curriculum. Individual textbook editions and chapter lists need to be specified before claiming exhaustive coverage.', style: TextStyle(color: muted, fontSize: 11, height: 1.45)),
    ],
  );
}

class GroupHeading extends StatelessWidget {
  final String title, count;
  const GroupHeading({required this.title, required this.count, super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
    Text(count, style: const TextStyle(color: accent, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold)),
  ]);
}

class ModuleCard extends StatelessWidget {
  final IconData icon; final String title, subtitle; final String? subject;
  const ModuleCard({required this.icon, required this.title, required this.subtitle, this.subject, super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => openFeature(context, title, subject),
    child: _card(context),
  );

  Widget _card(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: accent.withOpacity(.18))),
    child: Row(children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(color: accent.withOpacity(.16), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFF222222))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
      ])),
      const Icon(Icons.chevron_right_rounded, color: muted),
    ]),
  );
}

class SubjectCard extends StatelessWidget {
  final int number; final String name, group;
  const SubjectCard({required this.number, required this.name, required this.group, super.key});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(13)),
    child: ListTile(
      dense: true,
      leading: CircleAvatar(radius: 16, backgroundColor: accent.withOpacity(.18), child: Text('$number', style: const TextStyle(color: Color(0xFF222222), fontSize: 11, fontWeight: FontWeight.bold))),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      subtitle: Text(group, style: const TextStyle(color: muted, fontSize: 10)),
      trailing: const Icon(Icons.chevron_right_rounded, color: muted),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectDetailPage(subject: name))),
    ),
  );
}


class DailyTargetPage extends StatefulWidget {
  const DailyTargetPage({super.key});
  @override
  State<DailyTargetPage> createState() => _DailyTargetPageState();
}


class _DailyTargetPageState extends State<DailyTargetPage> {
  int questionIndex = 0;
  int? selected;
  bool revealed = false;
  int correct = 0;
  int conceptsLearned = 0;
  int difficultyLevel = 1;
  final Map<String, int> topicWrong = {'Cell injury': 0, 'Autonomic pharmacology': 0, 'Cardiology': 0};

  final questions = const [
    {
      'subject': 'PATHOLOGY', 'topic': 'Cell injury',
      'question': 'Which cellular change is most characteristic of reversible cell injury?',
      'options': ['Cellular swelling', 'Karyorrhexis', 'Membrane rupture', 'Nuclear dissolution'],
      'answer': 0,
      'explanation': 'Cellular swelling (hydropic change) is a classic early feature of reversible injury. ATP depletion impairs Na⁺/K⁺-ATPase activity, causing sodium and water to accumulate inside the cell.',
      'surrounding': 'Also revise fatty change, plasma membrane blebbing, mitochondrial changes and the distinction between reversible and irreversible injury.',
      'must': 'Reversible injury: cellular swelling and fatty change. Irreversible injury: severe membrane damage and nuclear changes: pyknosis, karyorrhexis and karyolysis.',
    },
    {
      'subject': 'PHARMACOLOGY', 'topic': 'Autonomic pharmacology',
      'question': 'Which receptor primarily mediates the increase in heart rate produced by sympathetic stimulation?',
      'options': ['α₁ receptor', 'β₁ receptor', 'β₂ receptor', 'M₂ receptor'],
      'answer': 1,
      'explanation': 'β₁ receptors in the SA node, AV node and myocardium increase heart rate, conduction and contractility through Gs-mediated increases in cAMP.',
      'surrounding': 'Compare β₁ effects in the heart and kidney with β₂ effects in bronchi and vascular smooth muscle. Revise selective beta blockers and their cautions.',
      'must': 'β₁ predominantly affects the heart; β₂ is prominent in bronchi and vascular smooth muscle. M₂ activation decreases heart rate.',
    },
    {
      'subject': 'MEDICINE', 'topic': 'Cardiology',
      'question': 'Which ECG change is classically associated with early hyperkalemia?',
      'options': ['Prominent U waves', 'Tall tented T waves', 'ST elevation in all leads', 'Short PR interval'],
      'answer': 1,
      'explanation': 'Early hyperkalemia classically produces tall, narrow, tented T waves. With worsening hyperkalemia, PR prolongation, P-wave flattening or loss and QRS widening may occur.',
      'surrounding': 'Review ECG progression, causes of hyperkalemia, emergency membrane stabilisation with IV calcium, and potassium-shifting/removal strategies.',
      'must': 'IV calcium stabilises the cardiac membrane but does not lower serum potassium. Insulin with glucose shifts potassium intracellularly; definitive removal is required.',
    },
    {
      'subject': 'MEDICINE', 'topic': 'Cardiology',
      'question': 'A patient with severe hyperkalemia has ECG changes. Which intervention provides immediate cardiac membrane stabilisation?',
      'options': ['Nebulised salbutamol', 'IV calcium gluconate', 'IV insulin with glucose', 'Oral potassium binder'],
      'answer': 1,
      'explanation': 'IV calcium gluconate stabilises the myocardial cell membrane and reduces the immediate risk of malignant arrhythmia. It does not remove potassium or lower serum potassium.',
      'surrounding': 'Insulin with glucose and beta-2 agonists shift potassium intracellularly. Dialysis and selected potassium-removal therapies remove potassium from the body.',
      'must': 'Hyperkalemia emergency: stabilise the myocardium with IV calcium when indicated, shift potassium intracellularly, and arrange definitive potassium removal.',
    },
  ];

  Map<String, Object> get currentQuestion {
    final wrongTopics = topicWrong.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (questionIndex == 0 && wrongTopics.isNotEmpty) {
      final idx = questions.indexWhere((q) => q['topic'] == wrongTopics.first.key);
      if (idx >= 0) return questions[idx];
    }
    if (difficultyLevel >= 2 && questionIndex == 2) return questions[3];
    return questions[questionIndex % 3];
  }

  @override
  Widget build(BuildContext context) {
    final q = currentQuestion;
    final answer = q['answer'] as int;
    final options = q['options'] as List<String>;
    final solved = questionIndex + (revealed ? 1 : 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Target'), backgroundColor: bg),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('TODAY’S 3-QUESTION SESSION', style: TextStyle(color: Color(0xFFFEC674), fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 10)),
          const SizedBox(height: 9),
          Text('Question ${questionIndex + 1} of 3 • ${difficultyLevel == 1 ? 'Foundation' : 'Challenge'}', style: const TextStyle(color: Color(0xFFFFF3E2), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: solved / 3, minHeight: 6, backgroundColor: Colors.white24, color: const Color(0xFFFBAB57))),
        ])),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: _TargetStat(value: '$solved/3', label: 'Questions solved')),
          const SizedBox(width: 7),
          Expanded(child: _TargetStat(value: '$conceptsLearned', label: 'Concepts learned')),
          const SizedBox(width: 7),
          Expanded(child: _TargetStat(value: '${solved == 0 ? 0 : (correct / solved * 100).round()}%', label: 'Accuracy')),
        ]),
        const SizedBox(height: 18),
        Text('${q['subject']} • ${q['topic']}', style: const TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1)),
        const SizedBox(height: 10),
        Text(q['question'] as String, style: const TextStyle(fontSize: 17, height: 1.45, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        ...List.generate(options.length, (i) => GestureDetector(
          onTap: revealed ? null : () => setState(() => selected = i),
          child: Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(14), decoration: BoxDecoration(
            color: revealed && i == answer ? Colors.green.shade100 : revealed && selected == i ? Colors.red.shade100 : selected == i ? accent.withOpacity(.12) : panel,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: revealed && i == answer ? Colors.green : revealed && selected == i ? Colors.red : selected == i ? accent : Colors.transparent, width: 2),
          ), child: Row(children: [
            Expanded(child: Text(options[i], style: TextStyle(fontSize: 13, fontWeight: revealed && (i == answer || i == selected) ? FontWeight.w900 : FontWeight.normal))),
            if (revealed && i == answer) const Icon(Icons.check_circle_rounded, color: Colors.green),
            if (revealed && selected == i && i != answer) const Icon(Icons.cancel_rounded, color: Colors.redAccent),
          ])),
        )),
        if (revealed) ...[
          const SizedBox(height: 8),
          Verdict(right: selected == answer, answer: options[answer]),
          InfoPanel(title: 'Concept explained', body: q['explanation'] as String, bold: true),
          InfoPanel(title: 'Related concepts to revise', body: q['surrounding'] as String),
          InfoPanel(title: 'Must-know information', body: q['must'] as String),
        ],
        const SizedBox(height: 12),
        FilledButton(
          onPressed: selected == null ? null : () {
            if (!revealed) {
              setState(() {
                revealed = true;
                final topic = q['topic'] as String;
                if (selected == answer) {
                  correct++;
                  conceptsLearned++;
                  if (correct >= 2) difficultyLevel = 2;
                } else {
                  topicWrong[topic] = (topicWrong[topic] ?? 0) + 1;
                  difficultyLevel = 1;
                }
              });
            } else if (questionIndex < 2) {
              setState(() { questionIndex++; selected = null; revealed = false; });
            } else {
              showDialog(context: context, builder: (_) => AlertDialog(
                backgroundColor: panel,
                title: const Text('Daily target complete!'),
                content: Text('Questions solved: 3/3\nConcepts learned: $conceptsLearned\nAccuracy: ${(correct / 3 * 100).round()}%\n\nYour next session can focus on topics where you made mistakes.'),
                actions: [TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('Finish'))],
              ));
            }
          },
          child: Text(!revealed ? 'Check answer & learn' : questionIndex < 2 ? 'Next question' : 'Finish daily target'),
        ),
      ]),
    );
  }
}

class _TargetStat extends StatelessWidget {
  final String value, label;
  const _TargetStat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(12)),
    child: Column(children: [
      Text(value, style: const TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 16)),
      const SizedBox(height: 3),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 9)),
    ]),
  );
}

class InfoPanel extends StatelessWidget {
  final String title, body;
  final bool bold;
  const InfoPanel({required this.title, required this.body, this.bold = false, super.key});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 12)),
      const SizedBox(height: 6), Text(body, style: TextStyle(fontSize: 13, height: 1.5, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
    ]),
  );
}

const Map<String, List<String>> subjectTopics = {
  'Anatomy': ['General anatomy and embryology', 'Upper limb', 'Lower limb', 'Thorax', 'Abdomen', 'Pelvis and perineum', 'Head and neck', 'Neuroanatomy', 'Histology and genetics'],
  'Physiology': ['General physiology', 'Blood', 'Nerve and muscle', 'Cardiovascular system', 'Respiratory system', 'Renal physiology', 'Gastrointestinal physiology', 'Endocrine physiology', 'Reproductive physiology', 'Central nervous system'],
  'Biochemistry': ['Cell and molecular biology', 'Enzymes and bioenergetics', 'Carbohydrate metabolism', 'Lipid metabolism', 'Amino acid and protein metabolism', 'Molecular genetics', 'Nutrition and vitamins', 'Clinical biochemistry'],
  'Pathology': ['Cell injury and adaptation', 'Inflammation and repair', 'Hemodynamic disorders', 'Neoplasia', 'Genetic and immunopathology', 'Hematology', 'Cardiovascular pathology', 'Respiratory pathology', 'Renal pathology', 'Gastrointestinal and liver pathology', 'Endocrine and CNS pathology'],
  'Pharmacology': ['General pharmacology', 'Autonomic nervous system', 'Cardiovascular drugs', 'CNS drugs', 'Autacoids', 'Chemotherapy', 'Endocrine pharmacology', 'Gastrointestinal and respiratory drugs', 'Toxicology'],
  'Microbiology': ['General microbiology', 'Immunology', 'Bacteriology', 'Virology', 'Mycology', 'Parasitology', 'Clinical microbiology', 'Infection prevention'],
  'Forensic Medicine': ['Medical ethics and law', 'Identification', 'Thanatology', 'Injuries', 'Asphyxial deaths', 'Forensic psychiatry', 'Sexual offences', 'Toxicology', 'Medical jurisprudence'],
  'Community Medicine (PSM)': ['Epidemiology', 'Screening tests', 'Biostatistics', 'Communicable diseases', 'Non-communicable diseases', 'National health programmes', 'Nutrition', 'Environmental health', 'Health planning and management'],
  'General Medicine': ['Cardiology', 'Respiratory medicine', 'Gastroenterology and hepatology', 'Nephrology', 'Neurology', 'Endocrinology', 'Rheumatology', 'Hematology', 'Infectious diseases', 'Emergency and critical care'],
  'General Surgery': ['Wound healing and shock', 'Fluid and electrolytes', 'Trauma', 'Breast', 'Thyroid and endocrine surgery', 'Gastrointestinal surgery', 'Hepatobiliary and pancreas', 'Vascular surgery', 'Urology', 'Neurosurgery basics'],
  'Obstetrics & Gynaecology': ['Obstetric physiology and antenatal care', 'Normal labour', 'High-risk pregnancy', 'Obstetric emergencies', 'Puerperium', 'Menstrual disorders', 'Contraception', 'Infertility', 'Benign gynaecology', 'Gynaecological oncology'],
  'Pediatrics': ['Growth and development', 'Neonatology', 'Nutrition', 'Immunisation', 'Infectious diseases', 'Pediatric cardiology', 'Pediatric respiratory medicine', 'Pediatric neurology', 'Hematology and oncology', 'Emergencies'],
  'Orthopedics': ['Fracture principles', 'Upper limb injuries', 'Lower limb injuries', 'Spine', 'Bone and joint infections', 'Bone tumors', 'Arthritis', 'Congenital and developmental disorders'],
  'Ophthalmology': ['Basic sciences of eye', 'Optics and refraction', 'Lids and lacrimal system', 'Conjunctiva and cornea', 'Uvea', 'Lens and cataract', 'Glaucoma', 'Retina', 'Neuro-ophthalmology', 'Ocular trauma'],
  'ENT': ['Ear anatomy and hearing', 'External and middle ear', 'Inner ear and vertigo', 'Nose and paranasal sinuses', 'Pharynx', 'Larynx', 'Head and neck', 'Audiology'],
  'Dermatology': ['Basic dermatology', 'Papulosquamous disorders', 'Eczema and dermatitis', 'Vesiculobullous disorders', 'Infections and infestations', 'Pigmentary disorders', 'Hair and nail disorders', 'STIs and leprosy'],
  'Psychiatry': ['Psychopathology', 'Organic mental disorders', 'Schizophrenia and psychosis', 'Mood disorders', 'Anxiety and trauma disorders', 'Substance use disorders', 'Child psychiatry', 'Psychopharmacology'],
  'Anesthesiology': ['Pre-anesthetic evaluation', 'General anesthesia', 'Regional anesthesia', 'Airway management', 'Monitoring', 'Fluids and blood transfusion', 'Pain medicine', 'Resuscitation and critical care'],
  'Radiology': ['Radiation physics and protection', 'Chest imaging', 'Abdominal imaging', 'Neuroradiology', 'Musculoskeletal imaging', 'Ultrasound and Doppler', 'CT and MRI principles', 'Contrast media and interventions'],
};

class SubjectDetailPage extends StatelessWidget {
  final String subject;
  const SubjectDetailPage({required this.subject, super.key});
  @override
  Widget build(BuildContext context) {
    final topics = subjectTopics[subject] ?? const <String>[];
    return Scaffold(
      appBar: AppBar(title: Text(subject), backgroundColor: bg),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('${topics.length} topic groups', style: const TextStyle(color: muted)),
        const SizedBox(height: 14),
        ModuleCard(subject: subject, icon: Icons.style_rounded, title: 'Flashcards', subtitle: 'Topic-linked recall cards'),
        ModuleCard(subject: subject, icon: Icons.account_tree_rounded, title: 'Flowchart notes', subtitle: 'Topic-linked concise notes'),
        ModuleCard(subject: subject, icon: Icons.quiz_rounded, title: 'PYQs + clinical scenarios', subtitle: 'Questions with related concepts and must-know points'),
        const SizedBox(height: 16),
        ...topics.map((topic) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(13)),
          child: ListTile(
            title: Text(topic, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            subtitle: const Text('Open topic • PYQs • Surrounding concepts • Must know', style: TextStyle(color: muted, fontSize: 10)),
            trailing: const Icon(Icons.chevron_right_rounded, color: muted),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TopicDetailPage(subject: subject, topic: topic))),
          ),
        )),
      ]),
    );
  }
}

class TopicDetailPage extends StatelessWidget {
  final String subject, topic;
  const TopicDetailPage({required this.subject, required this.topic, super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Topic study page'), backgroundColor: bg),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Text(subject.toUpperCase(), style: const TextStyle(color: accent, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
      const SizedBox(height: 7),
      Text(topic, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
      const SizedBox(height: 18),
      ModuleCard(subject: subject, icon: Icons.style_rounded, title: 'Flashcards', subtitle: 'Cards for this topic'),
      ModuleCard(subject: subject, icon: Icons.account_tree_rounded, title: 'Flowchart notes', subtitle: 'Core concept maps and revision pathways'),
      const SizedBox(height: 16),
      const InfoPanel(title: 'Topic-wise PYQs', body: 'This section is reserved for verified previous-year questions tagged to this topic, with exam/year provenance, answer keys and explanations. The current prototype does not yet contain a verified PYQ database.'),
      const InfoPanel(title: 'Surrounding concepts', body: 'Related anatomy, physiology, pathology, pharmacology, investigations, differential diagnoses and management links should be shown here so that each PYQ becomes a connected learning opportunity.'),
      const InfoPanel(title: 'Must-know information', body: 'High-yield definitions, classifications, criteria, drug of choice, investigation of choice, complications, image clues and common exam traps will be collected here.'),
      const InfoPanel(title: 'Clinical scenarios', body: 'Case-based vignettes linked to this topic will test application, next-best-step decisions and interpretation of clinical findings.'),
    ]),
  );
}

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});
  @override
  State<PracticePage> createState() => _PracticePageState();
}
class _PracticePageState extends State<PracticePage> {
  int? selected; bool submitted = false;
  final options = ['A. Anti-centromere antibody', 'B. Anti-dsDNA antibody', 'C. Anti-Scl-70 antibody', 'D. Anti-Jo-1 antibody'];
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Practice arena', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6), const Text('A sample NEET PG-style question', style: TextStyle(color: muted)),
    const SizedBox(height: 20),
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('RHEUMATOLOGY  •  SINGLE BEST ANSWER', style: TextStyle(color: accent, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold)),
      const SizedBox(height: 15),
      const Text('A patient with systemic sclerosis has rapidly progressive diffuse skin thickening and interstitial lung disease. Which antibody is most strongly associated?', style: TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w600)),
      const SizedBox(height: 16),
      ...List.generate(options.length, (i) => GestureDetector(
        onTap: submitted ? null : () => setState(() => selected = i),
        child: Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(13), decoration: BoxDecoration(
          color: submitted && i == 2 ? Colors.green.shade100 : submitted && selected == i ? Colors.red.shade100 : selected == i ? Colors.white : panel2,
          borderRadius: BorderRadius.circular(12), border: Border.all(color: submitted && i == 2 ? Colors.green : submitted && selected == i ? Colors.red : selected == i ? accent : Colors.transparent, width: 2),
        ), child: Row(children: [Expanded(child: Text(options[i], style: TextStyle(fontSize: 13, fontWeight: submitted && (i == 2 || i == selected) ? FontWeight.w900 : FontWeight.normal))), if (submitted && i == 2) const Icon(Icons.check_circle, color: Colors.green, size: 18)])),
      )),
      if (submitted) ...[
        Verdict(right: selected == 2, answer: options[2]),
        const InfoPanel(title: 'Explanation', body: 'Anti-Scl-70 (topoisomerase I) is associated with diffuse cutaneous systemic sclerosis and interstitial lung disease.', bold: true),
      ],
      const SizedBox(height: 8),
      FilledButton(onPressed: selected == null ? null : () => setState(() => submitted = !submitted), child: Text(submitted ? 'Try again' : 'Check answer')),
    ])),
    const SizedBox(height: 18),
    const FeatureRow(icon: Icons.filter_list_rounded, title: 'Custom test', desc: 'Choose subject, topic and difficulty'),
    const FeatureRow(icon: Icons.history_edu_rounded, title: 'PYQ practice', desc: 'Practice previous exam questions'),
  ]);
}

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key});
  @override
  State<PlannerPage> createState() => _PlannerPageState();
}
class _PlannerPageState extends State<PlannerPage> {
  final tasks = ['Revise Medicine – Cardiology', 'Solve 40 mixed MCQs', 'Review yesterday’s incorrect answers'];
  final done = <int>{0};
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Study planner', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6), const Text('Make today count.', style: TextStyle(color: muted)),
    const SizedBox(height: 22),
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('TODAY’S TARGET', style: TextStyle(color: accent, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10), Text('${done.length} of ${tasks.length} tasks completed', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10), LinearProgressIndicator(value: done.length / tasks.length, minHeight: 6, backgroundColor: Colors.white10, color: accent),
    ])),
    const SizedBox(height: 20),
    ...List.generate(tasks.length, (i) => CheckboxListTile(
      value: done.contains(i), onChanged: (v) => setState(() => v == true ? done.add(i) : done.remove(i)),
      title: Text(tasks[i], style: const TextStyle(fontSize: 14)), activeColor: accent, contentPadding: EdgeInsets.zero,
    )),
    OutlinedButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task creation will be added in the next build.'))), icon: const Icon(Icons.add), label: const Text('Add a task')),
  ]);
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => SimplePage(title: 'Your progress', subtitle: 'A snapshot of your learning journey.', children: const [
    Row(children: [Expanded(child: StatCard(value: '120', label: 'Questions')) , SizedBox(width: 10), Expanded(child: StatCard(value: '76%', label: 'Accuracy')), SizedBox(width: 10), Expanded(child: StatCard(value: '8', label: 'Day streak'))]),
    SizedBox(height: 18),
    FeatureRow(icon: Icons.auto_awesome_rounded, title: 'AI tutor', desc: 'Concept explanations and guided revision'),
    FeatureRow(icon: Icons.insights_rounded, title: 'Performance analytics', desc: 'Accuracy by subject, topic and difficulty'),
    FeatureRow(icon: Icons.settings_rounded, title: 'Settings', desc: 'Account, reminders and preferences'),
  ]);
}

class StatCard extends StatelessWidget {
  final String value, label;
  const StatCard({required this.value, required this.label, super.key});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15)), child: Column(children: [Text(value, style: const TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 20)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: muted, fontSize: 10))]));
}

class SimplePage extends StatelessWidget {
  final String title, subtitle; final List<Widget> children;
  const SimplePage({required this.title, required this.subtitle, required this.children, super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6), Text(subtitle, style: const TextStyle(color: muted)),
    const SizedBox(height: 22), ...children,
  ]);
}

class FeatureRow extends StatelessWidget {
  final IconData icon; final String title, desc;
  const FeatureRow({required this.icon, required this.title, required this.desc, super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => openFeature(context, title),
    child: _card(context),
  );

  Widget _card(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 11), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)), child: Row(children: [
    Container(width: 42, height: 42, decoration: BoxDecoration(color: accent.withOpacity(.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: accent)),
    const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 3), Text(desc, style: const TextStyle(color: muted, fontSize: 11))])),
    const Icon(Icons.chevron_right_rounded, color: muted),
  ]));
}

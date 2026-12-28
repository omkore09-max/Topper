import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StudyStore.instance.init();
  runApp(const MedAceApp());
}

const Color appBg = Color(0xFFF4F5F8);
const Color panel = Color(0xFFFFFFFF);
const Color accent = Color(0xFFF2A34A);
const Color ink = Color(0xFF24252B);
const Color muted = Color(0xFF777984);

class MedAceApp extends StatelessWidget {
  const MedAceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedAce',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: appBg,
        colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.light),
        appBarTheme: const AppBarTheme(backgroundColor: appBg, foregroundColor: ink, elevation: 0),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.black.withOpacity(.06))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: accent, width: 1.5)),
        ),
      ),
      home: const MainShell(),
    );
  }
}

// -----------------------------------------------------------------------------
// CONTENT MAP. Add new questions/cards/notes here; the screens are data-driven.
// -----------------------------------------------------------------------------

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
  'Pediatrics': ['Growth and development', 'Neonatology', 'Nutrition', 'Immunisation', 'Infectious diseases', 'Pediatric cardiology', 'Pediatric respiratory medicine', 'Pediatric neurology', 'Pediatric gastrointestinal disorders', 'Hematology and oncology', 'Emergencies'],
  'Orthopedics': ['Fracture principles', 'Upper limb injuries', 'Lower limb injuries', 'Spine', 'Bone and joint infections', 'Bone tumors', 'Arthritis', 'Congenital and developmental disorders'],
  'Ophthalmology': ['Basic sciences of eye', 'Optics and refraction', 'Lids and lacrimal system', 'Conjunctiva and cornea', 'Uvea', 'Lens and cataract', 'Glaucoma', 'Retina', 'Neuro-ophthalmology', 'Ocular trauma'],
  'ENT': ['Ear anatomy and hearing', 'External and middle ear', 'Inner ear and vertigo', 'Nose and paranasal sinuses', 'Pharynx', 'Larynx', 'Head and neck', 'Audiology'],
  'Dermatology': ['Basic dermatology', 'Papulosquamous disorders', 'Eczema and dermatitis', 'Vesiculobullous disorders', 'Infections and infestations', 'Pigmentary disorders', 'Hair and nail disorders', 'STIs and leprosy'],
  'Psychiatry': ['Psychopathology', 'Organic mental disorders', 'Schizophrenia and psychosis', 'Mood disorders', 'Anxiety and trauma disorders', 'Substance use disorders', 'Child psychiatry', 'Psychopharmacology'],
  'Anesthesiology': ['Pre-anesthetic evaluation', 'General anesthesia', 'Regional anesthesia', 'Airway management', 'Monitoring', 'Fluids and blood transfusion', 'Pain medicine', 'Resuscitation and critical care'],
  'Radiology': ['Radiation physics and protection', 'Chest imaging', 'Abdominal imaging', 'Neuroradiology', 'Musculoskeletal imaging', 'Ultrasound and Doppler', 'CT and MRI principles', 'Contrast media and interventions'],
};

const List<MedicalQuestion> questionBank = [
  MedicalQuestion(id: 'p001', subject: 'Pathology', topic: 'Cell injury and adaptation', difficulty: 'Foundation', prompt: 'Which cellular change is characteristic of reversible cell injury?', options: ['Cellular swelling', 'Karyorrhexis', 'Karyolysis', 'Plasma membrane rupture'], answer: 0, explanation: 'Cellular swelling (hydropic change) is an early feature of reversible injury. ATP depletion impairs ion pumps, allowing sodium and water to accumulate in the cell.', pearl: 'Irreversible injury is associated with severe membrane damage and nuclear changes: pyknosis, karyorrhexis and karyolysis.'),
  MedicalQuestion(id: 'p002', subject: 'Pathology', topic: 'Cell injury and adaptation', difficulty: 'Clinical', prompt: 'A tissue sample shows cell swelling after a period of hypoxia. Which mechanism best explains this finding?', options: ['Failure of Na+/K+-ATPase', 'Increased DNA repair', 'Activation of telomerase', 'Increased oxidative phosphorylation'], answer: 0, explanation: 'Hypoxia reduces oxidative phosphorylation and ATP. Failure of the sodium-potassium pump causes intracellular sodium and water accumulation.', pearl: 'Think: hypoxia → ATP depletion → pump failure → cellular swelling.'),
  MedicalQuestion(id: 'p003', subject: 'Pathology', topic: 'Inflammation and repair', difficulty: 'Foundation', prompt: 'Which cell is usually the predominant early leukocyte in acute bacterial inflammation?', options: ['Neutrophil', 'Lymphocyte', 'Plasma cell', 'Eosinophil'], answer: 0, explanation: 'Neutrophils are rapidly recruited in acute inflammation and are prominent in early bacterial infections.', pearl: 'Macrophages and lymphocytes become more prominent in many chronic inflammatory responses.'),
  MedicalQuestion(id: 'p004', subject: 'Pathology', topic: 'Neoplasia', difficulty: 'Foundation', prompt: 'Which feature most strongly supports malignancy?', options: ['Invasion of surrounding tissue', 'Well-circumscribed border', 'Encapsulation', 'Uniform cell morphology'], answer: 0, explanation: 'Invasion and the potential to metastasise are defining biological features of malignant neoplasms.', pearl: 'Dysplasia is not synonymous with invasive cancer.'),
  MedicalQuestion(id: 'p005', subject: 'Pathology', topic: 'Hematology', difficulty: 'Clinical', prompt: 'A patient has microcytic anaemia, low ferritin and increased total iron-binding capacity. What is the most likely diagnosis?', options: ['Iron deficiency anaemia', 'Anaemia of chronic inflammation', 'Sideroblastic anaemia', 'Vitamin B12 deficiency'], answer: 0, explanation: 'Iron deficiency typically causes low ferritin and increased TIBC. Interpret iron studies together with the clinical setting.', pearl: 'Ferritin is an acute-phase reactant, so inflammation can make it appear higher than iron stores alone would suggest.'),
  MedicalQuestion(id: 'ph001', subject: 'Pharmacology', topic: 'Autonomic nervous system', difficulty: 'Foundation', prompt: 'Which receptor primarily mediates the increase in heart rate produced by sympathetic stimulation?', options: ['α1', 'β1', 'β2', 'M2'], answer: 1, explanation: 'β1 receptors in the heart couple to Gs, increase cAMP and enhance rate, conduction and contractility.', pearl: 'β2 receptors are prominent in bronchial and vascular smooth muscle; M2 activation slows the heart.'),
  MedicalQuestion(id: 'ph002', subject: 'Pharmacology', topic: 'Cardiovascular drugs', difficulty: 'Clinical', prompt: 'A patient develops persistent dry cough after starting an ACE inhibitor. Which mechanism is responsible?', options: ['Bradykinin accumulation', 'Histamine depletion', 'Increased aldosterone', 'Muscarinic blockade'], answer: 0, explanation: 'ACE also degrades bradykinin. ACE inhibition can increase bradykinin and contribute to cough and, rarely, angioedema.', pearl: 'An ARB is often considered when ACE-inhibitor cough is troublesome, provided it is appropriate for the patient.'),
  MedicalQuestion(id: 'ph003', subject: 'Pharmacology', topic: 'Chemotherapy', difficulty: 'Foundation', prompt: 'Which drug is classically associated with haemorrhagic cystitis?', options: ['Cyclophosphamide', 'Methotrexate', 'Vincristine', 'Bleomycin'], answer: 0, explanation: 'Cyclophosphamide can produce the urotoxic metabolite acrolein. Mesna and adequate hydration are used in appropriate regimens.', pearl: 'Remember the classic association: cyclophosphamide → acrolein → haemorrhagic cystitis.'),
  MedicalQuestion(id: 'ph004', subject: 'Pharmacology', topic: 'CNS drugs', difficulty: 'Foundation', prompt: 'Which drug is used to treat malignant hyperthermia?', options: ['Dantrolene', 'Atropine', 'Naloxone', 'Flumazenil'], answer: 0, explanation: 'Dantrolene reduces calcium release from the sarcoplasmic reticulum through its action on the ryanodine receptor.', pearl: 'Malignant hyperthermia is a time-critical anaesthetic emergency; follow the local emergency protocol.'),
  MedicalQuestion(id: 'm001', subject: 'General Medicine', topic: 'Cardiology', difficulty: 'Clinical', prompt: 'A patient with severe hyperkalaemia has ECG changes. Which intervention provides immediate myocardial membrane stabilisation?', options: ['Nebulised salbutamol', 'IV calcium gluconate', 'IV insulin with glucose', 'Oral potassium binder'], answer: 1, explanation: 'IV calcium stabilises the cardiac membrane. It does not lower serum potassium; shifting and removal strategies are also required.', pearl: 'Treat the ECG threat first, shift potassium intracellularly, then arrange potassium removal and monitor.'),
  MedicalQuestion(id: 'm002', subject: 'General Medicine', topic: 'Cardiology', difficulty: 'Foundation', prompt: 'Which ECG finding is classically associated with early hyperkalaemia?', options: ['Prominent U waves', 'Tall tented T waves', 'Delta waves', 'Epsilon waves'], answer: 1, explanation: 'Tall, narrow, tented T waves are a classic early ECG change. More severe hyperkalaemia can cause PR prolongation, loss of P waves and QRS widening.', pearl: 'ECG changes do not reliably reflect the exact potassium concentration; treat the patient and the ECG.'),
  MedicalQuestion(id: 'm003', subject: 'General Medicine', topic: 'Nephrology', difficulty: 'Clinical', prompt: 'A patient with diabetic ketoacidosis has a potassium level of 2.9 mmol/L. What is the next step?', options: ['Start insulin immediately', 'Replace potassium and delay insulin', 'Give bicarbonate routinely', 'Restrict all fluids'], answer: 1, explanation: 'Insulin shifts potassium into cells and can precipitate dangerous hypokalaemia. Replace potassium first and follow a current DKA protocol; insulin is delayed until potassium is safe.', pearl: 'Serum potassium may be normal or high at presentation despite total-body potassium depletion.'),
  MedicalQuestion(id: 'm004', subject: 'General Medicine', topic: 'Neurology', difficulty: 'Foundation', prompt: 'The classic triad of normal-pressure hydrocephalus is:', options: ['Gait disturbance, cognitive impairment, urinary incontinence', 'Fever, headache, neck stiffness', 'Tremor, rigidity, bradykinesia', 'Ataxia, ophthalmoplegia, confusion'], answer: 0, explanation: 'Normal-pressure hydrocephalus classically produces gait disturbance, cognitive impairment and urinary urgency or incontinence.', pearl: 'Gait impairment is often an early and prominent feature.'),
  MedicalQuestion(id: 'm005', subject: 'General Medicine', topic: 'Endocrinology', difficulty: 'Foundation', prompt: 'Which laboratory pattern is most typical of primary hypothyroidism?', options: ['High TSH with low free T4', 'Low TSH with high free T4', 'Low TSH with low free T4', 'Normal TSH with high free T4'], answer: 0, explanation: 'In primary thyroid failure, reduced thyroid hormone feedback leads to an increased TSH and reduced free T4.', pearl: 'Interpret thyroid tests with pregnancy, illness, medication and assay context in mind.'),
  MedicalQuestion(id: 's001', subject: 'General Surgery', topic: 'Trauma', difficulty: 'Clinical', prompt: 'A trauma patient is hypotensive with absent breath sounds on one side and severe respiratory distress. Tension pneumothorax is suspected. What is the immediate action?', options: ['Immediate chest decompression', 'Wait for a chest X-ray', 'CT chest', 'Observe and repeat examination'], answer: 0, explanation: 'Tension pneumothorax is a clinical diagnosis in an unstable patient. Immediate decompression must not be delayed for imaging; follow the current trauma protocol.', pearl: 'Definitive pleural drainage follows initial decompression.'),
  MedicalQuestion(id: 's002', subject: 'General Surgery', topic: 'Gastrointestinal surgery', difficulty: 'Foundation', prompt: 'What is the commonest cause of small-bowel obstruction in adults in many high-income surgical series?', options: ['Postoperative adhesions', 'Gallstone ileus', 'Intussusception', 'Volvulus'], answer: 0, explanation: 'Postoperative adhesions are a leading cause of small-bowel obstruction in adults. The local epidemiology and patient history matter.', pearl: 'Assess for strangulation, peritonitis and systemic deterioration.'),
  MedicalQuestion(id: 's003', subject: 'General Surgery', topic: 'Hepatobiliary and pancreas', difficulty: 'Foundation', prompt: 'Charcot triad is classically composed of:', options: ['Fever, jaundice, right upper-quadrant pain', 'Fever, hypotension, confusion', 'Jaundice, ascites, pedal oedema', 'Pain, vomiting, constipation'], answer: 0, explanation: 'Charcot triad suggests acute cholangitis: fever, jaundice and right upper-quadrant pain.', pearl: 'Hypotension and altered mental status indicate severe disease (Reynolds pentad) and urgent escalation.'),
  MedicalQuestion(id: 'o001', subject: 'Obstetrics & Gynaecology', topic: 'Obstetric emergencies', difficulty: 'Clinical', prompt: 'After delivery, the uterus is soft and bleeding is heavy. What is the first-line response to suspected uterine atony?', options: ['Uterine massage and uterotonic treatment', 'Wait for spontaneous contraction', 'Immediate discharge', 'Oral iron only'], answer: 0, explanation: 'Uterine atony is a common cause of postpartum haemorrhage. Call for help, initiate the local PPH protocol, massage the uterus and administer appropriate uterotonics while assessing and resuscitating.', pearl: 'PPH management is simultaneous: resuscitation, identify the cause and control bleeding.'),
  MedicalQuestion(id: 'o002', subject: 'Obstetrics & Gynaecology', topic: 'Obstetric emergencies', difficulty: 'Foundation', prompt: 'Which drug is used as first-line anticonvulsant therapy for eclamptic seizures?', options: ['Magnesium sulfate', 'Diazepam as routine first choice', 'Phenytoin as routine first choice', 'Haloperidol'], answer: 0, explanation: 'Magnesium sulfate is the standard first-line anticonvulsant for eclampsia, with monitoring and protocol-based dosing.', pearl: 'Calcium gluconate is used for clinically significant magnesium toxicity.'),
  MedicalQuestion(id: 'o003', subject: 'Obstetrics & Gynaecology', topic: 'Infertility', difficulty: 'Foundation', prompt: 'Which investigation is commonly used to assess tubal patency in an infertility evaluation?', options: ['Hysterosalpingography', 'Colposcopy', 'Cystoscopy', 'Mammography'], answer: 0, explanation: 'Hysterosalpingography can assess the uterine cavity and tubal patency. Choice of investigation depends on the clinical context and local practice.', pearl: 'Infertility evaluation should assess both partners and ovulatory, tubal and male factors.'),
  MedicalQuestion(id: 'c001', subject: 'Pediatrics', topic: 'Neonatology', difficulty: 'Clinical', prompt: 'A newborn remains apnoeic after initial steps of resuscitation. What is the key next intervention?', options: ['Effective positive-pressure ventilation', 'Chest compressions immediately in every case', 'Oral feeding', 'Routine antibiotics'], answer: 0, explanation: 'Effective ventilation is the most important initial intervention for a newborn who is apnoeic or gasping after initial steps. Follow the current neonatal resuscitation algorithm.', pearl: 'Reassess heart rate and chest movement to judge ventilation effectiveness.'),
  MedicalQuestion(id: 'c002', subject: 'Pediatrics', topic: 'Growth and development', difficulty: 'Foundation', prompt: 'A social smile is usually expected to appear at approximately:', options: ['2 months', '6 months', '9 months', '18 months'], answer: 0, explanation: 'A social smile is commonly expected around 6–8 weeks, approximately 2 months.', pearl: 'Developmental milestones are ranges; assess the whole developmental profile.'),
  MedicalQuestion(id: 'c003', subject: 'Pediatrics', topic: 'Pediatric gastrointestinal disorders', difficulty: 'Clinical', prompt: 'A 9-month-old has episodic severe abdominal pain, vomiting and a sausage-shaped abdominal mass. What is the likely diagnosis?', options: ['Intussusception', 'Pyloric stenosis', 'Hirschsprung disease', 'Coeliac disease'], answer: 0, explanation: 'Intussusception often presents with episodic pain and vomiting; a sausage-shaped mass may be found. Ultrasound commonly shows a target sign.', pearl: 'The classic currant-jelly stool is not present in every case.'),
  MedicalQuestion(id: 'a001', subject: 'Anatomy', topic: 'Upper limb', difficulty: 'Foundation', prompt: 'A fracture of the mid-shaft of the humerus places which nerve at particular risk?', options: ['Radial nerve', 'Ulnar nerve', 'Median nerve', 'Axillary nerve'], answer: 0, explanation: 'The radial nerve runs in the radial groove on the posterior humerus and may be injured in a shaft fracture.', pearl: 'Check wrist and finger extension and sensory function over the dorsal first web space.'),
  MedicalQuestion(id: 'a002', subject: 'Anatomy', topic: 'Neuroanatomy', difficulty: 'Clinical', prompt: 'A lesion of the dominant inferior frontal gyrus classically causes:', options: ['Broca aphasia', 'Wernicke aphasia', 'Neglect syndrome', 'Prosopagnosia'], answer: 0, explanation: 'The dominant inferior frontal gyrus contains Broca area; lesions cause non-fluent expressive aphasia with impaired repetition often present.', pearl: 'Language dominance is usually left-sided but should not be assumed in every individual.'),
  MedicalQuestion(id: 'a003', subject: 'Anatomy', topic: 'Thorax', difficulty: 'Foundation', prompt: 'The sinoatrial node is most commonly supplied by a branch of which artery?', options: ['Right coronary artery', 'Left anterior descending artery in all people', 'Posterior descending artery in all people', 'Left circumflex artery in all people'], answer: 0, explanation: 'The SA nodal artery most commonly arises from the right coronary artery, but in a substantial minority it arises from the circumflex artery.', pearl: 'Coronary arterial anatomy has normal variants.'),
  MedicalQuestion(id: 'y001', subject: 'Physiology', topic: 'Respiratory system', difficulty: 'Foundation', prompt: 'Which change is expected in a typical restrictive ventilatory defect?', options: ['Reduced TLC with a normal or increased FEV1/FVC ratio', 'Increased TLC with reduced FEV1/FVC ratio', 'Increased RV in every case', 'Increased FVC'], answer: 0, explanation: 'Restriction is defined physiologically by reduced total lung capacity. FEV1 and FVC are often both reduced, with a preserved or increased ratio.', pearl: 'Spirometry suggests restriction; lung-volume measurement confirms it.'),
  MedicalQuestion(id: 'y002', subject: 'Physiology', topic: 'Renal physiology', difficulty: 'Foundation', prompt: 'Which nephron segment reabsorbs the largest fraction of filtered sodium and water?', options: ['Proximal convoluted tubule', 'Thin ascending limb', 'Distal convoluted tubule', 'Collecting duct'], answer: 0, explanation: 'The proximal tubule reabsorbs roughly two-thirds of filtered sodium and water, alongside many other filtered solutes.', pearl: 'The loop of Henle, distal tubule and collecting duct fine-tune urine concentration and electrolyte handling.'),
  MedicalQuestion(id: 'y003', subject: 'Physiology', topic: 'Cardiovascular system', difficulty: 'Foundation', prompt: 'Which variable is the major determinant of ventricular preload in the Frank–Starling relationship?', options: ['End-diastolic fibre stretch', 'Afterload alone', 'Heart rate alone', 'Systemic vascular resistance alone'], answer: 0, explanation: 'Within physiological limits, increased end-diastolic fibre stretch increases force of contraction.', pearl: 'Preload relates to ventricular filling; afterload is the load against which the ventricle ejects.'),
  MedicalQuestion(id: 'b001', subject: 'Biochemistry', topic: 'Carbohydrate metabolism', difficulty: 'Foundation', prompt: 'Which enzyme is the rate-limiting enzyme of glycolysis?', options: ['Phosphofructokinase-1', 'Hexokinase', 'Pyruvate kinase', 'Lactate dehydrogenase'], answer: 0, explanation: 'PFK-1 catalyses the committed, major regulatory step of glycolysis: fructose-6-phosphate to fructose-1,6-bisphosphate.', pearl: 'ATP and citrate inhibit PFK-1; AMP and fructose-2,6-bisphosphate activate it.'),
  MedicalQuestion(id: 'b002', subject: 'Biochemistry', topic: 'Nutrition and vitamins', difficulty: 'Foundation', prompt: 'Deficiency of which vitamin causes the neurological manifestations of Wernicke encephalopathy?', options: ['Thiamine (B1)', 'Niacin (B3)', 'Pyridoxine (B6)', 'Cobalamin (B12)'], answer: 0, explanation: 'Thiamine deficiency impairs oxidative carbohydrate metabolism and can cause Wernicke encephalopathy.', pearl: 'In at-risk patients, give thiamine before or with glucose according to emergency guidance.'),
  MedicalQuestion(id: 'b003', subject: 'Biochemistry', topic: 'Lipid metabolism', difficulty: 'Foundation', prompt: 'Which lipoprotein carries most dietary triglyceride from the intestine?', options: ['Chylomicron', 'LDL', 'HDL', 'IDL'], answer: 0, explanation: 'Chylomicrons transport dietary triglycerides from intestinal enterocytes through lymph and blood.', pearl: 'VLDL primarily transports endogenous triglyceride produced by the liver.'),
  MedicalQuestion(id: 'mi001', subject: 'Microbiology', topic: 'Bacteriology', difficulty: 'Foundation', prompt: 'Which bacterial structure is the principal target of beta-lactam antibiotics?', options: ['Penicillin-binding proteins involved in cell-wall cross-linking', '30S ribosomal subunit', 'DNA gyrase', 'Folate synthesis enzyme'], answer: 0, explanation: 'Beta-lactams bind penicillin-binding proteins and inhibit peptidoglycan cross-linking in the bacterial cell wall.', pearl: 'Resistance can occur through beta-lactamases, altered PBPs and reduced permeability/efflux.'),
  MedicalQuestion(id: 'mi002', subject: 'Microbiology', topic: 'Virology', difficulty: 'Foundation', prompt: 'Which virus is a classic cause of bronchiolitis in infants?', options: ['Respiratory syncytial virus', 'Epstein–Barr virus', 'Hepatitis B virus', 'Rabies virus'], answer: 0, explanation: 'RSV is a major cause of bronchiolitis in infants and young children.', pearl: 'Assess severity clinically; supportive care is central for many children.'),
  MedicalQuestion(id: 'mi003', subject: 'Microbiology', topic: 'Immunology', difficulty: 'Foundation', prompt: 'Which immunoglobulin is most abundant in normal human serum?', options: ['IgG', 'IgA', 'IgM', 'IgE'], answer: 0, explanation: 'IgG is the most abundant immunoglobulin in serum and is important in secondary immune responses.', pearl: 'IgA is prominent at mucosal surfaces; IgM is usually the first antibody produced in a primary response.'),
  MedicalQuestion(id: 'fm001', subject: 'Forensic Medicine', topic: 'Thanatology', difficulty: 'Foundation', prompt: 'Livor mortis is primarily caused by:', options: ['Gravitational settling of blood in dependent vessels', 'Rigor of skeletal muscle', 'Bacterial gas formation', 'Loss of body water'], answer: 0, explanation: 'After circulation stops, blood settles by gravity in dependent small vessels, producing postmortem hypostasis.', pearl: 'Interpret postmortem changes in context; timing estimates are affected by environmental and individual factors.'),
  MedicalQuestion(id: 'fm002', subject: 'Forensic Medicine', topic: 'Injuries', difficulty: 'Foundation', prompt: 'An abrasion is an injury involving primarily:', options: ['Superficial loss of epidermis', 'Complete transection of a tendon', 'Fracture of a bone', 'Deep penetration into a body cavity'], answer: 0, explanation: 'An abrasion is a superficial injury involving loss of epidermis, often due to friction or scraping.', pearl: 'Document site, dimensions, pattern and associated injuries.'),
  MedicalQuestion(id: 'fm003', subject: 'Forensic Medicine', topic: 'Toxicology', difficulty: 'Foundation', prompt: 'Which antidote is used for clinically significant opioid toxicity with respiratory depression?', options: ['Naloxone', 'Flumazenil', 'Atropine', 'Pralidoxime'], answer: 0, explanation: 'Naloxone is an opioid receptor antagonist used to reverse opioid-induced respiratory depression, with repeat dosing and monitoring as needed.', pearl: 'Support ventilation and monitor for recurrent toxicity because naloxone may wear off before the opioid.'),
  MedicalQuestion(id: 'psm001', subject: 'Community Medicine (PSM)', topic: 'Screening tests', difficulty: 'Foundation', prompt: 'A highly sensitive screening test is especially useful because a negative result helps to:', options: ['Rule out disease', 'Confirm disease without further assessment', 'Measure disease severity', 'Determine treatment response in every case'], answer: 0, explanation: 'A sensitive test has a low false-negative rate; a negative result can help rule out disease in the appropriate context (SnNout).', pearl: 'Specificity is useful for ruling in disease when a test is positive (SpPin), subject to pre-test probability.'),
  MedicalQuestion(id: 'psm002', subject: 'Community Medicine (PSM)', topic: 'Epidemiology', difficulty: 'Foundation', prompt: 'Incidence measures:', options: ['New cases occurring in a population at risk over a specified period', 'All existing cases at one point in time', 'Deaths from all causes only', 'The proportion of tests that are positive'], answer: 0, explanation: 'Incidence measures the occurrence of new cases over time in a population at risk.', pearl: 'Prevalence describes existing disease burden and is affected by both incidence and disease duration.'),
  MedicalQuestion(id: 'psm003', subject: 'Community Medicine (PSM)', topic: 'Biostatistics', difficulty: 'Foundation', prompt: 'The median is the:', options: ['Middle value after ordering observations', 'Arithmetic average', 'Most frequent value', 'Difference between maximum and minimum'], answer: 0, explanation: 'The median is the central observation in an ordered dataset; with an even number of values, it is the mean of the two central values.', pearl: 'The median is less affected by extreme values than the mean.'),
  MedicalQuestion(id: 'or001', subject: 'Orthopedics', topic: 'Upper limb injuries', difficulty: 'Clinical', prompt: 'A patient falls on an outstretched hand and has anatomical snuffbox tenderness. Which fracture must be suspected?', options: ['Scaphoid', 'Lunate', 'Pisiform', 'Hamate'], answer: 0, explanation: 'Anatomical snuffbox tenderness after a FOOSH injury raises concern for scaphoid fracture. Initial radiographs can be normal.', pearl: 'Immobilise and arrange appropriate reassessment/imaging if suspicion remains.'),
  MedicalQuestion(id: 'or002', subject: 'Orthopedics', topic: 'Fracture principles', difficulty: 'Foundation', prompt: 'Which finding is an important early clinical warning sign of acute compartment syndrome?', options: ['Pain out of proportion and pain on passive stretch', 'Loss of hair growth', 'Chronic joint crepitus', 'Painless swelling only'], answer: 0, explanation: 'Severe pain out of proportion, especially pain on passive stretch, is an important early warning sign. Do not wait for pulselessness.', pearl: 'Suspected compartment syndrome requires urgent surgical assessment.'),
  MedicalQuestion(id: 'or003', subject: 'Orthopedics', topic: 'Lower limb injuries', difficulty: 'Clinical', prompt: 'An older adult has a shortened, externally rotated lower limb after a fall. What is the likely injury?', options: ['Proximal femoral fracture', 'Posterior shoulder dislocation', 'Patellar tendinopathy', 'Achilles tendinitis'], answer: 0, explanation: 'A proximal femoral fracture commonly causes a shortened and externally rotated limb after a low-energy fall in an older adult.', pearl: 'Assess neurovascular status and arrange urgent imaging and orthopaedic management.'),
  MedicalQuestion(id: 'op001', subject: 'Ophthalmology', topic: 'Glaucoma', difficulty: 'Clinical', prompt: 'A patient has a painful red eye, halos around lights, nausea and a mid-dilated poorly reactive pupil. What is the likely diagnosis?', options: ['Acute angle-closure glaucoma', 'Chronic open-angle glaucoma', 'Simple conjunctivitis', 'Retinal detachment'], answer: 0, explanation: 'This is a classic presentation of acute angle closure, an ophthalmic emergency requiring urgent pressure-lowering treatment and specialist care.', pearl: 'Do not delay urgent ophthalmic assessment.'),
  MedicalQuestion(id: 'op002', subject: 'Ophthalmology', topic: 'Retina', difficulty: 'Foundation', prompt: 'A sudden painless monocular loss of vision with a cherry-red spot is classically associated with:', options: ['Central retinal artery occlusion', 'Central retinal vein occlusion', 'Optic neuritis', 'Cataract'], answer: 0, explanation: 'Central retinal artery occlusion can produce retinal whitening with a cherry-red fovea and sudden profound painless visual loss.', pearl: 'Treat as an emergency and assess for an associated vascular event.'),
  MedicalQuestion(id: 'op003', subject: 'Ophthalmology', topic: 'Conjunctiva and cornea', difficulty: 'Foundation', prompt: 'A dendritic fluorescein-staining corneal ulcer is classically associated with:', options: ['Herpes simplex keratitis', 'Bacterial conjunctivitis', 'Cataract', 'Acute dacryocystitis'], answer: 0, explanation: 'A dendritic epithelial lesion is characteristic of HSV epithelial keratitis.', pearl: 'Avoid topical steroid monotherapy in suspected active epithelial HSV disease.'),
  MedicalQuestion(id: 'e001', subject: 'ENT', topic: 'External and middle ear', difficulty: 'Foundation', prompt: 'Rinne test is negative in one ear. In the usual interpretation, this suggests:', options: ['Conductive hearing loss in that ear', 'Normal hearing in that ear', 'Sensorineural loss in the opposite ear', 'Bilateral vestibular failure'], answer: 0, explanation: 'A negative Rinne (bone conduction greater than air conduction) usually indicates conductive hearing loss in that ear; profound sensorineural loss can produce a false-negative result.', pearl: 'Interpret Rinne together with Weber and the clinical context.'),
  MedicalQuestion(id: 'e002', subject: 'ENT', topic: 'Nose and paranasal sinuses', difficulty: 'Foundation', prompt: 'The commonest site of anterior epistaxis is:', options: ['Kiesselbach plexus (Little area)', 'Sphenopalatine foramen', 'Eustachian tube', 'Mastoid antrum'], answer: 0, explanation: 'Kiesselbach plexus on the anterior nasal septum is the commonest site of anterior epistaxis.', pearl: 'Assess airway, haemodynamic status and anticoagulant use in significant bleeding.'),
  MedicalQuestion(id: 'e003', subject: 'ENT', topic: 'Inner ear and vertigo', difficulty: 'Clinical', prompt: 'Brief episodes of vertigo triggered by turning in bed are most suggestive of:', options: ['Benign paroxysmal positional vertigo', 'Vestibular schwannoma', 'Acute otitis externa', 'Presbycusis'], answer: 0, explanation: 'BPPV causes brief positional episodes due to displaced otoconia. The Dix–Hallpike manoeuvre is used for posterior-canal BPPV.', pearl: 'Atypical neurological signs or continuous severe vertigo require evaluation for central causes.'),
  MedicalQuestion(id: 'd001', subject: 'Dermatology', topic: 'Vesiculobullous disorders', difficulty: 'Foundation', prompt: 'Tense subepidermal blisters in an older adult are characteristic of:', options: ['Bullous pemphigoid', 'Pemphigus vulgaris', 'Herpes zoster', 'Impetigo'], answer: 0, explanation: 'Bullous pemphigoid typically causes tense subepidermal blisters; pemphigus vulgaris causes flaccid intraepidermal blisters.', pearl: 'Direct immunofluorescence helps distinguish autoimmune blistering diseases.'),
  MedicalQuestion(id: 'd002', subject: 'Dermatology', topic: 'Papulosquamous disorders', difficulty: 'Foundation', prompt: 'Auspitz sign is classically associated with:', options: ['Psoriasis', 'Vitiligo', 'Scabies', 'Urticaria'], answer: 0, explanation: 'Auspitz sign is pinpoint bleeding after removal of scale from a psoriatic plaque.', pearl: 'It is a classic teaching sign but is not present in every patient.'),
  MedicalQuestion(id: 'd003', subject: 'Dermatology', topic: 'Infections and infestations', difficulty: 'Foundation', prompt: 'What is a common first-line topical treatment for classic scabies?', options: ['Permethrin 5% cream', 'Topical corticosteroid alone', 'Benzoyl peroxide', 'Mupirocin alone'], answer: 0, explanation: 'Permethrin 5% cream is a common first-line treatment. Treat close contacts and follow local instructions for application and environmental measures.', pearl: 'Persistent itch can continue after successful treatment; reassess for treatment failure or reinfestation.'),
  MedicalQuestion(id: 'psy001', subject: 'Psychiatry', topic: 'Schizophrenia and psychosis', difficulty: 'Foundation', prompt: 'Which antipsychotic is classically used for treatment-resistant schizophrenia with required blood monitoring?', options: ['Clozapine', 'Haloperidol', 'Chlorpromazine', 'Aripiprazole'], answer: 0, explanation: 'Clozapine is effective in treatment-resistant schizophrenia but carries a risk of severe neutropenia/agranulocytosis, requiring blood-count monitoring under applicable regulations.', pearl: 'Also monitor for myocarditis, metabolic effects, constipation and seizures.'),
  MedicalQuestion(id: 'psy002', subject: 'Psychiatry', topic: 'Anxiety and trauma disorders', difficulty: 'Foundation', prompt: 'Which medication class is commonly used as first-line pharmacotherapy for obsessive-compulsive disorder?', options: ['SSRIs', 'Stimulants', 'Typical antipsychotics alone', 'Cholinesterase inhibitors'], answer: 0, explanation: 'SSRIs are commonly first-line pharmacotherapy for OCD, often alongside exposure and response prevention therapy.', pearl: 'OCD often requires higher SSRI doses and longer trials than depression; use guideline-based prescribing.'),
  MedicalQuestion(id: 'psy003', subject: 'Psychiatry', topic: 'Organic mental disorders', difficulty: 'Clinical', prompt: 'A malnourished person with alcohol dependence has confusion, ataxia and ophthalmoplegia. Which vitamin should be given urgently?', options: ['Thiamine', 'Vitamin C', 'Vitamin K', 'Vitamin D'], answer: 0, explanation: 'The triad suggests Wernicke encephalopathy due to thiamine deficiency. Give parenteral thiamine promptly according to emergency guidance.', pearl: 'Do not delay thiamine while waiting for confirmatory tests.'),
  MedicalQuestion(id: 'an001', subject: 'Anesthesiology', topic: 'Airway management', difficulty: 'Foundation', prompt: 'What is the most reliable routine confirmation of tracheal tube placement during anaesthesia?', options: ['Sustained waveform capnography', 'Tube misting', 'Chest rise alone', 'Auscultation alone'], answer: 0, explanation: 'A sustained waveform capnography trace is the standard reliable method to confirm and continuously monitor tracheal tube placement.', pearl: 'Use a complete airway assessment and follow the difficult-airway algorithm when needed.'),
  MedicalQuestion(id: 'an002', subject: 'Anesthesiology', topic: 'General anesthesia', difficulty: 'Foundation', prompt: 'Which induction agent is classically associated with increased sympathetic tone and blood pressure?', options: ['Ketamine', 'Propofol', 'Thiopentone', 'Etomidate'], answer: 0, explanation: 'Ketamine commonly increases sympathetic activity, heart rate and blood pressure, although effects vary with patient physiology.', pearl: 'Consider contraindications and haemodynamic context; no induction drug is universally best.'),
  MedicalQuestion(id: 'an003', subject: 'Anesthesiology', topic: 'Monitoring', difficulty: 'Foundation', prompt: 'Which drug is used in the treatment of malignant hyperthermia?', options: ['Dantrolene', 'Neostigmine', 'Sugammadex', 'Atropine'], answer: 0, explanation: 'Dantrolene is the specific drug used in malignant hyperthermia, alongside immediate supportive and trigger-removal measures.', pearl: 'Recognise early, stop triggering agents and activate the institutional emergency protocol.'),
  MedicalQuestion(id: 'r001', subject: 'Radiology', topic: 'Neuroradiology', difficulty: 'Foundation', prompt: 'A biconvex hyperdense extra-axial collection on non-contrast head CT is classically:', options: ['Epidural haematoma', 'Subdural haematoma', 'Subarachnoid haemorrhage', 'Chronic infarct'], answer: 0, explanation: 'An epidural haematoma is classically lens-shaped or biconvex; a subdural haematoma is usually crescent-shaped.', pearl: 'Imaging signs must be interpreted with trauma history and clinical status.'),
  MedicalQuestion(id: 'r002', subject: 'Radiology', topic: 'Abdominal imaging', difficulty: 'Foundation', prompt: 'What is commonly the first-line imaging investigation for suspected gallstones?', options: ['Ultrasound abdomen', 'Plain abdominal radiograph', 'PET-CT', 'DEXA'], answer: 0, explanation: 'Ultrasound is the usual first-line investigation for gallbladder stones and can assess biliary dilatation.', pearl: 'Further imaging depends on suspected ductal stones and the clinical presentation.'),
  MedicalQuestion(id: 'r003', subject: 'Radiology', topic: 'Abdominal imaging', difficulty: 'Foundation', prompt: 'A classic coffee-bean appearance on abdominal radiograph is associated with:', options: ['Sigmoid volvulus', 'Acute appendicitis', 'Renal calculus', 'Pneumonia'], answer: 0, explanation: 'A massively dilated sigmoid loop can produce the coffee-bean appearance in sigmoid volvulus.', pearl: 'Assess for ischaemia or perforation; management depends on clinical stability and imaging.'),
];

const List<Flashcard> flashcardBank = [
  Flashcard(id: 'f001', subject: 'General Medicine', topic: 'Emergency and critical care', front: 'Drug of choice for anaphylaxis?', back: 'Intramuscular adrenaline (epinephrine) into the anterolateral thigh. Repeat according to the emergency protocol and clinical response.'),
  Flashcard(id: 'f002', subject: 'General Medicine', topic: 'Gastroenterology and hepatology', front: 'How can H. pylori eradication be confirmed?', back: 'Urea breath test or stool antigen test, performed at the appropriate interval after treatment and after withholding interfering medicines as recommended.'),
  Flashcard(id: 'f003', subject: 'General Medicine', topic: 'Neurology', front: 'Classic triad of normal-pressure hydrocephalus?', back: 'Gait disturbance, cognitive impairment and urinary urgency/incontinence.'),
  Flashcard(id: 'f004', subject: 'General Medicine', topic: 'Cardiology', front: 'What does IV calcium do in hyperkalaemia?', back: 'It stabilises the myocardial cell membrane. It does not lower serum potassium.'),
  Flashcard(id: 'f005', subject: 'General Medicine', topic: 'Nephrology', front: 'Why is insulin delayed in DKA when K+ is severely low?', back: 'Insulin shifts potassium into cells and can worsen hypokalaemia. Replace potassium first according to the DKA protocol.'),
  Flashcard(id: 'f006', subject: 'General Surgery', topic: 'Trauma', front: 'Parkland formula (traditional teaching)?', back: '4 mL × body weight (kg) × %TBSA burned for the first 24 hours; traditionally half is given in the first 8 hours from the time of burn. Actual resuscitation must be titrated to response and local protocol.'),
  Flashcard(id: 'f007', subject: 'General Surgery', topic: 'Hepatobiliary and pancreas', front: 'Charcot triad?', back: 'Fever, jaundice and right upper-quadrant pain; suggests acute cholangitis.'),
  Flashcard(id: 'f008', subject: 'General Surgery', topic: 'Gastrointestinal surgery', front: 'A leading cause of small bowel obstruction in adults?', back: 'Postoperative adhesions in many adult surgical populations.'),
  Flashcard(id: 'f009', subject: 'Obstetrics & Gynaecology', topic: 'Obstetric emergencies', front: 'First-line anticonvulsant for eclampsia?', back: 'Magnesium sulfate, using a recognised regimen and monitoring protocol.'),
  Flashcard(id: 'f010', subject: 'Obstetrics & Gynaecology', topic: 'Obstetric emergencies', front: 'Antidote for significant magnesium toxicity?', back: 'Calcium gluconate, with supportive care and monitoring.'),
  Flashcard(id: 'f011', subject: 'Obstetrics & Gynaecology', topic: 'Obstetric emergencies', front: 'Commonest cause of primary postpartum haemorrhage?', back: 'Uterine atony.'),
  Flashcard(id: 'f012', subject: 'Pediatrics', topic: 'Growth and development', front: 'When does social smile usually appear?', back: 'Around 6–8 weeks (approximately 2 months). Milestones have a normal range.'),
  Flashcard(id: 'f013', subject: 'Pediatrics', topic: 'Neonatology', front: 'A major viral cause of bronchiolitis?', back: 'Respiratory syncytial virus (RSV).'),
  Flashcard(id: 'f014', subject: 'Pediatrics', topic: 'Growth and development', front: 'Birth weight usually triples by?', back: 'Approximately 1 year.'),
  Flashcard(id: 'f015', subject: 'Orthopedics', topic: 'Upper limb injuries', front: 'Nerve at risk in mid-shaft humeral fracture?', back: 'Radial nerve.'),
  Flashcard(id: 'f016', subject: 'Orthopedics', topic: 'Upper limb injuries', front: 'Most commonly fractured carpal bone?', back: 'Scaphoid.'),
  Flashcard(id: 'f017', subject: 'Orthopedics', topic: 'Fracture principles', front: 'An important early warning sign of compartment syndrome?', back: 'Pain out of proportion, especially pain on passive stretch.'),
  Flashcard(id: 'f018', subject: 'Ophthalmology', topic: 'Retina', front: 'Cherry-red spot with sudden painless visual loss?', back: 'Classically central retinal artery occlusion.'),
  Flashcard(id: 'f019', subject: 'Ophthalmology', topic: 'Lens and cataract', front: 'Common cause of reversible blindness worldwide?', back: 'Cataract, when access to surgery is available.'),
  Flashcard(id: 'f020', subject: 'Ophthalmology', topic: 'Conjunctiva and cornea', front: 'Dendritic corneal ulcer?', back: 'Classically herpes simplex epithelial keratitis.'),
  Flashcard(id: 'f021', subject: 'ENT', topic: 'Nose and paranasal sinuses', front: 'Commonest site of anterior epistaxis?', back: 'Little area (Kiesselbach plexus) on the anterior nasal septum.'),
  Flashcard(id: 'f022', subject: 'ENT', topic: 'Inner ear and vertigo', front: 'Classic triad of Ménière disease?', back: 'Episodic vertigo, fluctuating sensorineural hearing loss and tinnitus (often with aural fullness).'),
  Flashcard(id: 'f023', subject: 'ENT', topic: 'External and middle ear', front: 'Negative Rinne test usually indicates?', back: 'Conductive hearing loss in the tested ear; severe sensorineural loss can cause a false-negative result.'),
  Flashcard(id: 'f024', subject: 'Dermatology', topic: 'Papulosquamous disorders', front: 'Auspitz sign?', back: 'Pinpoint bleeding after removing scale from a psoriatic plaque.'),
  Flashcard(id: 'f025', subject: 'Dermatology', topic: 'Vesiculobullous disorders', front: 'Nikolsky sign is classically positive in?', back: 'Pemphigus vulgaris (also seen in some other blistering disorders).'),
  Flashcard(id: 'f026', subject: 'Dermatology', topic: 'Infections and infestations', front: 'Common first-line topical treatment for scabies?', back: 'Permethrin 5% cream, with close-contact treatment and environmental measures as advised.'),
  Flashcard(id: 'f027', subject: 'Psychiatry', topic: 'Anxiety and trauma disorders', front: 'Common first-line medication class for OCD?', back: 'Selective serotonin reuptake inhibitors (SSRIs), often combined with exposure and response prevention.'),
  Flashcard(id: 'f028', subject: 'Psychiatry', topic: 'Schizophrenia and psychosis', front: 'Drug used for treatment-resistant schizophrenia?', back: 'Clozapine, with required blood monitoring and other safety monitoring.'),
  Flashcard(id: 'f029', subject: 'Psychiatry', topic: 'Organic mental disorders', front: 'Antidote for benzodiazepine overdose?', back: 'Flumazenil in selected cases only. It can precipitate seizures, especially in dependence or mixed overdose; supportive care is often preferred.'),
  Flashcard(id: 'f030', subject: 'Anesthesiology', topic: 'Monitoring', front: 'Drug used for malignant hyperthermia?', back: 'Dantrolene.'),
  Flashcard(id: 'f031', subject: 'Anesthesiology', topic: 'Airway management', front: 'Most reliable routine confirmation of tracheal intubation?', back: 'Sustained waveform capnography.'),
  Flashcard(id: 'f032', subject: 'Anesthesiology', topic: 'General anesthesia', front: 'Which induction agent tends to increase sympathetic tone?', back: 'Ketamine (context-dependent haemodynamic response).'),
  Flashcard(id: 'f033', subject: 'Radiology', topic: 'Neuroradiology', front: 'Biconvex hyperdensity on head CT?', back: 'Classically epidural (extradural) haematoma.'),
  Flashcard(id: 'f034', subject: 'Radiology', topic: 'Abdominal imaging', front: 'First-line imaging for suspected gallbladder stones?', back: 'Ultrasound abdomen.'),
  Flashcard(id: 'f035', subject: 'Radiology', topic: 'Abdominal imaging', front: 'Coffee-bean sign?', back: 'Classically sigmoid volvulus.'),
  Flashcard(id: 'f036', subject: 'Anatomy', topic: 'Upper limb', front: 'Nerve in the radial groove?', back: 'Radial nerve, accompanied by the profunda brachii vessels.'),
  Flashcard(id: 'f037', subject: 'Anatomy', topic: 'Neuroanatomy', front: 'Broca area lesion causes?', back: 'Non-fluent (expressive) aphasia in the dominant hemisphere.'),
  Flashcard(id: 'f038', subject: 'Physiology', topic: 'Respiratory system', front: 'Defining lung-volume feature of restrictive disease?', back: 'Reduced total lung capacity (TLC).'),
  Flashcard(id: 'f039', subject: 'Physiology', topic: 'Renal physiology', front: 'Nephron segment responsible for the largest fraction of filtered sodium reabsorption?', back: 'Proximal convoluted tubule.'),
  Flashcard(id: 'f040', subject: 'Biochemistry', topic: 'Carbohydrate metabolism', front: 'Rate-limiting regulatory enzyme of glycolysis?', back: 'Phosphofructokinase-1 (PFK-1).'),
  Flashcard(id: 'f041', subject: 'Biochemistry', topic: 'Nutrition and vitamins', front: 'Vitamin deficiency associated with Wernicke encephalopathy?', back: 'Thiamine (vitamin B1).'),
  Flashcard(id: 'f042', subject: 'Microbiology', topic: 'Bacteriology', front: 'Mechanism of beta-lactam antibiotics?', back: 'Bind penicillin-binding proteins and inhibit peptidoglycan cross-linking in the bacterial cell wall.'),
  Flashcard(id: 'f043', subject: 'Microbiology', topic: 'Immunology', front: 'Most abundant immunoglobulin in serum?', back: 'IgG.'),
  Flashcard(id: 'f044', subject: 'Forensic Medicine', topic: 'Thanatology', front: 'What produces livor mortis?', back: 'Gravitational settling of blood in dependent vessels after circulation stops.'),
  Flashcard(id: 'f045', subject: 'Community Medicine (PSM)', topic: 'Epidemiology', front: 'Incidence measures?', back: 'New cases arising in a population at risk over a specified period.'),
  Flashcard(id: 'f046', subject: 'Community Medicine (PSM)', topic: 'Screening tests', front: 'A highly sensitive test is particularly useful for?', back: 'Ruling out disease when the result is negative, in an appropriate clinical context (SnNout).'),
];

const Map<String, List<String>> curatedNotes = {
  'Cell injury and adaptation': [
    'Cell injury occurs when stress exceeds the cell’s adaptive capacity. Common causes include hypoxia/ischaemia, physical agents, chemicals/drugs, infections, immune reactions, genetic defects and nutritional imbalance.',
    'Reversible injury: cellular swelling, fatty change in selected organs, membrane blebs, loss of microvilli, mitochondrial swelling and ribosomal detachment.',
    'Irreversible injury: inability to reverse mitochondrial dysfunction and severe membrane damage. Nuclear changes are pyknosis, karyorrhexis and karyolysis.',
    'Important patterns of adaptation: hypertrophy, hyperplasia, atrophy and metaplasia. Dysplasia is disordered growth and may be premalignant; it is not itself an adaptation.',
  ],
  'Cardiology': [
    'Approach chest pain systematically: assess stability and red flags, obtain a 12-lead ECG promptly, use serial high-sensitivity cardiac troponin when indicated, and consider life-threatening alternatives such as aortic dissection and pulmonary embolism.',
    'For acute coronary syndrome, management is time-critical and depends on ECG pattern, symptom timing, bleeding risk, comorbidities and access to reperfusion. Follow current local ACS protocols.',
    'For arrhythmias, assess haemodynamic stability first. Unstable tachyarrhythmia may require synchronised cardioversion; pulseless rhythms follow the relevant resuscitation algorithm.',
    'For heart failure, define phenotype (reduced, mildly reduced or preserved EF), identify precipitating causes, assess congestion/perfusion and use guideline-directed therapy appropriate to the phenotype.',
  ],
  'Glaucoma': [
    'Glaucoma is a group of optic neuropathies characterised by progressive retinal ganglion-cell loss and optic-nerve damage. Intraocular pressure is an important modifiable risk factor, but glaucoma can occur at statistically normal pressures.',
    'Primary open-angle glaucoma is usually chronic and initially asymptomatic. Acute angle closure can cause a painful red eye, blurred vision/halos, headache, nausea, raised IOP and a mid-dilated poorly reactive pupil; it is an emergency.',
    'Assessment includes IOP measurement, optic-disc evaluation, visual-field testing, gonioscopy and corneal thickness where appropriate. No single test establishes every case.',
    'Treatment aims to reduce IOP using topical medicines, laser or surgery according to subtype, severity, progression and patient factors. Arrange ophthalmology follow-up; established nerve damage is not reversed.',
  ],
  'Nephrology': [
    'Classify kidney problems as acute or chronic, and assess volume status, urine output, medication exposure, urinalysis, electrolytes and renal imaging when indicated.',
    'AKI is commonly approached by prerenal, intrinsic renal and postrenal mechanisms. These categories guide investigation but can overlap.',
    'For hyperkalaemia, assess ECG and severity. When indicated, stabilise the myocardium with IV calcium, shift potassium intracellularly and remove potassium from the body. Recheck potassium and ECG.',
    'For acid-base disorders, identify pH, primary change, expected compensation and anion gap; then assess the clinical cause and mixed disorders.',
  ],
  'Respiratory medicine': [
    'Assess respiratory symptoms by acuity, oxygenation, work of breathing, haemodynamic status and risk factors. A normal oxygen saturation does not exclude ventilatory failure or serious disease.',
    'Obstructive physiology: reduced expiratory flow with a reduced FEV1/FVC ratio. Restriction requires reduced TLC; spirometry alone suggests but does not confirm restriction.',
    'For acute asthma/COPD exacerbation, assess severity, oxygenation, response to initial therapy and need for escalation. Use disease-specific current protocols.',
    'For suspected pulmonary embolism, estimate pre-test probability before choosing D-dimer or imaging; do not use D-dimer indiscriminately in high-probability cases.',
  ],
  'Obstetric emergencies': [
    'Obstetric emergencies require early recognition, calling for senior and multidisciplinary help, maternal stabilisation and fetal assessment when appropriate.',
    'Postpartum haemorrhage: resuscitate, quantify blood loss, identify the cause (Tone, Trauma, Tissue, Thrombin) and treat simultaneously using the local PPH protocol.',
    'Eclampsia: protect the airway, prevent injury, treat seizures with magnesium sulfate according to protocol, control severe hypertension and plan delivery after stabilisation.',
    'Shoulder dystocia: call for help, use recognised manoeuvres in sequence and avoid fundal pressure. Document events and neonatal/maternal outcomes.',
  ],
  'Trauma': [
    'Use a structured primary survey (ABCDE) with simultaneous resuscitation and treatment of immediately life-threatening conditions.',
    'Airway with cervical-spine protection, breathing, circulation/haemorrhage control, disability and exposure/environment are reassessed repeatedly.',
    'Do not delay treatment of obvious life-threatening conditions for imaging. Imaging choice depends on haemodynamic stability and injury pattern.',
    'After stabilisation, perform a secondary survey, review analgesia, tetanus status, antimicrobial indications and need for transfer or definitive surgery.',
  ],
  'Neuroanatomy': [
    'Localise before naming the disease: identify the pattern (cortical, subcortical, brainstem, cerebellar, spinal cord, root, plexus, peripheral nerve or neuromuscular junction).',
    'Record motor power, tone, reflexes, plantar response, sensory modalities, coordination, gait and cranial-nerve findings.',
    'Crossed cranial-nerve and long-tract findings suggest a brainstem lesion. A cortical lesion may produce aphasia, neglect, seizures or visual-field defects depending on site.',
    'Match vascular territory to the clinical syndrome and use urgent neuroimaging for suspected acute stroke according to local stroke pathways.',
  ],
  'Autonomic nervous system': [
    'Know receptor coupling: α1 (Gq), α2 (Gi), β1/β2/β3 (Gs), M1/M3/M5 (Gq) and M2/M4 (Gi).',
    'β1: heart and juxtaglomerular cells; β2: bronchial and selected vascular smooth muscle; α1: vascular smooth-muscle contraction; M2: cardiac slowing.',
    'For each drug, learn receptor selectivity, mechanism, clinical use, adverse effects, contraindications and important interactions.',
  ],
  'Carbohydrate metabolism': [
    'Glycolysis converts glucose to pyruvate in the cytosol and produces net ATP and NADH. Under anaerobic conditions, pyruvate can be reduced to lactate to regenerate NAD+.',
    'Key regulatory enzymes include hexokinase/glucokinase, PFK-1 and pyruvate kinase. PFK-1 is the major rate-limiting regulatory step.',
    'Link glycolysis with gluconeogenesis, glycogen metabolism, pentose-phosphate pathway and the TCA cycle; learn tissue-specific regulation and relevant deficiencies.',
  ],
};

const Map<String, List<String>> flowcharts = {
  'Cell injury and adaptation': ['Cell stress / harmful stimulus', 'Assess ATP, membranes, mitochondria and calcium', 'Reversible injury? → swelling / fatty change', 'Persistent severe injury? → membrane and mitochondrial damage', 'Cell death → necrosis or apoptosis', 'Recognise pattern and correlate with cause'],
  'Cardiology': ['Symptoms / risk assessment', 'Check ABCs, vitals and haemodynamic stability', '12-lead ECG + focused examination', 'Troponin / targeted investigations', 'Classify syndrome and rule out dangerous mimics', 'Treat according to diagnosis and current guideline', 'Reassess response, complications and secondary prevention'],
  'Glaucoma': ['Symptoms + risk factors', 'Visual acuity, pupil and slit-lamp examination', 'Measure IOP + inspect optic nerve', 'Gonioscopy: open or closed angle?', 'Visual field / OCT and baseline severity', 'Lower IOP: drops / laser / surgery as indicated', 'Monitor progression and adherence'],
  'Nephrology': ['Creatinine / urine output change', 'Assess volume, perfusion and medications', 'Urinalysis + electrolytes + renal imaging if indicated', 'Prerenal vs intrinsic vs postrenal framework', 'Treat cause and complications', 'Monitor renal function, urine output and electrolytes'],
  'Respiratory medicine': ['Breathlessness / cough / chest symptoms', 'Assess airway, work of breathing, SpO2 and stability', 'Focused history + examination', 'Choose CXR / ECG / bloods / PFT / CT as indicated', 'Classify obstructive, restrictive, vascular or parenchymal pattern', 'Treat cause and reassess response'],
  'Obstetric emergencies': ['Recognise maternal / fetal emergency', 'Call for help + ABC stabilisation', 'Identify specific emergency and cause', 'Start protocol-based definitive treatment', 'Continuous reassessment and fetal evaluation', 'Document, debrief and plan follow-up'],
  'Trauma': ['Scene safety + primary survey', 'A: airway + cervical spine', 'B: breathing and immediate chest threats', 'C: circulation + haemorrhage control', 'D: disability / neurological status', 'E: exposure + prevent hypothermia', 'Secondary survey + definitive care'],
  'Neuroanatomy': ['Define symptoms and time course', 'Examine cranial nerves and long tracts', 'Localise: cortex / brainstem / cord / root / nerve / NMJ / muscle', 'Identify vascular or anatomical territory', 'Select urgent imaging / electrodiagnostic tests', 'Correlate and formulate differential diagnosis'],
  'Autonomic nervous system': ['Identify receptor subtype', 'Recall G-protein coupling', 'Predict second messenger / tissue response', 'Match agonist or antagonist', 'Apply to clinical use and adverse effects'],
  'Carbohydrate metabolism': ['Glucose entry into cell', 'Glycolysis in cytosol', 'Pyruvate → acetyl-CoA (aerobic) or lactate (anaerobic)', 'TCA cycle + oxidative phosphorylation', 'Regulation by energy state and hormones', 'Integrate with glycogen and gluconeogenesis'],
};

// -----------------------------------------------------------------------------
// LOCAL PERSISTENCE: progress, bookmarks, tasks and personal notes.
// -----------------------------------------------------------------------------

class StudyTask {
  final String id;
  final String title;
  final bool done;
  const StudyTask({required this.id, required this.title, this.done = false});
  StudyTask copyWith({String? title, bool? done}) => StudyTask(id: id, title: title ?? this.title, done: done ?? this.done);
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};
  factory StudyTask.fromJson(Map<String, dynamic> json) => StudyTask(id: json['id'] as String, title: json['title'] as String, done: json['done'] as bool? ?? false);
}

class StudyStore extends ChangeNotifier {
  StudyStore._();
  static final StudyStore instance = StudyStore._();
  SharedPreferences? _prefs;
  final Set<String> bookmarks = {};
  final List<StudyTask> tasks = [];
  final List<Map<String, dynamic>> attempts = [];
  String personalNote = '';
  bool ready = false;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    bookmarks.addAll(_prefs!.getStringList('bookmarks') ?? []);
    personalNote = _prefs!.getString('personal_note') ?? '';
    final taskRaw = _prefs!.getString('tasks_json');
    if (taskRaw != null) {
      try {
        for (final item in (jsonDecode(taskRaw) as List)) {
          tasks.add(StudyTask.fromJson(Map<String, dynamic>.from(item as Map)));
        }
      } catch (_) {
        tasks.clear();
      }
    }
    final attemptRaw = _prefs!.getString('attempts_json');
    if (attemptRaw != null) {
      try {
        for (final item in (jsonDecode(attemptRaw) as List)) {
          attempts.add(Map<String, dynamic>.from(item as Map));
        }
      } catch (_) {
        attempts.clear();
      }
    }
    if (tasks.isEmpty) {
      tasks.addAll([
        StudyTask(id: 't1', title: 'Revise one difficult topic'),
        StudyTask(id: 't2', title: 'Solve today’s daily MCQs'),
        StudyTask(id: 't3', title: 'Review incorrect answers'),
      ]);
      await _saveTasks();
    }
    ready = true;
    notifyListeners();
  }

  bool isBookmarked(String id) => bookmarks.contains(id);
  Future<void> toggleBookmark(String id) async {
    if (!bookmarks.add(id)) bookmarks.remove(id);
    await _prefs?.setStringList('bookmarks', bookmarks.toList());
    notifyListeners();
  }

  Future<void> recordAttempt(MedicalQuestion question, int selected) async {
    attempts.add({
      'id': question.id,
      'subject': question.subject,
      'topic': question.topic,
      'correct': selected == question.answer,
      'date': DateTime.now().toIso8601String(),
    });
    // Keep a manageable local history while preserving long-term totals.
    if (attempts.length > 5000) attempts.removeRange(0, attempts.length - 5000);
    await _prefs?.setString('attempts_json', jsonEncode(attempts));
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    tasks.add(StudyTask(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title));
    await _saveTasks();
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index >= 0) tasks[index] = tasks[index].copyWith(done: !tasks[index].done);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> _saveTasks() async {
    await _prefs?.setString('tasks_json', jsonEncode(tasks.map((t) => t.toJson()).toList()));
  }
  Future<void> savePersonalNote(String value) async {
    personalNote = value;
    await _prefs?.setString('personal_note', value);
    notifyListeners();
  }

  int get totalAnswered => attempts.length;
  int get totalCorrect => attempts.where((a) => a['correct'] == true).length;
  int get accuracy => totalAnswered == 0 ? 0 : (totalCorrect * 100 / totalAnswered).round();
  int countForSubject(String subject) => attempts.where((a) => a['subject'] == subject).length;
  int correctForSubject(String subject) => attempts.where((a) => a['subject'] == subject && a['correct'] == true).length;
}

// -----------------------------------------------------------------------------
// APP SHELL AND SHARED UI
// -----------------------------------------------------------------------------

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [HomePage(), LearnPage(), PracticePage(), PlannerPage(), ProgressPage()];
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: IndexedStack(index: index, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'Learn'),
            NavigationDestination(icon: Icon(Icons.quiz_rounded), label: 'Practice'),
            NavigationDestination(icon: Icon(Icons.calendar_month_rounded), label: 'Planner'),
            NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Progress'),
          ],
        ),
      );
}

class PagePadding extends StatelessWidget {
  final List<Widget> children;
  const PagePadding({super.key, required this.children});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 28), children: children);
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;
  const SectionTitle(this.title, {super.key, this.action, this.onTap});
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink))),
        if (action != null) TextButton(onPressed: onTap, child: Text(action!, style: const TextStyle(color: accent, fontWeight: FontWeight.w800))),
      ]);
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const FeatureCard({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: accent.withOpacity(.14), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: ink)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: muted, fontSize: 12))])),
              const Icon(Icons.chevron_right_rounded, color: muted),
            ]),
          ),
        ),
      );
}

void push(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: StudyStore.instance,
        builder: (context, _) {
          final store = StudyStore.instance;
          final today = DateTime.now();
          return PagePadding(children: [
            Row(children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: accent.withOpacity(.18), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.medical_services_rounded, color: ink)),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('MEDACE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)), Text('Your medical learning workspace', style: TextStyle(color: muted, fontSize: 11))])),
              IconButton(onPressed: () => push(context, const PersonalNotesPage()), icon: const Icon(Icons.note_alt_outlined)),
            ]),
            const SizedBox(height: 22),
            Text(greeting(), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('${weekday(today.weekday)}, ${today.day} ${month(today.month)} ${today.year} • Keep building strong concepts.', style: const TextStyle(color: muted)),
            const SizedBox(height: 18),
            Card(child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [
              _Metric(value: '${store.totalAnswered}', label: 'Answered'),
              _Metric(value: '${store.accuracy}%', label: 'Accuracy'),
              _Metric(value: '${store.bookmarks.length}', label: 'Saved'),
            ]))),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => push(context, DailyQuizPage()),
              child: Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(20)), child: Row(children: [
                const CircleAvatar(backgroundColor: accent, child: Icon(Icons.today_rounded, color: ink)),
                const SizedBox(width: 12),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('DAILY CHALLENGE', style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1.2)), SizedBox(height: 4), Text('10 questions • Fresh daily selection', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)), Text('A date-based selection from your offline question bank.', style: TextStyle(color: Colors.white70, fontSize: 11))])),
                const Icon(Icons.arrow_forward_ios_rounded, color: accent, size: 16),
              ])),
            ),
            const SizedBox(height: 22),
            const SectionTitle('Quick access'),
            const SizedBox(height: 8),
            GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.45, children: [
              _QuickTile(icon: Icons.style_rounded, title: 'Flashcards', subtitle: '${flashcardBank.length} recall cards', onTap: () => push(context, const FlashcardsPage())),
              _QuickTile(icon: Icons.account_tree_rounded, title: 'Flowcharts', subtitle: 'Topic learning maps', onTap: () => push(context, const FlowchartLibraryPage())),
              _QuickTile(icon: Icons.bookmark_rounded, title: 'Bookmarks', subtitle: 'Saved questions and cards', onTap: () => push(context, const BookmarksPage())),
              _QuickTile(icon: Icons.search_rounded, title: 'Study assistant', subtitle: 'Search offline content', onTap: () => push(context, const StudyAssistantPage())),
            ]),
            const SizedBox(height: 12),
            FeatureCard(icon: Icons.refresh_rounded, title: 'Spaced repetition review', subtitle: 'Revisit questions you previously answered incorrectly', onTap: () => push(context, const ReviewDuePage())),
            FeatureCard(icon: Icons.medical_information_rounded, title: 'Clinical case simulator', subtitle: 'Work through clinical reasoning cases', onTap: () => push(context, const ClinicalCasesPage())),
            FeatureCard(icon: Icons.medication_liquid_rounded, title: 'Drug reference', subtitle: 'Mechanisms, uses, adverse effects and cautions', onTap: () => push(context, const DrugReferencePage())),
            FeatureCard(icon: Icons.calculate_rounded, title: 'Medical calculators', subtitle: 'Common educational clinical calculations', onTap: () => push(context, const MedicalCalculatorsPage())),
            FeatureCard(icon: Icons.visibility_rounded, title: 'Visual learning lab', subtitle: 'Schematic ECG, imaging and anatomy revision', onTap: () => push(context, const VisualLearningPage())),
            FeatureCard(icon: Icons.assignment_turned_in_rounded, title: 'Mock examination', subtitle: 'Timed mixed-subject practice session', onTap: () => push(context, const MockExamPage())),
            FeatureCard(icon: Icons.backup_rounded, title: 'Backup and export', subtitle: 'Export your local progress and notes as JSON text', onTap: () => push(context, const BackupPage())),
            const SizedBox(height: 22),
            SectionTitle('Continue learning', action: 'VIEW ALL', onTap: () => push(context, const AllSubjectsPage())),
            ...['General Medicine', 'Pathology', 'Pharmacology', 'Anatomy'].map((s) => _SubjectProgressTile(subject: s, onTap: () => push(context, SubjectPage(subject: s)))),
          ]);
        },
      );
}

String greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning 👋';
  if (hour < 17) return 'Good afternoon 👋';
  return 'Good evening 👋';
}
String weekday(int n) => const ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][n];
String month(int n) => const ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][n];

class _Metric extends StatelessWidget {
  final String value;
  final String label;
  const _Metric({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Expanded(child: Column(children: [Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ink)), const SizedBox(height: 3), Text(label, style: const TextStyle(color: muted, fontSize: 11))]));
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _QuickTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: Padding(padding: const EdgeInsets.all(13), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: accent, size: 23), const SizedBox(height: 9), Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(subtitle, style: const TextStyle(color: muted, fontSize: 11))]))));
}

class _SubjectProgressTile extends StatelessWidget {
  final String subject;
  final VoidCallback onTap;
  const _SubjectProgressTile({required this.subject, required this.onTap});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: StudyStore.instance, builder: (context, _) {
        final store = StudyStore.instance;
        final total = store.countForSubject(subject);
        final correct = store.correctForSubject(subject);
        final value = total == 0 ? 0.0 : correct / total;
        return Card(child: ListTile(onTap: onTap, title: Text(subject, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Padding(padding: const EdgeInsets.only(top: 7), child: LinearProgressIndicator(value: value, minHeight: 5, borderRadius: BorderRadius.circular(8))), trailing: Text('$total done', style: const TextStyle(color: muted, fontSize: 11))));
      });
}

// -----------------------------------------------------------------------------
// LEARN LIBRARY + TOPIC PAGES
// -----------------------------------------------------------------------------

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});
  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final entries = subjectTopics.entries.where((e) => e.key.toLowerCase().contains(query.toLowerCase()) || e.value.any((t) => t.toLowerCase().contains(query.toLowerCase()))).toList();
    return PagePadding(children: [
      const Text('Subject library', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      const Text('19 MBBS subject areas • Open a subject, then choose any topic.', style: TextStyle(color: muted)),
      const SizedBox(height: 15),
      TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search subjects or topics')),
      const SizedBox(height: 14),
      FeatureCard(icon: Icons.style_rounded, title: 'Flashcard library', subtitle: 'Review all available recall cards', onTap: () => push(context, const FlashcardsPage())),
      FeatureCard(icon: Icons.account_tree_rounded, title: 'Flowchart library', subtitle: 'Browse topic learning pathways', onTap: () => push(context, const FlowchartLibraryPage())),
      FeatureCard(icon: Icons.bookmark_rounded, title: 'Saved bookmarks', subtitle: 'Return to important questions and cards', onTap: () => push(context, const BookmarksPage())),
      FeatureCard(icon: Icons.refresh_rounded, title: 'Spaced repetition', subtitle: 'Review missed questions and reinforce weak areas', onTap: () => push(context, const ReviewDuePage())),
      FeatureCard(icon: Icons.visibility_rounded, title: 'Visual learning lab', subtitle: 'Schematic ECG, imaging and anatomy revision', onTap: () => push(context, const VisualLearningPage())),
      FeatureCard(icon: Icons.medication_liquid_rounded, title: 'Drug reference', subtitle: 'Quick pharmacology lookup', onTap: () => push(context, const DrugReferencePage())),
      const SizedBox(height: 15),
      ...entries.map((e) => Card(child: ExpansionTile(
            title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text('${e.value.length} topic groups • ${questionBank.where((q) => q.subject == e.key).length} questions in current pack', style: const TextStyle(fontSize: 11, color: muted)),
            children: e.value.map((topic) => ListTile(dense: true, title: Text(topic, style: const TextStyle(fontSize: 13)), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => push(context, TopicPage(subject: e.key, topic: topic)))).toList(),
          ))),
      const Padding(padding: EdgeInsets.only(top: 12), child: Text('Coverage note: the subject/topic map is a broad curriculum framework. The current bundled content is a starter pack, not a complete textbook or a verified exhaustive NEET PG/PYQ database.', style: TextStyle(color: muted, fontSize: 11, height: 1.4))),
    ]);
  }
}

class AllSubjectsPage extends StatelessWidget {
  const AllSubjectsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('All subjects')),
        body: ListView(children: subjectTopics.keys.map((s) => ListTile(
          title: Text(s),
          subtitle: Text('${subjectTopics[s]!.length} topic groups'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => push(context, SubjectPage(subject: s)),
        )).toList()),
      );
}

class SubjectPage extends StatelessWidget {
  final String subject;
  const SubjectPage({super.key, required this.subject});
  @override
  Widget build(BuildContext context) {
    final topics = subjectTopics[subject] ?? const <String>[];
    return Scaffold(appBar: AppBar(title: Text(subject)), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text('${topics.length} topic groups', style: const TextStyle(color: muted)),
      const SizedBox(height: 12),
      FeatureCard(icon: Icons.style_rounded, title: 'Flashcards', subtitle: 'Cards tagged to $subject', onTap: () => push(context, FlashcardsPage(initialSubject: subject))),
      FeatureCard(icon: Icons.quiz_rounded, title: 'Practice questions', subtitle: 'Start a topic-filtered test', onTap: () => push(context, PracticePage(initialSubject: subject))),
      ...topics.map((topic) => Card(child: ListTile(
        title: Text(topic),
        subtitle: Text('${questionBank.where((q) => q.subject == subject && q.topic == topic).length} questions • ${flashcardBank.where((f) => f.subject == subject && f.topic == topic).length} cards', style: const TextStyle(color: muted, fontSize: 11)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => push(context, TopicPage(subject: subject, topic: topic)),
      ))),
    ]));
  }
}

class TopicPage extends StatelessWidget {
  final String subject;
  final String topic;
  const TopicPage({super.key, required this.subject, required this.topic});
  @override
  Widget build(BuildContext context) {
    final notes = curatedNotes[topic] ?? [
      'Use this page as the structured study record for $topic. Start with definitions, classification and normal anatomy/physiology before moving to mechanisms and clinical application.',
      'Build the topic under these headings: causes/risk factors, pathophysiology, clinical features, investigations, diagnosis/differentials, management, complications and prevention/follow-up.',
      'For exam preparation, add key criteria, drug choices with contraindications, image findings, important values, common clinical scenarios and frequently confused differentials.',
      'This topic does not yet have a fully authored topic-specific content pack in the bundled version. The topic map and study tools work, but these prompts are not a substitute for verified topic notes.',
    ];
    final questions = questionBank.where((q) => q.subject == subject && q.topic == topic).toList();
    final cards = flashcardBank.where((f) => f.subject == subject && f.topic == topic).toList();
    return Scaffold(appBar: AppBar(title: Text(topic)), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text(subject.toUpperCase(), style: const TextStyle(color: accent, letterSpacing: 1.3, fontWeight: FontWeight.w900, fontSize: 11)),
      const SizedBox(height: 7), Text(topic, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _CountChip(icon: Icons.quiz_outlined, label: '${questions.length} MCQs'),
        _CountChip(icon: Icons.style_outlined, label: '${cards.length} flashcards'),
      ]),
      const SizedBox(height: 15),
      FeatureCard(icon: Icons.account_tree_rounded, title: 'Open flowchart', subtitle: 'Visual learning sequence for this topic', onTap: () => push(context, FlowchartPage(topic: topic))),
      if (questions.isNotEmpty) FeatureCard(icon: Icons.quiz_rounded, title: 'Practice this topic', subtitle: '${questions.length} available question(s)', onTap: () => push(context, QuizPage(questions: questions, title: topic))),
      if (cards.isNotEmpty) FeatureCard(icon: Icons.style_rounded, title: 'Revise flashcards', subtitle: '${cards.length} available card(s)', onTap: () => push(context, FlashcardsPage(initialSubject: subject, initialTopic: topic))),
      const SizedBox(height: 14),
      const SectionTitle('Core notes and study headings'),
      ...notes.asMap().entries.map((e) => _NotePanel(number: e.key + 1, text: e.value)),
      const SectionTitle('Complete the topic checklist'),
      const _ChecklistLine(text: 'Definition and classification'),
      const _ChecklistLine(text: 'Aetiology, risk factors and pathophysiology'),
      const _ChecklistLine(text: 'Clinical features and examination'),
      const _ChecklistLine(text: 'Investigations and diagnostic criteria'),
      const _ChecklistLine(text: 'Differential diagnosis and clinical approach'),
      const _ChecklistLine(text: 'Management, complications and follow-up'),
      const Padding(padding: EdgeInsets.only(top: 10), child: Text('Educational content only. Verify clinical decisions and drug regimens against current guidelines, local protocols and standard references.', style: TextStyle(color: muted, fontSize: 11, height: 1.4))),
    ]));
  }
}

class _CountChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CountChip({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Chip(avatar: Icon(icon, size: 15), label: Text(label));
}

class _NotePanel extends StatelessWidget {
  final int number;
  final String text;
  const _NotePanel({required this.number, required this.text});
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [CircleAvatar(radius: 13, backgroundColor: accent.withOpacity(.2), child: Text('$number', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))), const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(height: 1.5, fontSize: 13)))])));
}

class _ChecklistLine extends StatelessWidget {
  final String text;
  const _ChecklistLine({required this.text});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [const Icon(Icons.check_box_outline_blank, color: muted, size: 18), const SizedBox(width: 9), Expanded(child: Text(text, style: const TextStyle(fontSize: 13)))]));
}

// -----------------------------------------------------------------------------
// FLOWCHARTS: all topics open a map; curated topics have specific sequences.
// -----------------------------------------------------------------------------

class FlowchartLibraryPage extends StatelessWidget {
  const FlowchartLibraryPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flowchart library')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: subjectTopics.entries.expand((e) => e.value.map((topic) => Card(child: ListTile(
            leading: const Icon(Icons.account_tree_rounded, color: accent),
            title: Text(topic, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(e.key, style: const TextStyle(color: muted, fontSize: 11)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => push(context, FlowchartPage(topic: topic)),
          )))).toList(),
        ),
      );
}

class FlowchartPage extends StatelessWidget {
  final String topic;
  const FlowchartPage({super.key, required this.topic});
  @override
  Widget build(BuildContext context) {
    final steps = flowcharts[topic] ?? [
      'Define the topic and establish normal anatomy / physiology',
      'Classify the condition or concept',
      'Identify causes, risk factors and pathophysiology',
      'Connect mechanisms to clinical features and examination',
      'Choose investigations and apply diagnostic criteria',
      'Compare differentials and select management principles',
      'Review complications, prevention and follow-up',
    ];
    final specific = flowcharts.containsKey(topic);
    return Scaffold(appBar: AppBar(title: const Text('Topic flowchart')), body: ListView(padding: const EdgeInsets.all(20), children: [
      Text(topic, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6), Text(specific ? 'Topic-specific learning pathway' : 'Structured study pathway template', style: const TextStyle(color: muted)),
      const SizedBox(height: 18),
      ...List.generate(steps.length, (i) => Column(children: [
        Container(width: double.infinity, padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: i == 0 || i == steps.length - 1 ? ink : panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: accent.withOpacity(.35))), child: Row(children: [CircleAvatar(radius: 14, backgroundColor: i == 0 || i == steps.length - 1 ? accent : accent.withOpacity(.2), child: Text('${i + 1}', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 11))), const SizedBox(width: 11), Expanded(child: Text(steps[i], style: TextStyle(color: i == 0 || i == steps.length - 1 ? Colors.white : ink, fontWeight: FontWeight.w700, height: 1.35)))])),
        if (i != steps.length - 1) const Padding(padding: EdgeInsets.symmetric(vertical: 5), child: Icon(Icons.arrow_downward_rounded, color: accent)),
      ])),
      const SizedBox(height: 12),
      if (!specific) const Text('This is a study-structure flow, not a verified clinical management algorithm. Topic-specific flowcharts need authored content for each subject subtopic.', style: TextStyle(color: muted, fontSize: 11, height: 1.4)),
    ]));
  }
}

// -----------------------------------------------------------------------------
// QUESTION PRACTICE AND DAILY ROTATION
// -----------------------------------------------------------------------------

class MedicalQuestion {
  final String id, subject, topic, difficulty, prompt, explanation, pearl;
  final List<String> options;
  final int answer;
  const MedicalQuestion({required this.id, required this.subject, required this.topic, required this.difficulty, required this.prompt, required this.options, required this.answer, required this.explanation, required this.pearl});
}

class QuizPage extends StatefulWidget {
  final List<MedicalQuestion> questions;
  final String title;
  const QuizPage({super.key, required this.questions, this.title = 'Practice test'});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int index = 0;
  int? selected;
  bool revealed = false;
  int correct = 0;
  bool completed = false;

  void advance() {
    if (index < widget.questions.length - 1) {
      setState(() { index++; selected = null; revealed = false; });
    } else {
      setState(() => completed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) return Scaffold(appBar: AppBar(title: Text(widget.title)), body: const Center(child: Text('No questions are available for this selection yet.')));
    if (completed) return Scaffold(appBar: AppBar(title: Text(widget.title)), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.emoji_events_rounded, size: 56, color: accent), const SizedBox(height: 12), const Text('Test completed', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)), const SizedBox(height: 8), Text('$correct / ${widget.questions.length} correct  •  ${(correct * 100 / widget.questions.length).round()}% accuracy', style: const TextStyle(color: muted)), const SizedBox(height: 18), FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))]))));
    final q = widget.questions[index];
    return Scaffold(appBar: AppBar(title: Text(widget.title)), body: ListView(padding: const EdgeInsets.all(18), children: [
      Row(children: [Expanded(child: Text('${q.subject.toUpperCase()} • ${q.topic}', style: const TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 11))), Text('${index + 1}/${widget.questions.length}', style: const TextStyle(color: muted, fontWeight: FontWeight.w700))]),
      const SizedBox(height: 10), LinearProgressIndicator(value: (index + (revealed ? 1 : 0)) / widget.questions.length, minHeight: 6, borderRadius: BorderRadius.circular(10)),
      const SizedBox(height: 18),
      Chip(label: Text(q.difficulty), visualDensity: VisualDensity.compact, backgroundColor: accent.withOpacity(.14)),
      const SizedBox(height: 8), Text(q.prompt, style: const TextStyle(fontSize: 19, height: 1.4, fontWeight: FontWeight.w800)),
      const SizedBox(height: 18),
      ...List.generate(q.options.length, (i) {
        final isAnswer = i == q.answer;
        final isChosen = i == selected;
        Color? fill;
        Color border = Colors.black.withOpacity(.06);
        if (revealed && isAnswer) { fill = Colors.green.shade100; border = Colors.green; }
        else if (revealed && isChosen && !isAnswer) { fill = Colors.red.shade100; border = Colors.red; }
        else if (isChosen) { fill = accent.withOpacity(.18); border = accent; }
        return Card(color: fill ?? panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: border, width: 1.3)), child: InkWell(borderRadius: BorderRadius.circular(14), onTap: revealed ? null : () => setState(() => selected = i), child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [Expanded(child: Text('${String.fromCharCode(65 + i)}. ${q.options[i]}', style: const TextStyle(fontWeight: FontWeight.w600))), if (revealed && isAnswer) const Icon(Icons.check_circle, color: Colors.green), if (revealed && isChosen && !isAnswer) const Icon(Icons.cancel, color: Colors.red)]))));
      }),
      if (revealed) ...[
        const SizedBox(height: 10),
        Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(selected == q.answer ? 'Correct' : 'Incorrect • Correct answer: ${q.options[q.answer]}', style: TextStyle(fontWeight: FontWeight.w900, color: selected == q.answer ? Colors.green.shade800 : Colors.red.shade800)), const SizedBox(height: 9), const Text('Explanation', style: TextStyle(color: accent, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(q.explanation, style: const TextStyle(height: 1.45)), const SizedBox(height: 10), const Text('Exam pearl', style: TextStyle(color: accent, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(q.pearl, style: const TextStyle(height: 1.45)), const SizedBox(height: 10), Align(alignment: Alignment.centerRight, child: IconButton(onPressed: () => StudyStore.instance.toggleBookmark(q.id), icon: AnimatedBuilder(animation: StudyStore.instance, builder: (_, __) => Icon(StudyStore.instance.isBookmarked(q.id) ? Icons.bookmark : Icons.bookmark_border, color: accent)), tooltip: 'Save question'))]))),
      ],
      const SizedBox(height: 14),
      FilledButton(onPressed: !revealed && selected == null ? null : () async {
        if (!revealed) {
          await StudyStore.instance.recordAttempt(q, selected!);
          setState(() { revealed = true; if (selected == q.answer) correct++; });
        } else {
          advance();
        }
      }, child: Text(revealed ? (index == widget.questions.length - 1 ? 'See results' : 'Next question') : 'Check answer')),
    ]));
  }
}

class DailyQuizPage extends StatelessWidget {
  DailyQuizPage({super.key});
  List<MedicalQuestion> get dailyQuestions {
    final now = DateTime.now();
    final key = now.year * 10000 + now.month * 100 + now.day;
    final list = List<MedicalQuestion>.from(questionBank)..shuffle(Random(key));
    return list.take(min(10, list.length)).toList();
  }
  @override
  Widget build(BuildContext context) {
    final questions = dailyQuestions;
    return QuizPage(questions: questions, title: 'Daily challenge • ${DateTime.now().day}/${DateTime.now().month}');
  }
}

class PracticePage extends StatefulWidget {
  final String? initialSubject;
  const PracticePage({super.key, this.initialSubject});
  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  String subject = 'All subjects';
  String topic = 'All topics';
  String difficulty = 'All levels';
  int count = 20;
  @override
  void initState() { super.initState(); subject = widget.initialSubject ?? 'All subjects'; }
  List<String> get availableTopics {
    if (subject == 'All subjects') return questionBank.map((q) => q.topic).toSet().toList()..sort();
    return questionBank.where((q) => q.subject == subject).map((q) => q.topic).toSet().toList()..sort();
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Practice arena')), body: PagePadding(children: [
    const Text('Practice arena', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
    const SizedBox(height: 5), const Text('Build a test by subject, topic and difficulty.', style: TextStyle(color: muted)),
    const SizedBox(height: 18),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('CUSTOM TEST', style: TextStyle(color: accent, fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 11)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: subject, isExpanded: true, decoration: const InputDecoration(labelText: 'Subject'), items: ['All subjects', ...subjectTopics.keys].map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() { subject = v!; topic = 'All topics'; })),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: topic, isExpanded: true, decoration: const InputDecoration(labelText: 'Topic'), items: ['All topics', ...availableTopics].map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() => topic = v!)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: difficulty, decoration: const InputDecoration(labelText: 'Difficulty'), items: ['All levels', 'Foundation', 'Clinical'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => difficulty = v!)),
      const SizedBox(height: 12),
      Text('Question count: $count', style: const TextStyle(fontWeight: FontWeight.w700)),
      Slider(value: count.toDouble(), min: 5, max: 50, divisions: 9, label: '$count', onChanged: (v) => setState(() => count = v.round())),
      const SizedBox(height: 6),
      FilledButton.icon(onPressed: () {
        var list = questionBank.where((q) => (subject == 'All subjects' || q.subject == subject) && (topic == 'All topics' || q.topic == topic) && (difficulty == 'All levels' || q.difficulty == difficulty)).toList();
        list.shuffle();
        if (list.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No questions match this filter yet. Try another subject or topic.')));
        } else {
          push(context, QuizPage(questions: list.take(min(count, list.length)).toList(), title: 'Custom test'));
        }
      }, icon: const Icon(Icons.play_arrow_rounded), label: const Text('Start test')),
    ]))),
    FeatureCard(icon: Icons.today_rounded, title: 'Daily challenge', subtitle: 'New date-based selection from the question bank', onTap: () => push(context, DailyQuizPage())),
    FeatureCard(icon: Icons.refresh_rounded, title: 'Spaced repetition review', subtitle: 'Focus on previously missed questions', onTap: () => push(context, const ReviewDuePage())),
    FeatureCard(icon: Icons.assignment_turned_in_rounded, title: 'Timed mock examination', subtitle: 'Mixed-subject exam simulation', onTap: () => push(context, const MockExamPage())),
    FeatureCard(icon: Icons.medical_information_rounded, title: 'Clinical case simulator', subtitle: 'Clinical reasoning practice', onTap: () => push(context, const ClinicalCasesPage())),
    FeatureCard(icon: Icons.bookmark_rounded, title: 'Saved review', subtitle: 'Open bookmarked questions and flashcards', onTap: () => push(context, const BookmarksPage())),
    const SizedBox(height: 12),
    const Text('Question-bank note: the bundled bank is an initial set and does not contain every past examination question. Add vetted items to questionBank to expand the practice engine.', style: TextStyle(color: muted, fontSize: 11, height: 1.4)),
  ]));
}

// -----------------------------------------------------------------------------
// FLASHCARDS + BOOKMARKS
// -----------------------------------------------------------------------------

class Flashcard {
  final String id, subject, topic, front, back;
  const Flashcard({required this.id, required this.subject, required this.topic, required this.front, required this.back});
}

class FlashcardsPage extends StatefulWidget {
  final String? initialSubject;
  final String? initialTopic;
  const FlashcardsPage({super.key, this.initialSubject, this.initialTopic});
  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  String subject = 'All subjects';
  String topic = 'All topics';
  int index = 0;
  bool flipped = false;
  @override
  void initState() { super.initState(); subject = widget.initialSubject ?? 'All subjects'; topic = widget.initialTopic ?? 'All topics'; }
  List<Flashcard> get visible => flashcardBank.where((f) => (subject == 'All subjects' || f.subject == subject) && (topic == 'All topics' || f.topic == topic)).toList();
  @override
  Widget build(BuildContext context) {
    final cards = visible;
    final safeIndex = cards.isEmpty ? 0 : index.clamp(0, cards.length - 1).toInt();
    final card = cards.isEmpty ? null : cards[safeIndex];
    return Scaffold(appBar: AppBar(title: const Text('Flashcards')), body: ListView(padding: const EdgeInsets.all(18), children: [
      DropdownButtonFormField<String>(value: subject, isExpanded: true, decoration: const InputDecoration(labelText: 'Subject filter'), items: ['All subjects', ...subjectTopics.keys].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() { subject = v!; topic = 'All topics'; index = 0; flipped = false; })),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: topic, isExpanded: true, decoration: const InputDecoration(labelText: 'Topic filter'), items: ['All topics', ...cards.map((c) => c.topic).toSet().toList()].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() { topic = v!; index = 0; flipped = false; })),
      const SizedBox(height: 18),
      if (card == null) const Center(child: Padding(padding: EdgeInsets.all(30), child: Text('No cards match this filter.')))
      else ...[
        Text('${safeIndex + 1} / ${cards.length} • ${card.subject} · ${card.topic}', style: const TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 12),
        GestureDetector(onTap: () => setState(() => flipped = !flipped), child: Container(minHeight: 270, padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(24)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(flipped ? Icons.lightbulb_rounded : Icons.style_rounded, color: accent, size: 30), const SizedBox(height: 18), Text(flipped ? 'ANSWER' : 'QUESTION', style: const TextStyle(color: accent, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w900)), const SizedBox(height: 15), Text(flipped ? card.back : card.front, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 19, height: 1.45, fontWeight: FontWeight.w700)), const SizedBox(height: 20), const Text('Tap card to flip', style: TextStyle(color: Colors.white54, fontSize: 11))]))),
        const SizedBox(height: 14),
        AnimatedBuilder(animation: StudyStore.instance, builder: (_, __) => OutlinedButton.icon(onPressed: () => StudyStore.instance.toggleBookmark(card.id), icon: Icon(StudyStore.instance.isBookmarked(card.id) ? Icons.bookmark : Icons.bookmark_border), label: Text(StudyStore.instance.isBookmarked(card.id) ? 'Saved' : 'Save card'))),
        Row(children: [Expanded(child: OutlinedButton(onPressed: safeIndex == 0 ? null : () => setState(() { index--; flipped = false; }), child: const Text('Previous')),), const SizedBox(width: 10), Expanded(child: FilledButton(onPressed: safeIndex == cards.length - 1 ? null : () => setState(() { index++; flipped = false; }), child: const Text('Next')))]),
      ],
      const SizedBox(height: 12),
      Text('Available cards in this starter pack: ${flashcardBank.length}. Add more Flashcard entries to flashcardBank; filters and navigation update automatically.', style: const TextStyle(color: muted, fontSize: 11, height: 1.4)),
    ]));
  }
}

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: StudyStore.instance, builder: (context, _) {
        final savedIds = StudyStore.instance.bookmarks;
        final qs = questionBank.where((q) => savedIds.contains(q.id)).toList();
        final fs = flashcardBank.where((f) => savedIds.contains(f.id)).toList();
        return Scaffold(appBar: AppBar(title: const Text('Bookmarks')), body: ListView(padding: const EdgeInsets.all(16), children: [
          Text('${savedIds.length} saved item(s)', style: const TextStyle(color: muted)),
          const SizedBox(height: 12),
          const SectionTitle('Saved questions'),
          if (qs.isEmpty) const Text('No saved questions yet. Save a question from its explanation screen.', style: TextStyle(color: muted)),
          ...qs.map((q) => Card(child: ListTile(
            title: Text(q.prompt, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text('${q.subject} • ${q.topic}'),
            onTap: () => push(context, QuizPage(questions: [q], title: 'Saved question')),
          ))),
          const SizedBox(height: 14), const SectionTitle('Saved flashcards'),
          if (fs.isEmpty) const Text('No saved flashcards yet. Save a card while revising.', style: TextStyle(color: muted)),
          ...fs.map((f) => Card(child: ListTile(
            title: Text(f.front),
            subtitle: Text('${f.subject} • ${f.topic}'),
            onTap: () => push(context, FlashcardsPage(initialSubject: f.subject, initialTopic: f.topic)),
          ))),
        ]));
      });
}

// -----------------------------------------------------------------------------
// PLANNER, PERSONAL NOTES, PROGRESS AND OFFLINE STUDY ASSISTANT
// -----------------------------------------------------------------------------

class PlannerPage extends StatelessWidget {
  const PlannerPage({super.key});
  Future<void> _addTask(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(context: context, builder: (context) => AlertDialog(title: const Text('Add study task'), content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'e.g. Revise renal tubular acidosis')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Add'))]));
    if (result != null && result.isNotEmpty) await StudyStore.instance.addTask(result);
  }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: StudyStore.instance, builder: (context, _) {
        final tasks = StudyStore.instance.tasks;
        final done = tasks.where((t) => t.done).length;
        final progress = tasks.isEmpty ? 0.0 : done / tasks.length;
        return PagePadding(children: [
          const Text('Study planner', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5), const Text('Create and track your own study tasks. Changes are saved on this device.', style: TextStyle(color: muted)),
          const SizedBox(height: 18),
          Card(child: Padding(padding: const EdgeInsets.all(17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$done of ${tasks.length} tasks completed', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), const SizedBox(height: 10), LinearProgressIndicator(value: progress, minHeight: 7, borderRadius: BorderRadius.circular(8)), const SizedBox(height: 6), Text('${(progress * 100).round()}% complete', style: const TextStyle(color: muted, fontSize: 11))]))),
          const SizedBox(height: 14),
          FilledButton.icon(onPressed: () => _addTask(context), icon: const Icon(Icons.add), label: const Text('Add a task')),
          const SizedBox(height: 10),
          if (tasks.isEmpty) const Text('No tasks yet. Add your first task.'),
          ...tasks.map((task) => Card(child: ListTile(leading: Checkbox(value: task.done, onChanged: (_) => StudyStore.instance.toggleTask(task.id)), title: Text(task.title, style: TextStyle(decoration: task.done ? TextDecoration.lineThrough : null, color: task.done ? muted : ink)), trailing: IconButton(onPressed: () => StudyStore.instance.deleteTask(task.id), icon: const Icon(Icons.delete_outline, color: muted))))),
        ]);
      });
}

class PersonalNotesPage extends StatefulWidget {
  const PersonalNotesPage({super.key});
  @override
  State<PersonalNotesPage> createState() => _PersonalNotesPageState();
}
class _PersonalNotesPageState extends State<PersonalNotesPage> {
  late final TextEditingController controller;
  @override
  void initState() { super.initState(); controller = TextEditingController(text: StudyStore.instance.personalNote); }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('My notes')), body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [const Text('A private note pad stored on this device.', style: TextStyle(color: muted)), const SizedBox(height: 12), Expanded(child: TextField(controller: controller, expands: true, maxLines: null, textAlignVertical: TextAlignVertical.top, decoration: const InputDecoration(hintText: 'Write revision notes, weak areas or questions to revisit...'))), const SizedBox(height: 12), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () async { await StudyStore.instance.savePersonalNote(controller.text); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notes saved on this device.'))); }, icon: const Icon(Icons.save), label: const Text('Save notes')))])));
}

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: StudyStore.instance, builder: (context, _) {
        final store = StudyStore.instance;
        final subjects = subjectTopics.keys.toList();
        return PagePadding(children: [
          const Text('Your progress', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5), const Text('Calculated from questions you have answered on this device.', style: TextStyle(color: muted)),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [_Metric(value: '${store.totalAnswered}', label: 'Attempts'), _Metric(value: '${store.totalCorrect}', label: 'Correct'), _Metric(value: '${store.accuracy}%', label: 'Accuracy')]))),
          const SizedBox(height: 20), const SectionTitle('Performance by subject'),
          ...subjects.map((s) {
            final n = store.countForSubject(s);
            final c = store.correctForSubject(s);
            final value = n == 0 ? 0.0 : c / n;
            return Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(s, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))), Text('$c/$n', style: const TextStyle(color: muted, fontSize: 11))]), const SizedBox(height: 5), LinearProgressIndicator(value: value, minHeight: 6, borderRadius: BorderRadius.circular(8))]));
          }),
          const SizedBox(height: 12), FeatureCard(icon: Icons.bookmark_rounded, title: 'Review saved items', subtitle: '${store.bookmarks.length} bookmarks', onTap: () => push(context, const BookmarksPage())),
        ]);
      });
}

class StudyAssistantPage extends StatefulWidget {
  const StudyAssistantPage({super.key});
  @override
  State<StudyAssistantPage> createState() => _StudyAssistantPageState();
}
class _StudyAssistantPageState extends State<StudyAssistantPage> {
  final controller = TextEditingController();
  String response = 'Ask about a topic, mechanism, investigation or exam concept. This assistant searches the content bundled in the app; it is not a generative AI service.';
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  void search() {
    final q = controller.text.trim().toLowerCase();
    if (q.isEmpty) return;
    final noteMatches = curatedNotes.entries.where((e) => e.key.toLowerCase().contains(q) || e.value.any((p) => p.toLowerCase().contains(q))).toList();
    final questionMatches = questionBank.where((item) => item.prompt.toLowerCase().contains(q) || item.topic.toLowerCase().contains(q) || item.explanation.toLowerCase().contains(q) || item.pearl.toLowerCase().contains(q)).take(5).toList();
    final topicMatches = subjectTopics.entries.expand((e) => e.value.map((t) => '${e.key} • $t')).where((t) => t.toLowerCase().contains(q)).take(8).toList();
    final buffer = StringBuffer();
    if (noteMatches.isNotEmpty) {
      for (final e in noteMatches) { buffer.writeln('## ${e.key}\n'); for (final p in e.value) { buffer.writeln('• $p\n'); } }
    }
    if (questionMatches.isNotEmpty) {
      buffer.writeln('MATCHED QUESTIONS\n');
      for (final item in questionMatches) { buffer.writeln('${item.subject} • ${item.topic}\n${item.prompt}\nAnswer: ${item.options[item.answer]}\n${item.explanation}\n'); }
    }
    if (topicMatches.isNotEmpty) buffer.writeln('RELATED TOPICS\n${topicMatches.join('\n')}');
    setState(() => response = buffer.isEmpty ? 'No exact match in the offline content pack. Try a broader term or open the subject library. The search cannot answer from material that has not been added to this app.' : buffer.toString());
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Study assistant')), body: ListView(padding: const EdgeInsets.all(16), children: [TextField(controller: controller, onSubmitted: (_) => search(), decoration: InputDecoration(hintText: 'e.g. hyperkalaemia, glaucoma, PFK-1', prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(onPressed: search, icon: const Icon(Icons.arrow_forward)))), const SizedBox(height: 14), Card(child: Padding(padding: const EdgeInsets.all(16), child: SelectableText(response, style: const TextStyle(height: 1.55, fontSize: 13)))), const SizedBox(height: 8), const Text('For a true AI tutor with live, newly generated content, connect a secure model API through a backend. Do not put API keys in the Flutter client.', style: TextStyle(color: muted, fontSize: 11, height: 1.4))]));
}


// -----------------------------------------------------------------------------
// EXTENDED LEARNING TOOLS: spaced review, clinical cases, drug reference,
// calculators, visual schematics, mock exams and local data export.
// -----------------------------------------------------------------------------

class ReviewDuePage extends StatelessWidget {
  const ReviewDuePage({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: StudyStore.instance,
    builder: (context, _) {
      final store = StudyStore.instance;
      final missedIds = <String>{};
      for (final attempt in store.attempts) {
        if (attempt['correct'] != true) missedIds.add(attempt['id'] as String);
        if (attempt['correct'] == true) missedIds.remove(attempt['id'] as String);
      }
      final due = questionBank.where((q) => missedIds.contains(q.id)).toList();
      return Scaffold(appBar: AppBar(title: const Text('Spaced repetition')), body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Review your learning gaps', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6), const Text('Questions you most recently answered incorrectly are collected here. Reattempt them, then revisit after a day, three days and a week as a study routine.', style: TextStyle(color: muted, height: 1.4)),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${due.length} question(s) to revisit', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), const SizedBox(height: 6), const Text('This is a simple local review queue, not an automatic scientifically validated scheduling algorithm.', style: TextStyle(color: muted, fontSize: 11))]))),
        if (due.isNotEmpty) FilledButton.icon(onPressed: () => push(context, QuizPage(questions: due, title: 'Incorrect question review')), icon: const Icon(Icons.play_arrow), label: const Text('Start review')),
        if (due.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No missed questions in the current question bank. Answer some practice questions to build your review queue.', textAlign: TextAlign.center, style: TextStyle(color: muted))),
        ...due.map((q) => Card(child: ListTile(title: Text(q.prompt, maxLines: 2, overflow: TextOverflow.ellipsis), subtitle: Text('${q.subject} • ${q.topic}')))),
      ]));
    },
  );
}

class ClinicalCasesPage extends StatelessWidget {
  const ClinicalCasesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final cases = questionBank.where((q) => q.difficulty == 'Clinical').toList();
    return Scaffold(appBar: AppBar(title: const Text('Clinical case simulator')), body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Clinical reasoning practice', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6), const Text('Cases are drawn from the authored clinical-style questions in this offline content pack.', style: TextStyle(color: muted)),
      const SizedBox(height: 14),
      ...cases.asMap().entries.map((entry) { final q = entry.value; final i = entry.key; return Card(child: ListTile(leading: CircleAvatar(child: Text('${i + 1}')), title: Text(q.prompt, maxLines: 3, overflow: TextOverflow.ellipsis), subtitle: Text('${q.subject} • ${q.topic}'), trailing: const Icon(Icons.chevron_right), onTap: () => push(context, QuizPage(questions: [q], title: 'Clinical case')))); }),
      if (cases.isEmpty) const Text('No clinical cases have been added yet.'),
    ]));
  }
}

class DrugEntry {
  final String name, group, mechanism, uses, adverse, caution;
  const DrugEntry(this.name, this.group, this.mechanism, this.uses, this.adverse, this.caution);
}
const List<DrugEntry> drugEntries = [
  DrugEntry('Adrenaline (epinephrine)', 'Adrenergic agonist', 'Stimulates α1, β1 and β2 receptors.', 'Anaphylaxis; cardiac arrest protocols.', 'Tachycardia, tremor, arrhythmias.', 'Use the correct route and concentration; follow emergency protocols.'),
  DrugEntry('Atropine', 'Antimuscarinic', 'Competitive muscarinic receptor antagonist.', 'Symptomatic bradycardia; selected poisonings.', 'Dry mouth, blurred vision, urinary retention, tachycardia.', 'Use caution in angle-closure glaucoma and urinary retention.'),
  DrugEntry('Amlodipine', 'Dihydropyridine calcium-channel blocker', 'Blocks L-type calcium channels, predominantly in vascular smooth muscle.', 'Hypertension; angina.', 'Ankle oedema, flushing, headache.', 'Monitor blood pressure and peripheral oedema.'),
  DrugEntry('Metoprolol', 'β1-selective blocker', 'Reduces heart rate, contractility and renin release.', 'Selected tachyarrhythmias, angina and heart failure regimens.', 'Bradycardia, hypotension, fatigue.', 'Avoid abrupt withdrawal; assess contraindications and clinical status.'),
  DrugEntry('Furosemide', 'Loop diuretic', 'Inhibits the Na-K-2Cl cotransporter in the thick ascending limb.', 'Oedema; selected hypertension and hypercalcaemia settings.', 'Hypokalaemia, hyponatraemia, volume depletion, ototoxicity.', 'Monitor electrolytes, renal function and volume status.'),
  DrugEntry('Spironolactone', 'Mineralocorticoid receptor antagonist', 'Blocks aldosterone receptors in the distal nephron.', 'Selected heart failure, hyperaldosteronism and resistant hypertension.', 'Hyperkalaemia, gynaecomastia.', 'Monitor potassium and renal function.'),
  DrugEntry('Enalapril', 'ACE inhibitor', 'Reduces angiotensin II formation and aldosterone secretion; increases bradykinin.', 'Hypertension, heart failure and selected kidney indications.', 'Cough, hyperkalaemia, hypotension, angioedema.', 'Avoid in pregnancy; monitor creatinine and potassium.'),
  DrugEntry('Losartan', 'Angiotensin receptor blocker', 'Blocks angiotensin II AT1 receptors.', 'Hypertension; selected heart failure and kidney indications.', 'Hyperkalaemia, hypotension, renal function changes.', 'Avoid in pregnancy; monitor potassium and renal function.'),
  DrugEntry('Metformin', 'Biguanide', 'Reduces hepatic glucose production and improves insulin sensitivity.', 'Type 2 diabetes in appropriate patients.', 'GI upset; rare lactic acidosis.', 'Assess renal function and acute hypoxic/illness context.'),
  DrugEntry('Insulin', 'Glucose-lowering hormone', 'Activates insulin receptors and promotes glucose uptake and storage.', 'Type 1 diabetes; selected type 2 diabetes and emergencies.', 'Hypoglycaemia, weight gain, hypokalaemia.', 'Dose individualisation and glucose monitoring are essential.'),
  DrugEntry('Salbutamol', 'Short-acting β2 agonist', 'Activates β2 receptors, increasing cAMP and relaxing bronchial smooth muscle.', 'Relief of bronchospasm; adjunctive potassium shifting in hyperkalaemia.', 'Tremor, tachycardia, hypokalaemia.', 'It is not a substitute for definitive emergency management.'),
  DrugEntry('Dexamethasone', 'Glucocorticoid', 'Activates intracellular glucocorticoid receptors and alters gene transcription.', 'Selected inflammatory, allergic, cerebral oedema and oncology indications.', 'Hyperglycaemia, infection risk, mood and GI effects.', 'Use indication-specific dosing; consider infection and metabolic risks.'),
  DrugEntry('Ceftriaxone', 'Third-generation cephalosporin', 'Inhibits bacterial cell-wall synthesis.', 'Selected susceptible bacterial infections.', 'Allergy, diarrhoea, biliary sludge.', 'Choose antibiotics based on likely pathogen, local resistance and cultures.'),
  DrugEntry('Vancomycin', 'Glycopeptide antibiotic', 'Binds D-Ala-D-Ala and inhibits cell-wall synthesis.', 'Serious susceptible Gram-positive infections including MRSA.', 'Nephrotoxicity, infusion reaction.', 'Dose and monitor according to indication, renal function and local protocol.'),
  DrugEntry('Magnesium sulfate', 'Electrolyte / anticonvulsant', 'Modulates neuromuscular transmission and neuronal excitability.', 'Eclampsia seizure treatment/prevention; selected arrhythmias.', 'Flushing, loss of reflexes, respiratory depression at toxic levels.', 'Monitor reflexes, respiration and urine output; calcium gluconate is the antidote for toxicity.'),
  DrugEntry('Dantrolene', 'Direct-acting skeletal muscle relaxant', 'Reduces calcium release from the sarcoplasmic reticulum via RyR1.', 'Malignant hyperthermia.', 'Weakness, hepatotoxicity with some use patterns.', 'Malignant hyperthermia is an emergency requiring protocol-based care.'),
  DrugEntry('Naloxone', 'Opioid receptor antagonist', 'Competitively antagonises opioid receptors.', 'Reversal of opioid-induced respiratory depression.', 'Acute withdrawal, agitation, recurrent sedation.', 'Monitor for recurrence because naloxone may wear off before the opioid.'),
  DrugEntry('Flumazenil', 'Benzodiazepine-site antagonist', 'Antagonises the benzodiazepine binding site on GABA-A receptors.', 'Selected benzodiazepine reversal situations.', 'Seizures and withdrawal.', 'Avoid indiscriminate use, especially in chronic benzodiazepine use or mixed overdose.'),
];

class DrugReferencePage extends StatefulWidget {
  const DrugReferencePage({super.key});
  @override
  State<DrugReferencePage> createState() => _DrugReferencePageState();
}
class _DrugReferencePageState extends State<DrugReferencePage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final list = drugEntries.where((d) => '${d.name} ${d.group} ${d.mechanism} ${d.uses}'.toLowerCase().contains(query.toLowerCase())).toList();
    return Scaffold(appBar: AppBar(title: const Text('Drug reference')), body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Pharmacology quick reference', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5), const Text('Educational summaries. Always verify prescribing decisions against current formularies and local guidelines.', style: TextStyle(color: muted, fontSize: 11)),
      const SizedBox(height: 12), TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search drug, class or mechanism')),
      const SizedBox(height: 12),
      ...list.map((d) => Card(child: ExpansionTile(title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(d.group, style: const TextStyle(color: muted, fontSize: 11)), childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
        _DrugLine(label: 'Mechanism', value: d.mechanism), _DrugLine(label: 'Uses', value: d.uses), _DrugLine(label: 'Adverse effects', value: d.adverse), _DrugLine(label: 'Cautions', value: d.caution),
      ]))),
      if (list.isEmpty) const Text('No matching drug in this starter reference.'),
      const SizedBox(height: 12), const Text('This is not a complete formulary and does not provide patient-specific prescribing advice.', style: TextStyle(color: muted, fontSize: 11)),
    ]));
  }
}
class _DrugLine extends StatelessWidget {
  final String label, value;
  const _DrugLine({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 9), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 11)), const SizedBox(height: 3), Text(value, style: const TextStyle(height: 1.4))]));
}

class MedicalCalculatorsPage extends StatefulWidget {
  const MedicalCalculatorsPage({super.key});
  @override
  State<MedicalCalculatorsPage> createState() => _MedicalCalculatorsPageState();
}
class _MedicalCalculatorsPageState extends State<MedicalCalculatorsPage> {
  final height = TextEditingController();
  final weight = TextEditingController();
  final sodium = TextEditingController();
  final chloride = TextEditingController();
  final bicarbonate = TextEditingController();
  final calcium = TextEditingController();
  final albumin = TextEditingController();
  String output = 'Enter values to calculate.';
  @override
  void dispose() { height.dispose(); weight.dispose(); sodium.dispose(); chloride.dispose(); bicarbonate.dispose(); calcium.dispose(); albumin.dispose(); super.dispose(); }
  double? val(TextEditingController c) => double.tryParse(c.text.trim());
  void calculate(String type) {
    final h = val(height), w = val(weight), na = val(sodium), cl = val(chloride), hco = val(bicarbonate), ca = val(calcium), alb = val(albumin);
    String result;
    if (type == 'BMI') {
      if (h == null || w == null || h <= 0 || w <= 0) { result = 'Enter positive height in cm and weight in kg.'; }
      else { final bmi = w / ((h / 100) * (h / 100)); result = 'BMI = ${bmi.toStringAsFixed(1)} kg/m². Interpret using the appropriate population-specific reference range.'; }
    } else if (type == 'Anion gap') {
      if (na == null || cl == null || hco == null) { result = 'Enter sodium, chloride and bicarbonate.'; }
      else { result = 'Anion gap (without potassium) = ${(na - cl - hco).toStringAsFixed(1)} mmol/L. Interpret with the laboratory reference range and albumin.'; }
    } else {
      if (ca == null || alb == null) { result = 'Enter total calcium and albumin.'; }
      else { result = 'Approximate corrected calcium = ${(ca + 0.8 * (4 - alb)).toStringAsFixed(2)} mg/dL. This estimate can be unreliable in critical illness or abnormal protein states; consider ionised calcium.'; }
    }
    setState(() => output = result);
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Medical calculators')), body: ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Educational calculators', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    const Text('These tools support learning only; verify units, assumptions and clinical context.', style: TextStyle(color: muted, fontSize: 11)),
    const SizedBox(height: 14),
    Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('BMI', style: TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 8), TextField(controller: height, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Height (cm)')), const SizedBox(height: 8), TextField(controller: weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Weight (kg)')), const SizedBox(height: 8), FilledButton(onPressed: () => calculate('BMI'), child: const Text('Calculate BMI'))]))),
    Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Anion gap (without potassium)', style: TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 8), TextField(controller: sodium, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Sodium (mmol/L)')), const SizedBox(height: 8), TextField(controller: chloride, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Chloride (mmol/L)')), const SizedBox(height: 8), TextField(controller: bicarbonate, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Bicarbonate (mmol/L)')), const SizedBox(height: 8), FilledButton(onPressed: () => calculate('Anion gap'), child: const Text('Calculate anion gap'))]))),
    Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Corrected calcium (approximate)', style: TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 8), TextField(controller: calcium, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total calcium (mg/dL)')), const SizedBox(height: 8), TextField(controller: albumin, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Albumin (g/dL)')), const SizedBox(height: 8), FilledButton(onPressed: () => calculate('Corrected calcium'), child: const Text('Calculate corrected calcium'))]))),
    const SizedBox(height: 12), Card(child: Padding(padding: const EdgeInsets.all(15), child: Text(output, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.45)))),
  ]));
}

class VisualLearningPage extends StatelessWidget {
  const VisualLearningPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Visual learning lab')), body: ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Visual revision boards', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    const SizedBox(height: 5), const Text('Schematic teaching visuals for quick recall. These are not diagnostic images or substitutes for real image interpretation practice.', style: TextStyle(color: muted, fontSize: 11)),
    const SizedBox(height: 14),
    const _VisualBoard(title: 'ECG: hyperkalaemia progression', subtitle: 'Peaked T waves → PR prolongation / P-wave flattening → QRS widening → sine-wave pattern', nodes: ['Tall tented T', 'PR prolongation', 'P-wave loss', 'Wide QRS', 'Sine-wave pattern']),
    const _VisualBoard(title: 'Chest imaging approach', subtitle: 'A systematic first-pass reading sequence', nodes: ['Patient / projection', 'Airway', 'Breathing / lungs', 'Circulation / heart', 'Diaphragm', 'Everything else']),
    const _VisualBoard(title: 'Nephron: major transport zones', subtitle: 'High-yield physiology overview', nodes: ['PCT: bulk reabsorption', 'Loop: concentration gradient', 'DCT: regulated NaCl', 'Collecting duct: ADH / aldosterone']),
    const _VisualBoard(title: 'Brain arterial territories', subtitle: 'Simplified vascular localisation', nodes: ['ACA: medial frontal / parietal', 'MCA: lateral hemisphere', 'PCA: occipital / inferomedial temporal', 'Vertebrobasilar: brainstem / cerebellum']),
    const SizedBox(height: 12), const Text('To add genuine image-based learning, bundle licensed, labelled clinical images (ECGs, radiographs, histology, anatomy) with source, permissions, answer overlays and image-specific questions.', style: TextStyle(color: muted, fontSize: 11, height: 1.45)),
  ]));
}
class _VisualBoard extends StatelessWidget {
  final String title, subtitle;
  final List<String> nodes;
  const _VisualBoard({required this.title, required this.subtitle, required this.nodes});
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)), const SizedBox(height: 12), ...nodes.asMap().entries.map((e) => Column(children: [Container(width: double.infinity, padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: e.key == 0 ? ink : accent.withOpacity(.13), borderRadius: BorderRadius.circular(10)), child: Text(e.value, style: TextStyle(color: e.key == 0 ? Colors.white : ink, fontWeight: FontWeight.w700))), if (e.key != nodes.length - 1) const Icon(Icons.arrow_downward_rounded, color: accent, size: 19)]))])));
}

class MockExamPage extends StatelessWidget {
  const MockExamPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Mock examination')), body: ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Mixed-subject mock test', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    const SizedBox(height: 8), const Text('A randomised practice set drawn from the currently bundled question bank. This starter pack is not a full-length NEET PG or INI-CET simulation.', style: TextStyle(color: muted, height: 1.4)),
    const SizedBox(height: 16),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${questionBank.length} questions available', style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 5), const Text('Select a set size. Questions and answers are recorded in your local progress.', style: TextStyle(color: muted, fontSize: 11))]))),
    ...[10, 20, 30, 50].map((n) => Padding(padding: const EdgeInsets.only(bottom: 8), child: FilledButton.tonal(onPressed: () { final list = List<MedicalQuestion>.from(questionBank)..shuffle(); push(context, QuizPage(questions: list.take(min(n, list.length)).toList(), title: '$n-question mock')); }, child: Text('Start ${min(n, questionBank.length)}-question mock')))),
  ]));
}

class BackupPage extends StatelessWidget {
  const BackupPage({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: StudyStore.instance, builder: (context, _) {
    final store = StudyStore.instance;
    final backup = jsonEncode({'version': 1, 'createdAt': DateTime.now().toIso8601String(), 'bookmarks': store.bookmarks.toList(), 'tasks': store.tasks.map((t) => t.toJson()).toList(), 'attempts': store.attempts, 'personalNote': store.personalNote});
    return Scaffold(appBar: AppBar(title: const Text('Backup and export')), body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Your local study data', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6), const Text('Copy this JSON backup and keep it somewhere safe. Import/restore is not included in this build.', style: TextStyle(color: muted)),
      const SizedBox(height: 14), Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${store.attempts.length} attempts • ${store.bookmarks.length} bookmarks • ${store.tasks.length} tasks', style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 10), SelectableText(backup, style: const TextStyle(fontSize: 10, height: 1.4)), const SizedBox(height: 10), FilledButton.icon(onPressed: () async { await Clipboard.setData(ClipboardData(text: backup)); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup JSON copied.'))); }, icon: const Icon(Icons.copy), label: const Text('Copy backup JSON'))]))),
    ]));
  });
}

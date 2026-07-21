"""
seed_real_questions.py
Clears all existing questions/choices/exam-question links,
then seeds high-quality real exam questions for each subject and year.
"""
import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.academics.models import Subject, Grade
from apps.exams.models import Question, Choice, Exam, ExamQuestion

# ─── Real Questions Bank ────────────────────────────────────────────────────
# Format per question:
#   { 'q': '...', 'exp': '...', 'diff': 'easy|medium|hard',
#     'options': [('text', is_correct), ...] }

QUESTIONS = {
    "Chemistry": [
        {
            "q": "What is the molarity of a solution containing 4 moles of NaCl dissolved in 2 litres of water?",
            "diff": "medium",
            "exp": "Molarity = moles / litres = 4 / 2 = 2 M.",
            "options": [("2 M", True), ("0.5 M", False), ("8 M", False), ("4 M", False)],
        },
        {
            "q": "In the reaction 2H₂ + O₂ → 2H₂O, what is the mole ratio of H₂ to O₂?",
            "diff": "medium",
            "exp": "The balanced equation shows 2 moles of H₂ for every 1 mole of O₂.",
            "options": [("2 : 1", True), ("1 : 2", False), ("1 : 1", False), ("4 : 1", False)],
        },
        {
            "q": "Which of the following has the highest electronegativity?",
            "diff": "medium",
            "exp": "Fluorine is the most electronegative element (3.98 on the Pauling scale).",
            "options": [("Fluorine", True), ("Oxygen", False), ("Chlorine", False), ("Nitrogen", False)],
        },
        {
            "q": "The half-life of a radioactive element is 10 years. What fraction remains after 30 years?",
            "diff": "hard",
            "exp": "After 3 half-lives: (1/2)³ = 1/8 of the original amount remains.",
            "options": [("1/8", True), ("1/4", False), ("1/16", False), ("1/3", False)],
        },
        {
            "q": "What is Le Chatelier's Principle?",
            "diff": "medium",
            "exp": "If a system at equilibrium is disturbed, it shifts to counteract the change.",
            "options": [
                ("A system at equilibrium shifts to oppose any change applied to it", True),
                ("Reactions always proceed to the right", False),
                ("Temperature has no effect on equilibrium", False),
                ("Pressure only affects solid reactions", False),
            ],
        },
        {
            "q": "Which type of isomerism exists between ethanol and dimethyl ether?",
            "diff": "hard",
            "exp": "Both have the formula C₂H₆O but different functional groups — functional group isomerism.",
            "options": [
                ("Functional group isomerism", True),
                ("Chain isomerism", False),
                ("Positional isomerism", False),
                ("Optical isomerism", False),
            ],
        },
        {
            "q": "What happens to pH when a strong acid is added to a buffer solution?",
            "diff": "medium",
            "exp": "A buffer resists large pH changes; the pH changes only slightly.",
            "options": [
                ("It changes only slightly", True),
                ("It drops to 1 immediately", False),
                ("It increases", False),
                ("It stays at exactly 7", False),
            ],
        },
        {
            "q": "Which quantum number determines the shape of an orbital?",
            "diff": "medium",
            "exp": "The azimuthal (angular momentum) quantum number l defines the orbital shape.",
            "options": [
                ("Azimuthal quantum number (l)", True),
                ("Principal quantum number (n)", False),
                ("Magnetic quantum number (m)", False),
                ("Spin quantum number (s)", False),
            ],
        },
        {
            "q": "In electrolysis of water, which gas is produced at the cathode?",
            "diff": "easy",
            "exp": "At the cathode, reduction occurs: 2H⁺ + 2e⁻ → H₂.",
            "options": [("Hydrogen", True), ("Oxygen", False), ("Chlorine", False), ("Carbon dioxide", False)],
        },
        {
            "q": "What is the IUPAC name of CH₃CH₂CH₂OH?",
            "diff": "medium",
            "exp": "A 3-carbon chain with an -OH group at carbon 1 is propan-1-ol.",
            "options": [("Propan-1-ol", True), ("Propanone", False), ("Butanol", False), ("Ethanol", False)],
        },
        {
            "q": "Which law states that the pressure of a gas is inversely proportional to its volume at constant temperature?",
            "diff": "easy",
            "exp": "Boyle's Law: P ∝ 1/V at constant temperature.",
            "options": [("Boyle's Law", True), ("Charles's Law", False), ("Avogadro's Law", False), ("Gay-Lussac's Law", False)],
        },
        {
            "q": "What is the oxidation state of Mn in KMnO₄?",
            "diff": "hard",
            "exp": "K is +1, each O is -2 (×4 = -8). So Mn = 7 to balance: +1 + 7 + (−8) = 0.",
            "options": [("+7", True), ("+4", False), ("+2", False), ("+6", False)],
        },
        {
            "q": "Which type of reaction involves a more reactive element displacing a less reactive one?",
            "diff": "easy",
            "exp": "In a displacement (single-replacement) reaction, a more reactive element replaces a less reactive one.",
            "options": [
                ("Displacement reaction", True),
                ("Combination reaction", False),
                ("Decomposition reaction", False),
                ("Double displacement reaction", False),
            ],
        },
        {
            "q": "What is the Avogadro constant?",
            "diff": "easy",
            "exp": "One mole of any substance contains 6.022 × 10²³ particles.",
            "options": [
                ("6.022 × 10²³ mol⁻¹", True),
                ("6.022 × 10²⁰ mol⁻¹", False),
                ("3.14 × 10²³ mol⁻¹", False),
                ("9.8 × 10²³ mol⁻¹", False),
            ],
        },
        {
            "q": "An exothermic reaction releases energy. Which sign does ΔH carry?",
            "diff": "medium",
            "exp": "Exothermic reactions have a negative enthalpy change (ΔH < 0).",
            "options": [("Negative (−)", True), ("Positive (+)", False), ("Zero", False), ("It depends on pressure", False)],
        },
    ],

    "Biology": [
        {
            "q": "During meiosis, homologous chromosomes exchange genetic material in a process called:",
            "diff": "medium",
            "exp": "Crossing over (recombination) occurs during Prophase I of meiosis.",
            "options": [("Crossing over", True), ("Cytokinesis", False), ("Transcription", False), ("Mutation", False)],
        },
        {
            "q": "Which enzyme unwinds the DNA double helix during replication?",
            "diff": "medium",
            "exp": "Helicase breaks hydrogen bonds between base pairs to unwind DNA.",
            "options": [("Helicase", True), ("DNA Polymerase", False), ("Ligase", False), ("RNA Primase", False)],
        },
        {
            "q": "What is the role of the ribosomes in protein synthesis?",
            "diff": "easy",
            "exp": "Ribosomes translate mRNA into a polypeptide chain (protein).",
            "options": [
                ("Translate mRNA into proteins", True),
                ("Transcribe DNA into mRNA", False),
                ("Transport proteins out of the cell", False),
                ("Replicate DNA", False),
            ],
        },
        {
            "q": "Which blood type is the universal donor?",
            "diff": "easy",
            "exp": "Type O negative (O⁻) red blood cells can be donated to any blood type.",
            "options": [("O negative", True), ("AB positive", False), ("A positive", False), ("B negative", False)],
        },
        {
            "q": "What is the process by which mRNA is made from a DNA template?",
            "diff": "medium",
            "exp": "Transcription is the process of synthesising RNA from a DNA template.",
            "options": [("Transcription", True), ("Translation", False), ("Replication", False), ("Mutation", False)],
        },
        {
            "q": "Which part of the brain controls balance and coordination?",
            "diff": "medium",
            "exp": "The cerebellum coordinates voluntary movements and balance.",
            "options": [("Cerebellum", True), ("Cerebrum", False), ("Medulla oblongata", False), ("Hypothalamus", False)],
        },
        {
            "q": "Insulin is produced by which cells of the pancreas?",
            "diff": "medium",
            "exp": "Beta cells (β-cells) in the islets of Langerhans secrete insulin.",
            "options": [("Beta cells", True), ("Alpha cells", False), ("Delta cells", False), ("Acinar cells", False)],
        },
        {
            "q": "What is the term for organisms that can make their own food using sunlight?",
            "diff": "easy",
            "exp": "Autotrophs (producers) produce their own organic compounds through photosynthesis.",
            "options": [("Autotrophs", True), ("Heterotrophs", False), ("Decomposers", False), ("Consumers", False)],
        },
        {
            "q": "Which molecule carries amino acids to the ribosome during translation?",
            "diff": "medium",
            "exp": "Transfer RNA (tRNA) delivers the correct amino acid matching the mRNA codon.",
            "options": [("tRNA", True), ("mRNA", False), ("rRNA", False), ("DNA", False)],
        },
        {
            "q": "In Hardy-Weinberg equilibrium, if the frequency of allele A is p = 0.6, what is the frequency of genotype AA?",
            "diff": "hard",
            "exp": "Frequency of AA = p² = (0.6)² = 0.36.",
            "options": [("0.36", True), ("0.48", False), ("0.64", False), ("0.16", False)],
        },
        {
            "q": "Which type of immunity is provided by vaccines?",
            "diff": "medium",
            "exp": "Vaccines stimulate active acquired immunity by training the immune system.",
            "options": [
                ("Active acquired immunity", True),
                ("Passive natural immunity", False),
                ("Innate immunity", False),
                ("Passive acquired immunity", False),
            ],
        },
        {
            "q": "The sodium-potassium pump moves Na⁺ and K⁺ ions against their concentration gradients. This is an example of:",
            "diff": "hard",
            "exp": "Active transport requires ATP to move ions against their concentration gradient.",
            "options": [("Active transport", True), ("Facilitated diffusion", False), ("Osmosis", False), ("Simple diffusion", False)],
        },
        {
            "q": "What structure prevents food from entering the trachea during swallowing?",
            "diff": "easy",
            "exp": "The epiglottis is a flap of cartilage that covers the trachea during swallowing.",
            "options": [("Epiglottis", True), ("Uvula", False), ("Larynx", False), ("Esophagus", False)],
        },
        {
            "q": "Which law of genetics states that alleles for different traits are inherited independently?",
            "diff": "medium",
            "exp": "Mendel's Law of Independent Assortment states traits are passed on independently of one another.",
            "options": [
                ("Law of Independent Assortment", True),
                ("Law of Segregation", False),
                ("Law of Dominance", False),
                ("Law of Linkage", False),
            ],
        },
        {
            "q": "What is the site of gas exchange in the lungs?",
            "diff": "easy",
            "exp": "Alveoli are tiny air sacs with thin walls where O₂ and CO₂ are exchanged.",
            "options": [("Alveoli", True), ("Bronchi", False), ("Trachea", False), ("Pleura", False)],
        },
    ],

    "Physics": [
        {
            "q": "A 2 kg object is accelerated at 5 m/s². What net force acts on it?",
            "diff": "easy",
            "exp": "Newton's Second Law: F = ma = 2 × 5 = 10 N.",
            "options": [("10 N", True), ("2.5 N", False), ("7 N", False), ("0.4 N", False)],
        },
        {
            "q": "What is the work done by a force of 50 N acting over a distance of 8 m in the direction of the force?",
            "diff": "easy",
            "exp": "W = F × d = 50 × 8 = 400 J.",
            "options": [("400 J", True), ("58 J", False), ("6.25 J", False), ("200 J", False)],
        },
        {
            "q": "A projectile is launched horizontally. Which component of its velocity remains constant throughout?",
            "diff": "medium",
            "exp": "Ignoring air resistance, horizontal velocity is constant since no horizontal force acts on it.",
            "options": [("Horizontal velocity", True), ("Vertical velocity", False), ("Total speed", False), ("Acceleration", False)],
        },
        {
            "q": "What is the SI unit of electric charge?",
            "diff": "easy",
            "exp": "The SI unit of electric charge is the Coulomb (C).",
            "options": [("Coulomb", True), ("Ampere", False), ("Volt", False), ("Farad", False)],
        },
        {
            "q": "An object of mass 5 kg is held at a height of 10 m. What is its gravitational potential energy? (g = 10 m/s²)",
            "diff": "medium",
            "exp": "GPE = mgh = 5 × 10 × 10 = 500 J.",
            "options": [("500 J", True), ("50 J", False), ("5000 J", False), ("250 J", False)],
        },
        {
            "q": "Which of these statements correctly describes a perfectly elastic collision?",
            "diff": "hard",
            "exp": "In a perfectly elastic collision, both kinetic energy and momentum are conserved.",
            "options": [
                ("Both kinetic energy and momentum are conserved", True),
                ("Only momentum is conserved", False),
                ("Only kinetic energy is conserved", False),
                ("Neither is conserved", False),
            ],
        },
        {
            "q": "What is the period of a wave with a frequency of 50 Hz?",
            "diff": "medium",
            "exp": "T = 1/f = 1/50 = 0.02 s.",
            "options": [("0.02 s", True), ("50 s", False), ("0.5 s", False), ("2 s", False)],
        },
        {
            "q": "According to Ohm's Law, if resistance is doubled while voltage stays the same, current will:",
            "diff": "medium",
            "exp": "I = V/R. If R doubles, I is halved.",
            "options": [("Halve", True), ("Double", False), ("Stay the same", False), ("Quadruple", False)],
        },
        {
            "q": "What is the critical angle in optics?",
            "diff": "hard",
            "exp": "The critical angle is the minimum angle of incidence for total internal reflection to occur.",
            "options": [
                ("The minimum angle of incidence for total internal reflection", True),
                ("The angle at which light refracts at 90°", False),
                ("The angle between the incident ray and the mirror", False),
                ("The maximum angle for refraction", False),
            ],
        },
        {
            "q": "A current of 3 A flows through a 4 Ω resistor. What is the power dissipated?",
            "diff": "medium",
            "exp": "P = I²R = (3)² × 4 = 9 × 4 = 36 W.",
            "options": [("36 W", True), ("12 W", False), ("48 W", False), ("9 W", False)],
        },
        {
            "q": "What type of electromagnetic wave has the highest frequency?",
            "diff": "medium",
            "exp": "Gamma rays have the highest frequency and shortest wavelength in the EM spectrum.",
            "options": [("Gamma rays", True), ("X-rays", False), ("Radio waves", False), ("Ultraviolet rays", False)],
        },
        {
            "q": "In a series circuit, if one bulb blows, what happens to the others?",
            "diff": "easy",
            "exp": "A series circuit has only one path for current; if one component fails, the circuit breaks.",
            "options": [
                ("They all go out", True),
                ("They continue to work", False),
                ("They glow brighter", False),
                ("They glow dimmer", False),
            ],
        },
        {
            "q": "The Doppler effect describes the change in:",
            "diff": "medium",
            "exp": "The Doppler effect is the observed change in frequency/wavelength due to relative motion between source and observer.",
            "options": [
                ("Observed frequency due to relative motion", True),
                ("Speed of light in different media", False),
                ("Amplitude of a wave over distance", False),
                ("Wavelength due to temperature", False),
            ],
        },
        {
            "q": "What is the relationship between wavelength (λ), wave speed (v), and frequency (f)?",
            "diff": "easy",
            "exp": "The wave equation: v = fλ.",
            "options": [("v = fλ", True), ("v = f/λ", False), ("v = λ/f", False), ("f = vλ", False)],
        },
        {
            "q": "An ideal gas is compressed isothermally. What happens to its internal energy?",
            "diff": "hard",
            "exp": "For an ideal gas, internal energy depends only on temperature. At constant temperature (isothermal), ΔU = 0.",
            "options": [
                ("It remains unchanged", True),
                ("It increases", False),
                ("It decreases", False),
                ("It becomes zero", False),
            ],
        },
    ],

    "English": [
        {
            "q": "Identify the literary device in: 'The wind whispered through the trees.'",
            "diff": "medium",
            "exp": "Personification gives human qualities (whispering) to a non-human thing (wind).",
            "options": [("Personification", True), ("Simile", False), ("Alliteration", False), ("Metaphor", False)],
        },
        {
            "q": "Which sentence is written in the passive voice?",
            "diff": "medium",
            "exp": "In passive voice, the subject receives the action. 'The letter was written by Ahmed' — 'letter' is the subject.",
            "options": [
                ("The letter was written by Ahmed.", True),
                ("Ahmed wrote the letter.", False),
                ("Ahmed is writing the letter.", False),
                ("Ahmed will write the letter.", False),
            ],
        },
        {
            "q": "What is the correct plural of 'criterion'?",
            "diff": "hard",
            "exp": "'Criteria' is the Greek-origin plural of 'criterion'.",
            "options": [("Criteria", True), ("Criterions", False), ("Criterias", False), ("Criterium", False)],
        },
        {
            "q": "Which of the following is an example of a compound sentence?",
            "diff": "medium",
            "exp": "A compound sentence joins two independent clauses with a coordinating conjunction.",
            "options": [
                ("She studied hard, so she passed the exam.", True),
                ("Running fast, he reached the bus.", False),
                ("The boy who won the race is my friend.", False),
                ("Although tired, she continued working.", False),
            ],
        },
        {
            "q": "Choose the correct word: 'The committee has/have reached their decision.'",
            "diff": "hard",
            "exp": "In British English, collective nouns like 'committee' can take plural verbs when acting as individuals.",
            "options": [("have", True), ("has", False), ("Both are acceptable", False), ("Neither is correct", False)],
        },
        {
            "q": "What does the prefix 'mis-' mean?",
            "diff": "easy",
            "exp": "The prefix 'mis-' means wrongly or badly, e.g. misunderstand, misbehave.",
            "options": [("Wrongly", True), ("Against", False), ("Before", False), ("Again", False)],
        },
        {
            "q": "What rhetorical device is used in: 'To err is human; to forgive, divine'?",
            "diff": "hard",
            "exp": "Antithesis places two contrasting ideas in parallel structure for rhetorical effect.",
            "options": [("Antithesis", True), ("Anaphora", False), ("Chiasmus", False), ("Epistrophe", False)],
        },
        {
            "q": "What is the function of a semicolon?",
            "diff": "medium",
            "exp": "A semicolon joins two closely related independent clauses.",
            "options": [
                ("To join two independent clauses", True),
                ("To introduce a list after a colon", False),
                ("To show possession", False),
                ("To end a sentence", False),
            ],
        },
        {
            "q": "In Shakespeare's 'Romeo and Juliet', what genre is the play?",
            "diff": "easy",
            "exp": "Romeo and Juliet is a tragedy — both protagonists die at the end.",
            "options": [("Tragedy", True), ("Comedy", False), ("History", False), ("Romance", False)],
        },
        {
            "q": "Which word best replaces 'ubiquitous' in this sentence: 'Smartphones are ubiquitous today.'?",
            "diff": "medium",
            "exp": "Ubiquitous means found everywhere / omnipresent.",
            "options": [("Everywhere", True), ("Rare", False), ("Expensive", False), ("Unreliable", False)],
        },
        {
            "q": "What is the term for the main character in a story?",
            "diff": "easy",
            "exp": "The protagonist is the central character around whom the story revolves.",
            "options": [("Protagonist", True), ("Antagonist", False), ("Narrator", False), ("Foil", False)],
        },
        {
            "q": "Which of the following sentences contains a dangling modifier?",
            "diff": "hard",
            "exp": "The modifier 'Walking down the street' should modify the subject of the main clause, but 'a dog' cannot walk down the street intentionally.",
            "options": [
                ("Walking down the street, a dog was seen barking.", True),
                ("While walking down the street, I saw a dog.", False),
                ("I saw a dog while walking down the street.", False),
                ("A barking dog was seen as I walked.", False),
            ],
        },
        {
            "q": "The literary term for a contrast between what is said and what is meant is called:",
            "diff": "medium",
            "exp": "Irony is the gap between surface meaning and deeper meaning.",
            "options": [("Irony", True), ("Paradox", False), ("Hyperbole", False), ("Allegory", False)],
        },
        {
            "q": "What is an iambic pentameter?",
            "diff": "hard",
            "exp": "Iambic pentameter is a line of poetry with 5 iambic feet (10 syllables: da-DUM × 5).",
            "options": [
                ("A line of 10 syllables with alternating unstressed/stressed beats", True),
                ("A poem with rhyming couplets", False),
                ("A 14-line poem", False),
                ("Free verse with no rhyme", False),
            ],
        },
        {
            "q": "Choose the correctly punctuated sentence:",
            "diff": "medium",
            "exp": "When an introductory subordinate clause precedes the main clause, it is followed by a comma.",
            "options": [
                ("Although it was raining, we continued the match.", True),
                ("Although it was raining we continued the match.", False),
                ("Although, it was raining we continued the match.", False),
                ("Although it was raining; we continued the match.", False),
            ],
        },
    ],
}

# Map subject names to exam IDs (from the DB output above)
EXAM_QUESTION_MAP = {
    # exam_id: (subject_name, year)
    1:  ("Chemistry", 2024),
    2:  ("Biology",   2024),
    3:  ("Physics",   2024),
    4:  ("English",   2024),
    5:  ("Chemistry", 2023),
    6:  ("Biology",   2023),
    7:  ("Physics",   2023),
    8:  ("Chemistry", 2022),
    9:  ("Biology",   2022),
    10: ("Physics",   2022),
}

def run():
    print("=" * 60)
    print("Clearing all existing questions, choices, and exam links...")
    ExamQuestion.objects.all().delete()
    Choice.objects.all().delete()
    Question.objects.all().delete()
    print("  ✓ Cleared.")

    # Get subjects (top-level only)
    subjects = {s.name: s for s in Subject.objects.filter(parent_subject__isnull=True)}
    print(f"  Subjects found: {list(subjects.keys())}")

    # Get default grade
    grade = Grade.objects.first()

    # Create one Question object per unique question text per subject
    created_questions = {}  # subject_name -> list of Question objects
    for subj_name, q_list in QUESTIONS.items():
        subject = subjects.get(subj_name)
        if not subject:
            print(f"  ⚠ Subject '{subj_name}' not found, skipping.")
            continue
        created_questions[subj_name] = []
        for q_data in q_list:
            q = Question.objects.create(
                text=q_data["q"],
                subject=subject,
                question_type="multiple_choice",
                difficulty=q_data["diff"],
                explanation=q_data["exp"],
                is_approved=True,
                grade=grade,
            )
            for order, (text, is_correct) in enumerate(q_data["options"]):
                Choice.objects.create(
                    question=q,
                    text=text,
                    is_correct=is_correct,
                    order=order,
                )
            created_questions[subj_name].append(q)
        print(f"  ✓ Created {len(q_list)} questions for {subj_name}")

    # Link 10 questions to each exam (cycling through if needed)
    print("\nLinking questions to exams...")
    for exam_id, (subj_name, year) in EXAM_QUESTION_MAP.items():
        try:
            exam = Exam.objects.get(id=exam_id)
        except Exam.DoesNotExist:
            print(f"  ⚠ Exam id={exam_id} not found.")
            continue

        q_pool = created_questions.get(subj_name, [])
        if not q_pool:
            print(f"  ⚠ No questions for {subj_name}.")
            continue

        # Pick 10 questions (cycle if fewer than 10)
        chosen = [q_pool[i % len(q_pool)] for i in range(10)]
        for order, q in enumerate(chosen):
            ExamQuestion.objects.get_or_create(exam=exam, question=q, defaults={"order": order + 1, "marks": 1})

        print(f"  ✓ Exam [{exam_id}] '{exam.title}' → 10 questions linked.")

    print("\n" + "=" * 60)
    print("✅  Done! Database now has real exam questions.")
    print(f"   Total questions: {Question.objects.count()}")
    print(f"   Total choices:   {Choice.objects.count()}")
    print(f"   Exam links:      {ExamQuestion.objects.count()}")

if __name__ == "__main__":
    run()

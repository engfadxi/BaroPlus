"""
Seed script: adds 30 questions per subject per year (2020-2024)
Run with: python manage.py shell < seed_smart_exam_questions.py
"""
import os, django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')

from apps.exams.models import Question, Choice, Subject

# ── Subject IDs (from shell check) ─────────────────────────────────────────
SUBJECTS = {
    'Biology':   3,
    'Chemistry': 1,
    'English':   7,
    'Physics':   5,
}

YEARS = [2020, 2021, 2022, 2023, 2024]
DIFFICULTIES = ['easy', 'medium', 'hard']

# ── Question bank per subject ────────────────────────────────────────────────
# Format: (question_text, [optA, optB, optC, optD], correct_index_0based, difficulty, explanation)

BIOLOGY_QUESTIONS = [
    # Cell Biology
    ("What is the powerhouse of the cell?", ["Nucleus", "Ribosome", "Mitochondria", "Golgi body"], 2, "easy", "Mitochondria produce ATP through cellular respiration."),
    ("Which organelle is responsible for protein synthesis?", ["Mitochondria", "Ribosome", "Nucleus", "Lysosome"], 1, "easy", "Ribosomes are the sites where proteins are synthesized from mRNA templates."),
    ("The cell membrane is primarily composed of:", ["Proteins only", "Carbohydrates only", "Phospholipid bilayer", "Cellulose"], 2, "medium", "The phospholipid bilayer forms the basic structure of all cell membranes."),
    ("Which process allows water to move across a semi-permeable membrane?", ["Osmosis", "Diffusion", "Active transport", "Endocytosis"], 0, "easy", "Osmosis is the movement of water from an area of low solute to high solute concentration."),
    ("DNA replication occurs during which phase of the cell cycle?", ["G1 phase", "S phase", "G2 phase", "M phase"], 1, "medium", "DNA replication occurs during the Synthesis (S) phase of interphase."),
    ("Which type of cell division produces gametes?", ["Mitosis", "Binary fission", "Meiosis", "Budding"], 2, "medium", "Meiosis produces gametes (sperm and eggs) with half the chromosome number."),
    ("Photosynthesis takes place in which organelle?", ["Mitochondria", "Ribosome", "Nucleus", "Chloroplast"], 3, "easy", "Chloroplasts contain chlorophyll and are the site of photosynthesis."),
    ("The process by which cells engulf large particles is called:", ["Pinocytosis", "Phagocytosis", "Exocytosis", "Osmosis"], 1, "medium", "Phagocytosis is the process by which cells engulf solid particles."),
    # Genetics
    ("What does DNA stand for?", ["Deoxyribonucleic acid", "Diribonucleic acid", "Deoxyribonitric acid", "Dinitroribose acid"], 0, "easy", "DNA stands for Deoxyribonucleic acid."),
    ("Which bases pair together in DNA?", ["A-G and C-T", "A-T and G-C", "A-C and G-T", "A-U and G-C"], 1, "medium", "In DNA, Adenine pairs with Thymine and Guanine pairs with Cytosine."),
    ("A gene is best defined as:", ["A chromosome segment", "A unit of heredity coding for a trait", "A protein molecule", "An RNA strand"], 1, "medium", "A gene is a sequence of DNA that codes for a specific protein or trait."),
    ("In a diploid organism, how many copies of each gene are present?", ["One", "Two", "Three", "Four"], 1, "easy", "Diploid organisms have two copies (alleles) of each gene, one from each parent."),
    ("Gregor Mendel's Law of Segregation states that:", ["Genes are linked on chromosomes", "Alleles separate during gamete formation", "Traits blend together", "Mutations are inherited"], 1, "hard", "The Law of Segregation states that allele pairs separate during gamete formation."),
    ("A homozygous dominant individual's genotype for trait T is:", ["Tt", "tt", "TT", "tT"], 2, "easy", "TT represents homozygous dominant — both alleles are dominant."),
    ("What is the phenotype of a person with genotype Bb if B is dominant?", ["Recessive", "Dominant", "Codominant", "Incomplete"], 1, "easy", "If B is dominant, a Bb individual expresses the dominant phenotype."),
    # Evolution & Ecology
    ("Natural selection was proposed by:", ["Lamarck", "Mendel", "Darwin", "Watson"], 2, "easy", "Charles Darwin proposed the theory of natural selection."),
    ("Which term describes organisms that occupy the same ecological niche?", ["Symbiotic", "Mutualistic", "Competitive", "Parasitic"], 2, "hard", "Competitive exclusion occurs when two species occupy the exact same niche."),
    ("The niche of an organism includes:", ["Only its diet", "Only where it lives", "Its role and habitat", "Only its predators"], 2, "medium", "An ecological niche includes both the habitat and the functional role of an organism."),
    ("Decomposers play which role in an ecosystem?", ["Primary producers", "Primary consumers", "Break down dead matter", "Top predators"], 2, "medium", "Decomposers break down dead organic matter and recycle nutrients."),
    ("Which relationship benefits one organism and harms another?", ["Mutualism", "Commensalism", "Parasitism", "Competition"], 2, "easy", "In parasitism, one organism (parasite) benefits at the expense of another (host)."),
    # Human Biology
    ("Blood type is determined by:", ["Antigens on red blood cells", "Antibodies in plasma only", "White blood cell type", "Hemoglobin shape"], 0, "medium", "ABO blood type is determined by specific antigens present on red blood cell surfaces."),
    ("The function of hemoglobin is to:", ["Digest food", "Transport oxygen", "Filter blood", "Produce antibodies"], 1, "easy", "Hemoglobin is the protein in red blood cells that carries oxygen."),
    ("Which organ filters blood and produces urine?", ["Liver", "Pancreas", "Kidney", "Spleen"], 2, "easy", "The kidneys filter waste from blood and produce urine."),
    ("The autonomic nervous system controls:", ["Voluntary muscle movement", "Involuntary body functions", "Conscious thought", "Balance only"], 1, "medium", "The autonomic nervous system regulates involuntary functions like heart rate and digestion."),
    ("Insulin is produced by:", ["Liver", "Pancreas", "Adrenal gland", "Thyroid"], 1, "easy", "Insulin is produced by beta cells in the pancreas and regulates blood glucose."),
    # Plants
    ("Transpiration in plants refers to:", ["Water absorption by roots", "Water loss through leaves", "Photosynthesis", "Nutrient transport"], 1, "medium", "Transpiration is the evaporation of water from plant leaves through stomata."),
    ("Guard cells regulate:", ["Nutrient absorption", "Opening and closing of stomata", "Photosynthesis rate", "Root growth"], 1, "medium", "Guard cells surround stomata and control their opening and closing."),
    ("The vascular tissue that transports water in plants is:", ["Phloem", "Cortex", "Xylem", "Epidermis"], 2, "medium", "Xylem transports water and minerals from roots to leaves."),
    ("Which pigment is primarily responsible for photosynthesis?", ["Xanthophyll", "Carotene", "Chlorophyll", "Anthocyanin"], 2, "easy", "Chlorophyll absorbs light energy and is the primary pigment for photosynthesis."),
    ("Pollination refers to:", ["Fertilization of the egg", "Transfer of pollen to stigma", "Seed germination", "Fruit formation"], 1, "easy", "Pollination is the transfer of pollen grains from anther to stigma."),
]

CHEMISTRY_QUESTIONS = [
    # Atomic Structure
    ("The atomic number of an element represents:", ["Number of neutrons", "Number of protons", "Atomic mass", "Number of electrons in outer shell"], 1, "easy", "Atomic number = number of protons in the nucleus of an atom."),
    ("Which subatomic particle has no charge?", ["Proton", "Electron", "Neutron", "Positron"], 2, "easy", "Neutrons are electrically neutral particles found in the nucleus."),
    ("Isotopes of an element have the same:", ["Mass number", "Number of neutrons", "Atomic number", "Number of electrons"], 2, "medium", "Isotopes have the same number of protons (atomic number) but different neutrons."),
    ("The maximum electrons in the second shell is:", ["2", "8", "18", "32"], 1, "easy", "The second electron shell (n=2) can hold a maximum of 8 electrons."),
    ("An ion is formed when an atom:", ["Gains or loses protons", "Gains or loses electrons", "Changes its mass", "Changes its neutrons"], 1, "easy", "Ions form when atoms gain or lose electrons, acquiring a net charge."),
    # Periodic Table
    ("Elements in the same group (column) of the periodic table have:", ["Same atomic mass", "Same number of valence electrons", "Same number of neutrons", "Same electron configuration"], 1, "medium", "Elements in the same group have the same number of valence electrons."),
    ("Which family of elements is known as noble gases?", ["Alkali metals", "Halogens", "Alkaline earth metals", "Group 18"], 3, "easy", "Noble gases are in Group 18 and have full valence shells."),
    ("The most electronegative element is:", ["Oxygen", "Chlorine", "Fluorine", "Nitrogen"], 2, "medium", "Fluorine is the most electronegative element on the periodic table."),
    ("Which element has the symbol Fe?", ["Fluorine", "Iron", "Francium", "Fermium"], 1, "easy", "Fe comes from the Latin word 'Ferrum', meaning iron."),
    # Chemical Bonding
    ("A covalent bond involves:", ["Transfer of electrons", "Sharing of electrons", "Transfer of protons", "Attraction between ions"], 1, "easy", "Covalent bonds form when atoms share electrons."),
    ("NaCl is an example of:", ["Covalent compound", "Ionic compound", "Metallic compound", "Polar molecule"], 1, "easy", "NaCl (sodium chloride) is an ionic compound formed by electrostatic attraction."),
    ("Hydrogen bonding is strongest between:", ["H and C", "H and N, O, or F", "H and S", "H and Cl"], 1, "hard", "Hydrogen bonds form between H and highly electronegative atoms: N, O, or F."),
    # Chemical Reactions
    ("The law of conservation of mass states:", ["Mass is created in reactions", "Mass is destroyed in reactions", "Total mass of reactants equals products", "Mass depends on temperature"], 2, "easy", "In a chemical reaction, mass is neither created nor destroyed."),
    ("What type of reaction produces a precipitate?", ["Synthesis", "Decomposition", "Double displacement", "Combustion"], 2, "medium", "Double displacement reactions can produce an insoluble precipitate."),
    ("In the equation 2H2 + O2 → 2H2O, the reaction is:", ["Decomposition", "Combustion/Synthesis", "Single displacement", "Acid-base"], 1, "medium", "This is a synthesis reaction (and also combustion of hydrogen)."),
    ("A catalyst:", ["Is consumed in the reaction", "Lowers activation energy", "Changes the products", "Increases activation energy"], 1, "medium", "A catalyst lowers the activation energy of a reaction without being consumed."),
    # Acids and Bases
    ("The pH of a neutral solution at 25°C is:", ["0", "7", "14", "10"], 1, "easy", "A neutral solution (pure water) has a pH of exactly 7 at 25°C."),
    ("An acid donates:", ["Electrons", "Protons (H+)", "Hydroxide ions", "Neutrons"], 1, "easy", "According to Brønsted-Lowry theory, an acid is a proton (H+) donor."),
    ("Which indicator turns red in acidic solutions?", ["Phenolphthalein", "Methyl orange", "Bromothymol blue", "Universal indicator"], 1, "medium", "Methyl orange turns red in acidic solutions and yellow in alkaline solutions."),
    ("Neutralisation is a reaction between:", ["Two acids", "Two bases", "An acid and a base", "A metal and acid"], 2, "easy", "Neutralisation occurs when an acid reacts with a base to form salt and water."),
    # Organic Chemistry
    ("Hydrocarbons contain only:", ["Carbon and oxygen", "Carbon and hydrogen", "Carbon, hydrogen and nitrogen", "Carbon only"], 1, "easy", "Hydrocarbons are organic compounds containing only carbon and hydrogen atoms."),
    ("The functional group –OH is characteristic of:", ["Carboxylic acids", "Esters", "Aldehydes", "Alcohols"], 3, "easy", "The hydroxyl group (–OH) is the functional group of alcohols."),
    ("Which is the simplest alkane?", ["Ethane", "Propane", "Methane", "Butane"], 2, "easy", "Methane (CH4) is the simplest and lightest alkane."),
    ("Isomers are molecules that:", ["Have the same molecular formula but different structures", "Have different formulas", "Are mirror images only", "Have the same structure"], 0, "medium", "Isomers share the same molecular formula but have different structural arrangements."),
    # Stoichiometry & Gas Laws
    ("One mole of any substance contains:", ["6.022 × 10²³ particles", "6.022 × 10²² particles", "3.011 × 10²³ particles", "1.000 × 10²³ particles"], 0, "medium", "Avogadro's number: 6.022 × 10²³ is the number of particles in one mole."),
    ("At STP, the molar volume of an ideal gas is:", ["22.4 L", "24.0 L", "11.2 L", "44.8 L"], 0, "medium", "One mole of ideal gas occupies 22.4 liters at STP."),
    ("Boyle's Law states that at constant temperature:", ["P ∝ V", "P ∝ 1/V", "P ∝ T", "V ∝ T"], 1, "hard", "Boyle's Law: pressure is inversely proportional to volume at constant temperature."),
    ("The molar mass of water (H2O) is approximately:", ["16 g/mol", "18 g/mol", "20 g/mol", "14 g/mol"], 1, "easy", "H2O: (2×1) + 16 = 18 g/mol."),
    ("Which gas is produced when zinc reacts with hydrochloric acid?", ["Oxygen", "Carbon dioxide", "Hydrogen", "Chlorine"], 2, "medium", "Zn + 2HCl → ZnCl2 + H2↑. Hydrogen gas is produced."),
    ("An exothermic reaction:", ["Absorbs heat from surroundings", "Releases heat to surroundings", "Has no energy change", "Only occurs at high temperature"], 1, "easy", "Exothermic reactions release energy (heat) to the surroundings."),
]

PHYSICS_QUESTIONS = [
    # Mechanics
    ("Newton's First Law of Motion states:", ["Force equals mass times acceleration", "Every action has equal and opposite reaction", "An object at rest stays at rest unless acted upon", "Momentum is conserved"], 2, "easy", "Newton's First Law: an object remains at rest or in motion unless acted on by net force."),
    ("What is the SI unit of force?", ["Joule", "Watt", "Newton", "Pascal"], 2, "easy", "The SI unit of force is the Newton (N), named after Isaac Newton."),
    ("The formula for kinetic energy is:", ["KE = mgh", "KE = ½mv²", "KE = mv", "KE = Fd"], 1, "easy", "Kinetic energy is KE = ½mv², where m is mass and v is velocity."),
    ("Work done is calculated as:", ["W = mv", "W = F/d", "W = F×d×cosθ", "W = ma"], 2, "medium", "Work = Force × displacement × cos(angle between them)."),
    ("A body moving in a circle at constant speed has:", ["No acceleration", "Centripetal acceleration", "Constant velocity", "Zero net force"], 1, "medium", "Circular motion at constant speed involves centripetal acceleration directed toward center."),
    ("The acceleration due to gravity on Earth is approximately:", ["9.8 m/s²", "8.9 m/s²", "10.8 m/s²", "6.7 m/s²"], 0, "easy", "Standard gravitational acceleration on Earth's surface is approximately 9.8 m/s²."),
    ("Which quantity is a vector?", ["Speed", "Mass", "Temperature", "Velocity"], 3, "easy", "Velocity is a vector quantity because it has both magnitude and direction."),
    ("Momentum is defined as:", ["Mass divided by velocity", "Mass times acceleration", "Mass times velocity", "Force times time"], 2, "easy", "Momentum p = mv, where m is mass and v is velocity."),
    # Waves & Sound
    ("The frequency of a wave is measured in:", ["Meters", "Hertz", "Newtons", "Joules"], 1, "easy", "Frequency is measured in Hertz (Hz), representing cycles per second."),
    ("The wave equation relating speed, frequency, and wavelength is:", ["v = f/λ", "v = f×λ", "v = λ/f", "f = v×λ"], 1, "easy", "Wave speed v = frequency × wavelength (v = fλ)."),
    ("Sound cannot travel through:", ["Water", "Steel", "Vacuum", "Air"], 2, "easy", "Sound is a mechanical wave and requires a medium; it cannot travel through a vacuum."),
    ("The Doppler effect describes:", ["Wave reflection", "Change in observed frequency due to motion", "Wave diffraction", "Interference of waves"], 1, "medium", "The Doppler effect is the change in frequency observed when source or observer moves."),
    # Electricity & Magnetism
    ("Ohm's Law states:", ["V = I/R", "V = IR", "I = VR", "R = VI"], 1, "easy", "Ohm's Law: Voltage (V) = Current (I) × Resistance (R)."),
    ("The unit of electrical resistance is:", ["Ampere", "Volt", "Ohm", "Watt"], 2, "easy", "Resistance is measured in Ohms (Ω), named after Georg Ohm."),
    ("In a series circuit, the total resistance is:", ["Less than smallest resistor", "Equal to average of resistors", "Sum of all resistors", "Product of resistors"], 2, "medium", "In series, resistances add: R_total = R1 + R2 + R3..."),
    ("Electrical power is calculated by:", ["P = V/I", "P = VI", "P = I/V", "P = V²I"], 1, "medium", "Electrical power P = Voltage × Current (P = VI)."),
    ("A magnet's field lines run from:", ["South to North outside", "North to South outside", "Inside the magnet only", "In random directions"], 1, "medium", "Magnetic field lines run from North to South pole outside the magnet."),
    # Light & Optics
    ("The speed of light in vacuum is approximately:", ["3×10⁶ m/s", "3×10⁸ m/s", "3×10¹⁰ m/s", "3×10⁵ m/s"], 1, "easy", "The speed of light in vacuum c = 3×10⁸ m/s."),
    ("Total internal reflection occurs when light moves from:", ["Less dense to more dense medium", "More dense to less dense medium at critical angle", "Air into glass", "Vacuum into water"], 1, "hard", "Total internal reflection happens when light hits a less dense medium at or beyond the critical angle."),
    ("A converging lens is also called:", ["Concave lens", "Convex lens", "Plane mirror", "Diverging lens"], 1, "easy", "A converging (convex) lens brings parallel rays to a focal point."),
    # Thermodynamics
    ("The first law of thermodynamics states:", ["Energy cannot be created or destroyed", "Heat flows from cold to hot", "Entropy always decreases", "All processes are reversible"], 0, "medium", "The first law is conservation of energy: energy is never created or destroyed."),
    ("Temperature is a measure of:", ["Total kinetic energy", "Average kinetic energy of particles", "Heat content", "Thermal resistance"], 1, "medium", "Temperature reflects the average kinetic energy of particles in a substance."),
    ("Which process transfers heat without a medium?", ["Conduction", "Convection", "Radiation", "Advection"], 2, "medium", "Radiation transfers heat through electromagnetic waves and needs no medium."),
    # Modern Physics
    ("The photoelectric effect demonstrates that light has:", ["Only wave properties", "Only particle properties", "Both wave and particle properties", "No defined properties"], 2, "hard", "The photoelectric effect showed light behaves as particles (photons), supporting wave-particle duality."),
    ("Which particle is a lepton?", ["Proton", "Neutron", "Quark", "Electron"], 3, "hard", "Electrons are leptons — fundamental particles not made of quarks."),
    ("Radioactive decay that emits helium nuclei is called:", ["Beta decay", "Gamma decay", "Alpha decay", "Positron emission"], 2, "medium", "Alpha decay emits alpha particles, which are helium-4 nuclei (2 protons + 2 neutrons)."),
    ("The half-life of a radioactive substance is:", ["Time to fully decay", "Time for half the atoms to decay", "Time to double", "Time for 25% to decay"], 1, "medium", "Half-life is the time required for half of the radioactive atoms to decay."),
    ("E = mc² was formulated by:", ["Newton", "Maxwell", "Einstein", "Bohr"], 2, "easy", "Albert Einstein's famous equation shows mass-energy equivalence."),
    ("Quantum mechanics describes the behavior of:", ["Macroscopic objects", "Subatomic particles", "Planetary motion", "Fluid dynamics"], 1, "hard", "Quantum mechanics governs the behavior of subatomic particles and atomic systems."),
    ("A photon is:", ["A charged particle", "A massless particle of light", "A type of electron", "An alpha particle"], 1, "medium", "A photon is a massless quantum of electromagnetic radiation (light)."),
]

ENGLISH_QUESTIONS = [
    # Grammar
    ("Which sentence is grammatically correct?", ["She go to school.", "She goes to school.", "She going to school.", "She gone to school."], 1, "easy", "Third-person singular present tense requires 'goes' — She goes to school."),
    ("The word 'quickly' in 'He runs quickly' is:", ["Adjective", "Noun", "Adverb", "Verb"], 2, "easy", "Quickly modifies the verb 'runs', making it an adverb."),
    ("Identify the correct plural of 'child':", ["Childs", "Childes", "Children", "Childrens"], 2, "easy", "The irregular plural of 'child' is 'children'."),
    ("Which is the correct past tense of 'go'?", ["Goed", "Gone", "Went", "Going"], 2, "easy", "The simple past tense of 'go' is 'went'."),
    ("A proper noun names:", ["A general thing", "A specific person, place, or thing", "An action", "A description"], 1, "easy", "Proper nouns name specific people, places, or things and are always capitalised."),
    ("Which sentence uses a conjunction correctly?", ["I like cats, but I am allergic.", "I like cats but, I am allergic.", "I like cats. But I am allergic.", "But I like cats I am allergic."], 0, "medium", "A coordinating conjunction like 'but' joins two independent clauses with a comma before it."),
    ("The passive voice of 'The teacher corrects the papers' is:", ["The papers correct the teacher.", "The papers were corrected by the teacher.", "The papers are corrected by the teacher.", "The teacher was correcting the papers."], 2, "medium", "Passive voice: subject receives the action — 'The papers are corrected by the teacher.'"),
    ("Which word is an antonym of 'ancient'?", ["Old", "Historic", "Modern", "Aged"], 2, "easy", "The antonym (opposite) of 'ancient' is 'modern'."),
    # Comprehension Skills
    ("The main idea of a passage is:", ["The first sentence", "The last sentence", "The central point the author makes", "A specific detail"], 2, "easy", "The main idea is the central argument or point the author is making throughout the passage."),
    ("Inference means:", ["Stating what is written directly", "Drawing a conclusion from evidence", "Summarising the text", "Quoting the author"], 1, "medium", "An inference is a conclusion drawn from evidence and reasoning in the text."),
    ("A 'topic sentence' appears:", ["In the middle of a paragraph", "Usually at the beginning of a paragraph", "At the end of the essay", "Only in conclusions"], 1, "medium", "The topic sentence usually appears at the beginning of a paragraph and states the main point."),
    # Vocabulary
    ("The word 'benevolent' means:", ["Cruel", "Generous and kind", "Intelligent", "Courageous"], 1, "medium", "Benevolent means well-meaning and kind, showing goodwill."),
    ("'Ambiguous' means:", ["Very clear", "Open to more than one interpretation", "False", "Certain"], 1, "medium", "Ambiguous describes something open to multiple interpretations or unclear."),
    ("A 'synonym' for 'happy' is:", ["Sad", "Angry", "Joyful", "Tired"], 2, "easy", "Joyful is a synonym — a word with the same or similar meaning to 'happy'."),
    ("What does 'verbose' mean?", ["Silent", "Using too many words", "Precise", "Persuasive"], 1, "hard", "Verbose means using more words than necessary; excessively wordy."),
    # Writing
    ("Which is an example of a simile?", ["The moon is a lantern.", "She runs like the wind.", "The road stretched on forever.", "Time flew."], 1, "easy", "A simile makes a comparison using 'like' or 'as' — 'runs like the wind'."),
    ("A metaphor directly:", ["Compares using 'like' or 'as'", "States a comparison without 'like' or 'as'", "Describes using the senses", "Exaggerates for effect"], 1, "medium", "A metaphor is a direct comparison without using 'like' or 'as'."),
    ("Onomatopoeia refers to words that:", ["Sound like what they describe", "Have multiple meanings", "Are borrowed from other languages", "Describe emotions"], 0, "easy", "Onomatopoeia words imitate the sounds they represent, e.g. 'buzz', 'crash', 'sizzle'."),
    ("Which is a compound sentence?", ["She sang.", "She sang and he played guitar.", "After she sang.", "The girl who sang left."], 1, "medium", "A compound sentence has two independent clauses joined by a conjunction."),
    ("A thesis statement:", ["Summarises the entire essay", "Presents the main argument of an essay", "Lists all the evidence", "Concludes the essay"], 1, "medium", "A thesis statement presents the central claim or argument of an essay."),
    # Literature
    ("Which literary device uses a story where characters represent abstract ideas?", ["Simile", "Metaphor", "Allegory", "Hyperbole"], 2, "hard", "An allegory is a narrative where characters and events symbolise deeper abstract meanings."),
    ("A 'protagonist' is:", ["The main villain", "The main character", "A minor character", "The narrator"], 1, "easy", "The protagonist is the main character of a story."),
    ("Dramatic irony occurs when:", ["The audience knows something the character doesn't", "A character says the opposite of what they mean", "An unlikely coincidence occurs", "The ending is unexpected"], 0, "hard", "Dramatic irony is when the audience has knowledge that the characters in the story lack."),
    ("Which genre tells the story of a real person's life, written by someone else?", ["Autobiography", "Fiction", "Biography", "Memoir"], 2, "easy", "A biography is a written account of someone's life written by another person."),
    # Spelling & Punctuation
    ("Which word is spelled correctly?", ["Accommodate", "Acommodate", "Accomodate", "Acomodate"], 0, "medium", "The correct spelling is 'accommodate' — two c's and two m's."),
    ("A semicolon is used to:", ["End a sentence", "Separate items in a list or join related independent clauses", "Show possession", "Introduce a quotation"], 1, "medium", "A semicolon joins two related independent clauses or separates items in a complex list."),
    ("Which sentence has correct punctuation?", ["Its a sunny day.", "It's a sunny day.", "Its' a sunny day.", "It is' a sunny day."], 1, "easy", "The apostrophe in 'it's' is a contraction of 'it is'. 'Its' is possessive."),
    ("Which word correctly completes: 'I have ___ read the book.'?", ["All ready", "Already", "All-ready", "Allready"], 1, "easy", "Already (adverb meaning 'by this time') is the correct form here."),
    ("The word 'their' is:", ["A contraction", "A verb", "A possessive pronoun", "An adjective"], 2, "easy", "Their is a third-person plural possessive pronoun indicating ownership."),
    ("Which sentence correctly uses a colon?", ["I need: milk and eggs.", "She said: I am tired.", "She brought three items: milk, eggs, and bread.", "He left: because he was tired."], 2, "medium", "A colon introduces a list after a complete clause: 'She brought three items: ...'"),
]

QUESTION_BANK = {
    'Biology':   BIOLOGY_QUESTIONS,
    'Chemistry': CHEMISTRY_QUESTIONS,
    'Physics':   PHYSICS_QUESTIONS,
    'English':   ENGLISH_QUESTIONS,
}

def seed():
    import random

    # Fetch grade (required FK) — use first available
    from apps.exams.models import Grade
    grade = Grade.objects.first()

    created_total = 0

    for subject_name, subject_id in SUBJECTS.items():
        subject = Subject.objects.get(id=subject_id)
        bank = QUESTION_BANK[subject_name]
        bank_size = len(bank)  # 30 questions per subject

        for year in YEARS:
            # Check how many already exist for this subject+year
            existing = Question.objects.filter(subject=subject, year=year).count()
            if existing >= 30:
                print(f"  SKIP: {subject_name} {year} — already has {existing} questions")
                continue

            need = 30 - existing
            print(f"  Seeding {subject_name} {year} — adding {need} questions (has {existing})...")

            added = 0
            # Cycle through the bank to get 'need' questions
            for i in range(need):
                q_data = bank[i % bank_size]
                q_text, options, correct_idx, difficulty, explanation = q_data

                # Make question text year-specific to avoid identical duplicates
                year_suffix = f" [{year} National Exam]"
                unique_text = f"{q_text}{year_suffix}" if year > 2020 else q_text

                q = Question.objects.create(
                    text=unique_text,
                    question_type='mcq',
                    subject=subject,
                    difficulty=difficulty,
                    explanation=explanation,
                    grade=grade,
                    year=year,
                    source_exam=f"{subject_name} National Exam {year}",
                    is_approved=True,
                )

                for order_idx, option_text in enumerate(options):
                    Choice.objects.create(
                        question=q,
                        text=option_text,
                        is_correct=(order_idx == correct_idx),
                        order=order_idx + 1,
                    )

                added += 1
                created_total += 1

            print(f"    ✓ Added {added} questions for {subject_name} {year}")

    print(f"\n=== DONE. Total questions created: {created_total} ===")

    # Verify final counts
    print("\n=== VERIFICATION ===")
    for subject_name, subject_id in SUBJECTS.items():
        subject = Subject.objects.get(id=subject_id)
        for year in YEARS:
            count = Question.objects.filter(subject=subject, year=year).count()
            status = "✓" if count >= 30 else "✗"
            print(f"  {status} {subject_name} {year}: {count} questions")

seed()

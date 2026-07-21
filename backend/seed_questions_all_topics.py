import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.revisions.models import Subject, Topic, RevisionQuestion

questions_data = {
    # ─── PHYSICS ──────────────────────────────────────────────────────────────
    "Kinematics and Dynamics": [
        {
            "question_text": "An object travels 100 m in 10 seconds at constant velocity. What is its speed?",
            "option_a": "5 m/s",
            "option_b": "10 m/s",
            "option_c": "15 m/s",
            "option_d": "20 m/s",
            "correct_answer": "B",
            "explanation": "Speed = Distance / Time = 100 / 10 = 10 m/s",
            "difficulty": "easy"
        },
        {
            "question_text": "Newton's Second Law of Motion states that Force equals:",
            "option_a": "Mass × Velocity",
            "option_b": "Mass × Acceleration",
            "option_c": "Mass × Distance",
            "option_d": "Acceleration / Mass",
            "correct_answer": "B",
            "explanation": "F = ma, where F is force, m is mass, and a is acceleration.",
            "difficulty": "easy"
        },
        {
            "question_text": "A car accelerates from 0 to 60 m/s in 12 seconds. What is its acceleration?",
            "option_a": "2 m/s²",
            "option_b": "4 m/s²",
            "option_c": "5 m/s²",
            "option_d": "6 m/s²",
            "correct_answer": "C",
            "explanation": "a = (v - u) / t = (60 - 0) / 12 = 5 m/s²",
            "difficulty": "medium"
        },
        {
            "question_text": "Which of the following is a vector quantity?",
            "option_a": "Speed",
            "option_b": "Mass",
            "option_c": "Velocity",
            "option_d": "Temperature",
            "correct_answer": "C",
            "explanation": "Velocity is a vector quantity because it has both magnitude and direction, unlike speed which is scalar.",
            "difficulty": "easy"
        },
        {
            "question_text": "An object is dropped from rest. What is its velocity after 3 seconds? (g = 10 m/s²)",
            "option_a": "10 m/s",
            "option_b": "20 m/s",
            "option_c": "30 m/s",
            "option_d": "40 m/s",
            "correct_answer": "C",
            "explanation": "v = u + gt = 0 + (10 × 3) = 30 m/s",
            "difficulty": "medium"
        },
    ],
    "Electromagnetism": [
        {
            "question_text": "What is the unit of electric charge?",
            "option_a": "Volt",
            "option_b": "Ampere",
            "option_c": "Coulomb",
            "option_d": "Ohm",
            "correct_answer": "C",
            "explanation": "The SI unit of electric charge is the Coulomb (C).",
            "difficulty": "easy"
        },
        {
            "question_text": "Ohm's Law states that Voltage equals:",
            "option_a": "Current + Resistance",
            "option_b": "Current × Resistance",
            "option_c": "Current / Resistance",
            "option_d": "Resistance / Current",
            "correct_answer": "B",
            "explanation": "V = I × R, where V is voltage, I is current, and R is resistance.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which material is the best conductor of electricity?",
            "option_a": "Glass",
            "option_b": "Rubber",
            "option_c": "Copper",
            "option_d": "Plastic",
            "correct_answer": "C",
            "explanation": "Copper is an excellent conductor of electricity due to its free electrons.",
            "difficulty": "easy"
        },
        {
            "question_text": "A magnetic field is produced around a wire when:",
            "option_a": "The wire is stationary",
            "option_b": "The wire is made of copper",
            "option_c": "Electric current flows through it",
            "option_d": "The wire is insulated",
            "correct_answer": "C",
            "explanation": "A moving electric charge (current) creates a magnetic field around the conductor.",
            "difficulty": "medium"
        },
        {
            "question_text": "If a circuit has a resistance of 5 Ohms and a current of 4 Amperes, what is the voltage?",
            "option_a": "1.25 V",
            "option_b": "9 V",
            "option_c": "20 V",
            "option_d": "24 V",
            "correct_answer": "C",
            "explanation": "V = I × R = 4 × 5 = 20 V",
            "difficulty": "medium"
        },
    ],
    "Thermodynamics": [
        {
            "question_text": "The First Law of Thermodynamics is a statement of conservation of:",
            "option_a": "Momentum",
            "option_b": "Energy",
            "option_c": "Mass",
            "option_d": "Charge",
            "correct_answer": "B",
            "explanation": "The First Law of Thermodynamics states that energy cannot be created or destroyed, only transformed.",
            "difficulty": "easy"
        },
        {
            "question_text": "What is the absolute zero temperature in Celsius?",
            "option_a": "0°C",
            "option_b": "-100°C",
            "option_c": "-273.15°C",
            "option_d": "-373°C",
            "correct_answer": "C",
            "explanation": "Absolute zero is −273.15°C or 0 Kelvin, the lowest possible temperature.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which process involves heat transfer through a vacuum?",
            "option_a": "Conduction",
            "option_b": "Convection",
            "option_c": "Radiation",
            "option_d": "Diffusion",
            "correct_answer": "C",
            "explanation": "Radiation is the only heat transfer method that does not require a medium and can travel through a vacuum.",
            "difficulty": "medium"
        },
        {
            "question_text": "During an isothermal process, which quantity remains constant?",
            "option_a": "Pressure",
            "option_b": "Volume",
            "option_c": "Temperature",
            "option_d": "Entropy",
            "correct_answer": "C",
            "explanation": "An isothermal process occurs at constant temperature (iso = same, thermal = temperature).",
            "difficulty": "medium"
        },
        {
            "question_text": "What happens to the entropy of an isolated system over time?",
            "option_a": "It decreases",
            "option_b": "It stays the same",
            "option_c": "It increases or stays constant",
            "option_d": "It fluctuates",
            "correct_answer": "C",
            "explanation": "The Second Law of Thermodynamics states that the entropy of an isolated system always increases or stays the same.",
            "difficulty": "hard"
        },
    ],

    # ─── CHEMISTRY ────────────────────────────────────────────────────────────
    "Organic Chemistry": [
        {
            "question_text": "What is the main element present in all organic compounds?",
            "option_a": "Hydrogen",
            "option_b": "Oxygen",
            "option_c": "Carbon",
            "option_d": "Nitrogen",
            "correct_answer": "C",
            "explanation": "Carbon is the backbone of all organic compounds because it forms four bonds and can create chains, rings, and branches.",
            "difficulty": "easy"
        },
        {
            "question_text": "What is the molecular formula of methane?",
            "option_a": "CH2",
            "option_b": "CH4",
            "option_c": "C2H6",
            "option_d": "C2H4",
            "correct_answer": "B",
            "explanation": "Methane (CH4) is the simplest alkane, consisting of one carbon atom bonded to four hydrogen atoms.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which functional group is present in alcohols?",
            "option_a": "-COOH",
            "option_b": "-CHO",
            "option_c": "-OH",
            "option_d": "-NH2",
            "correct_answer": "C",
            "explanation": "Alcohols are characterized by the hydroxyl group (-OH) attached to a carbon atom.",
            "difficulty": "easy"
        },
        {
            "question_text": "What type of reaction occurs when ethene reacts with hydrogen to form ethane?",
            "option_a": "Substitution",
            "option_b": "Elimination",
            "option_c": "Addition",
            "option_d": "Oxidation",
            "correct_answer": "C",
            "explanation": "Hydrogenation of ethene (C2H4 + H2 → C2H6) is an addition reaction where atoms add across the double bond.",
            "difficulty": "medium"
        },
        {
            "question_text": "Isomers are compounds that have:",
            "option_a": "The same molecular formula but different structures",
            "option_b": "Different molecular formulas and structures",
            "option_c": "The same structure but different formulas",
            "option_d": "The same physical properties but different chemical properties",
            "correct_answer": "A",
            "explanation": "Isomers share the same molecular formula but have different structural arrangements of atoms.",
            "difficulty": "medium"
        },
    ],
    "Chemical Bonding": [
        {
            "question_text": "In an ionic bond, electrons are:",
            "option_a": "Shared equally between atoms",
            "option_b": "Shared unequally",
            "option_c": "Transferred from one atom to another",
            "option_d": "Shared in multiple bonds",
            "correct_answer": "C",
            "explanation": "In ionic bonding, electrons are completely transferred from one atom (usually a metal) to another (usually a non-metal).",
            "difficulty": "easy"
        },
        {
            "question_text": "How many covalent bonds can a carbon atom typically form?",
            "option_a": "2",
            "option_b": "3",
            "option_c": "4",
            "option_d": "6",
            "correct_answer": "C",
            "explanation": "Carbon has 4 valence electrons and can form 4 covalent bonds to achieve a stable octet.",
            "difficulty": "easy"
        },
        {
            "question_text": "What type of bond exists between water molecules?",
            "option_a": "Ionic bond",
            "option_b": "Covalent bond",
            "option_c": "Hydrogen bond",
            "option_d": "Metallic bond",
            "correct_answer": "C",
            "explanation": "Water molecules are held together by hydrogen bonds between the δ+ hydrogen of one molecule and the δ- oxygen of another.",
            "difficulty": "medium"
        },
        {
            "question_text": "Sodium chloride (NaCl) is an example of:",
            "option_a": "A covalent compound",
            "option_b": "An ionic compound",
            "option_c": "A metallic compound",
            "option_d": "A molecular compound",
            "correct_answer": "B",
            "explanation": "NaCl is formed by the transfer of an electron from sodium (Na) to chlorine (Cl), making it an ionic compound.",
            "difficulty": "easy"
        },
        {
            "question_text": "The shape of a water molecule (H2O) is best described as:",
            "option_a": "Linear",
            "option_b": "Trigonal planar",
            "option_c": "Tetrahedral",
            "option_d": "Bent/V-shaped",
            "correct_answer": "D",
            "explanation": "H2O has a bent shape due to the two lone pairs of electrons on oxygen which repel the bonding pairs.",
            "difficulty": "medium"
        },
    ],
    "Acids and Bases": [
        {
            "question_text": "According to the Arrhenius definition, an acid is a substance that:",
            "option_a": "Accepts protons",
            "option_b": "Donates protons",
            "option_c": "Produces H⁺ ions in water",
            "option_d": "Produces OH⁻ ions in water",
            "correct_answer": "C",
            "explanation": "Arrhenius defined an acid as a substance that produces hydrogen ions (H⁺) when dissolved in water.",
            "difficulty": "medium"
        },
        {
            "question_text": "What is the pH of a neutral solution at 25°C?",
            "option_a": "0",
            "option_b": "7",
            "option_c": "10",
            "option_d": "14",
            "correct_answer": "B",
            "explanation": "A neutral solution has a pH of 7, where the concentration of H⁺ ions equals the concentration of OH⁻ ions.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which of the following is a strong acid?",
            "option_a": "Acetic acid (CH3COOH)",
            "option_b": "Carbonic acid (H2CO3)",
            "option_c": "Hydrochloric acid (HCl)",
            "option_d": "Citric acid",
            "correct_answer": "C",
            "explanation": "HCl is a strong acid that fully dissociates in water. Acetic and carbonic acids are weak acids.",
            "difficulty": "easy"
        },
        {
            "question_text": "When an acid reacts with a base, the products are always:",
            "option_a": "An oxide and water",
            "option_b": "A salt and water",
            "option_c": "A gas and a precipitate",
            "option_d": "Two salts",
            "correct_answer": "B",
            "explanation": "A neutralization reaction between an acid and a base produces a salt and water.",
            "difficulty": "easy"
        },
        {
            "question_text": "A solution with pH = 3 is how many times more acidic than a solution with pH = 5?",
            "option_a": "2 times",
            "option_b": "10 times",
            "option_c": "100 times",
            "option_d": "1000 times",
            "correct_answer": "C",
            "explanation": "The pH scale is logarithmic. A difference of 2 pH units means 10² = 100 times more acidic.",
            "difficulty": "hard"
        },
    ],

    # ─── AGRICULTURE ──────────────────────────────────────────────────────────
    "Crop Production": [
        {
            "question_text": "What is photosynthesis?",
            "option_a": "The process by which plants absorb water",
            "option_b": "The process by which plants make food using sunlight",
            "option_c": "The process by which plants release carbon dioxide",
            "option_d": "The process by which plants absorb minerals",
            "correct_answer": "B",
            "explanation": "Photosynthesis is the process where plants use sunlight, water, and CO2 to produce glucose and oxygen.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which nutrient is most important for leafy green growth in crops?",
            "option_a": "Phosphorus (P)",
            "option_b": "Potassium (K)",
            "option_c": "Nitrogen (N)",
            "option_d": "Calcium (Ca)",
            "correct_answer": "C",
            "explanation": "Nitrogen is essential for the production of chlorophyll and promotes lush, green, leafy growth.",
            "difficulty": "easy"
        },
        {
            "question_text": "What is crop rotation?",
            "option_a": "Planting the same crop in the same field every year",
            "option_b": "Rotating irrigation equipment around a field",
            "option_c": "Growing different crops in the same area across seasons",
            "option_d": "Rotating seeds before planting",
            "correct_answer": "C",
            "explanation": "Crop rotation involves planting different crops in sequence to maintain soil health and reduce pests.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which method of irrigation is most water-efficient?",
            "option_a": "Flood irrigation",
            "option_b": "Sprinkler irrigation",
            "option_c": "Drip irrigation",
            "option_d": "Furrow irrigation",
            "correct_answer": "C",
            "explanation": "Drip irrigation delivers water directly to the root zone, minimizing evaporation and runoff, making it the most water-efficient.",
            "difficulty": "medium"
        },
        {
            "question_text": "What is the primary purpose of using fertilizers in crop production?",
            "option_a": "To kill weeds",
            "option_b": "To supply essential nutrients to the soil",
            "option_c": "To kill pests",
            "option_d": "To improve the water retention of soil",
            "correct_answer": "B",
            "explanation": "Fertilizers supply essential nutrients like nitrogen, phosphorus, and potassium that soil may lack for optimal crop growth.",
            "difficulty": "easy"
        },
    ],
    "Soil Science": [
        {
            "question_text": "What percentage of soil volume is typically made up of organic matter in fertile soil?",
            "option_a": "1–5%",
            "option_b": "25–30%",
            "option_c": "45–50%",
            "option_d": "70–80%",
            "correct_answer": "A",
            "explanation": "Organic matter typically makes up about 1–5% of fertile topsoil volume, yet it is vital for soil health.",
            "difficulty": "medium"
        },
        {
            "question_text": "Which soil type has the best water retention?",
            "option_a": "Sandy soil",
            "option_b": "Clay soil",
            "option_c": "Loamy soil",
            "option_d": "Gravel",
            "correct_answer": "B",
            "explanation": "Clay soils have very small particles that pack tightly, making them excellent at retaining water but poor at drainage.",
            "difficulty": "easy"
        },
        {
            "question_text": "What is humus?",
            "option_a": "A type of rock",
            "option_b": "Decomposed organic matter in soil",
            "option_c": "A type of fertilizer",
            "option_d": "A mineral found in sandy soils",
            "correct_answer": "B",
            "explanation": "Humus is the dark organic material formed from the decomposition of plant and animal matter, improving soil fertility.",
            "difficulty": "easy"
        },
        {
            "question_text": "Soil erosion is most effectively prevented by:",
            "option_a": "Deep ploughing",
            "option_b": "Removing all vegetation",
            "option_c": "Planting cover crops",
            "option_d": "Adding sand to soil",
            "correct_answer": "C",
            "explanation": "Cover crops bind the soil with their roots and protect its surface from wind and rain erosion.",
            "difficulty": "medium"
        },
        {
            "question_text": "What does soil pH measure?",
            "option_a": "The amount of nitrogen in soil",
            "option_b": "The water content of soil",
            "option_c": "The acidity or alkalinity of soil",
            "option_d": "The mineral content of soil",
            "correct_answer": "C",
            "explanation": "Soil pH measures how acidic or alkaline the soil is on a scale of 0–14, affecting nutrient availability.",
            "difficulty": "easy"
        },
    ],
    "Animal Husbandry": [
        {
            "question_text": "Which of the following is a ruminant animal?",
            "option_a": "Pig",
            "option_b": "Chicken",
            "option_c": "Cow",
            "option_d": "Dog",
            "correct_answer": "C",
            "explanation": "Cows are ruminants — they have a four-chambered stomach and chew cud to digest grass and other plant material.",
            "difficulty": "easy"
        },
        {
            "question_text": "What is the main purpose of selective breeding in livestock?",
            "option_a": "To reduce the size of herds",
            "option_b": "To improve desirable traits in offspring",
            "option_c": "To increase animal diseases",
            "option_d": "To reduce milk production",
            "correct_answer": "B",
            "explanation": "Selective breeding involves choosing animals with desirable traits (e.g., high milk yield, fast growth) to produce improved offspring.",
            "difficulty": "easy"
        },
        {
            "question_text": "Vaccination in animals is used primarily to:",
            "option_a": "Increase milk production",
            "option_b": "Improve feed conversion",
            "option_c": "Prevent infectious diseases",
            "option_d": "Speed up reproduction",
            "correct_answer": "C",
            "explanation": "Vaccination stimulates the immune system to produce antibodies that protect animals against specific infectious diseases.",
            "difficulty": "easy"
        },
        {
            "question_text": "The practice of keeping animals in a confined space to maximize production is called:",
            "option_a": "Free-range farming",
            "option_b": "Extensive farming",
            "option_c": "Intensive farming",
            "option_d": "Pastoral farming",
            "correct_answer": "C",
            "explanation": "Intensive farming involves raising large numbers of animals in confined spaces with controlled feeding to maximize output.",
            "difficulty": "medium"
        },
        {
            "question_text": "Which feed supplement is commonly added to livestock diet to promote bone development?",
            "option_a": "Vitamin C",
            "option_b": "Calcium and Phosphorus",
            "option_c": "Iron",
            "option_d": "Vitamin B12",
            "correct_answer": "B",
            "explanation": "Calcium and Phosphorus are the two key minerals required for proper bone and tooth development in livestock.",
            "difficulty": "medium"
        },
    ],

    # ─── HISTORY ──────────────────────────────────────────────────────────────
    "Ancient Civilizations": [
        {
            "question_text": "Which river is associated with the Ancient Egyptian civilization?",
            "option_a": "The Amazon",
            "option_b": "The Nile",
            "option_c": "The Tigris",
            "option_d": "The Indus",
            "correct_answer": "B",
            "explanation": "Ancient Egypt developed along the banks of the Nile River, which provided fertile land and water for agriculture.",
            "difficulty": "easy"
        },
        {
            "question_text": "The ancient civilization of Mesopotamia developed in the region that is today:",
            "option_a": "Egypt",
            "option_b": "China",
            "option_c": "Iraq",
            "option_d": "India",
            "correct_answer": "C",
            "explanation": "Mesopotamia, meaning 'land between rivers' (Tigris and Euphrates), corresponds to modern-day Iraq.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which ancient civilization is credited with the invention of writing (cuneiform)?",
            "option_a": "The Egyptians",
            "option_b": "The Greeks",
            "option_c": "The Romans",
            "option_d": "The Sumerians",
            "correct_answer": "D",
            "explanation": "The Sumerians of Mesopotamia developed cuneiform, one of the earliest writing systems, around 3000 BCE.",
            "difficulty": "medium"
        },
        {
            "question_text": "The Great Pyramid of Giza was built as a tomb for which Pharaoh?",
            "option_a": "Ramesses II",
            "option_b": "Tutankhamun",
            "option_c": "Khufu (Cheops)",
            "option_d": "Cleopatra",
            "correct_answer": "C",
            "explanation": "The Great Pyramid of Giza was built around 2560 BCE as a tomb for the Egyptian Pharaoh Khufu (also known as Cheops).",
            "difficulty": "medium"
        },
        {
            "question_text": "What was the primary function of the Roman Colosseum?",
            "option_a": "A temple for worship",
            "option_b": "A marketplace",
            "option_c": "An amphitheatre for public spectacles",
            "option_d": "A palace for emperors",
            "correct_answer": "C",
            "explanation": "The Colosseum was a large amphitheatre used for gladiatorial contests, animal hunts, and public spectacles.",
            "difficulty": "easy"
        },
    ],
    "World War II": [
        {
            "question_text": "When did World War II begin?",
            "option_a": "1935",
            "option_b": "1937",
            "option_c": "1939",
            "option_d": "1941",
            "correct_answer": "C",
            "explanation": "WWII began on September 1, 1939, when Nazi Germany invaded Poland, prompting Britain and France to declare war.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which event brought the United States into World War II?",
            "option_a": "The invasion of Poland",
            "option_b": "The Battle of Britain",
            "option_c": "The attack on Pearl Harbor",
            "option_d": "The fall of France",
            "correct_answer": "C",
            "explanation": "Japan's surprise attack on the US naval base at Pearl Harbor, Hawaii on December 7, 1941, brought the US into WWII.",
            "difficulty": "easy"
        },
        {
            "question_text": "The D-Day invasion on June 6, 1944 took place on the beaches of:",
            "option_a": "Italy",
            "option_b": "Greece",
            "option_c": "Normandy, France",
            "option_d": "Belgium",
            "correct_answer": "C",
            "explanation": "Operation Overlord (D-Day) was the Allied invasion of Nazi-occupied France at Normandy on June 6, 1944.",
            "difficulty": "medium"
        },
        {
            "question_text": "Who led Nazi Germany as its Führer during World War II?",
            "option_a": "Benito Mussolini",
            "option_b": "Joseph Stalin",
            "option_c": "Adolf Hitler",
            "option_d": "Heinrich Himmler",
            "correct_answer": "C",
            "explanation": "Adolf Hitler was the dictator of Nazi Germany from 1933 until his death in April 1945.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which two atomic bombs were dropped on Japan in 1945?",
            "option_a": "Berlin and Tokyo",
            "option_b": "Hiroshima and Nagasaki",
            "option_c": "Osaka and Kyoto",
            "option_d": "Nagasaki and Kyoto",
            "correct_answer": "B",
            "explanation": "The US dropped atomic bombs on Hiroshima on August 6 and Nagasaki on August 9, 1945, leading to Japan's surrender.",
            "difficulty": "easy"
        },
    ],
    "The Cold War": [
        {
            "question_text": "The Cold War was primarily a conflict between which two superpowers?",
            "option_a": "The USA and China",
            "option_b": "The USA and the USSR",
            "option_c": "The UK and the USSR",
            "option_d": "The USA and Germany",
            "correct_answer": "B",
            "explanation": "The Cold War (1947–1991) was a geopolitical tension between the United States and the Soviet Union (USSR).",
            "difficulty": "easy"
        },
        {
            "question_text": "What was the 'Iron Curtain'?",
            "option_a": "A physical steel wall dividing Berlin",
            "option_b": "The metaphorical boundary dividing Europe between Western and Soviet-influenced Eastern bloc",
            "option_c": "A military alliance between Eastern European countries",
            "option_d": "A US foreign policy doctrine",
            "correct_answer": "B",
            "explanation": "The 'Iron Curtain' was the term coined by Winston Churchill for the political and ideological division of Europe after WWII.",
            "difficulty": "medium"
        },
        {
            "question_text": "Which event in 1962 brought the US and USSR closest to nuclear war?",
            "option_a": "The Berlin Blockade",
            "option_b": "The Korean War",
            "option_c": "The Cuban Missile Crisis",
            "option_d": "The Vietnam War",
            "correct_answer": "C",
            "explanation": "The Cuban Missile Crisis (October 1962) was a 13-day confrontation over Soviet missiles in Cuba, the closest point to nuclear war.",
            "difficulty": "medium"
        },
        {
            "question_text": "The Berlin Wall fell in which year?",
            "option_a": "1985",
            "option_b": "1987",
            "option_c": "1989",
            "option_d": "1991",
            "correct_answer": "C",
            "explanation": "The Berlin Wall fell on November 9, 1989, symbolizing the end of the Cold War and the reunification of Germany.",
            "difficulty": "easy"
        },
        {
            "question_text": "NATO was formed in 1949 as a response to:",
            "option_a": "German aggression",
            "option_b": "Japanese expansion",
            "option_c": "Soviet expansion and communist threat in Europe",
            "option_d": "The Korean War",
            "correct_answer": "C",
            "explanation": "NATO (North Atlantic Treaty Organization) was established to provide collective defense against the perceived Soviet communist threat in Europe.",
            "difficulty": "medium"
        },
    ],

    # ─── ECONOMICS ────────────────────────────────────────────────────────────
    "Microeconomics Principles": [
        {
            "question_text": "The Law of Demand states that, all else being equal, as price increases:",
            "option_a": "Demand increases",
            "option_b": "Demand decreases",
            "option_c": "Demand stays the same",
            "option_d": "Supply increases",
            "correct_answer": "B",
            "explanation": "The Law of Demand: there is an inverse relationship between price and quantity demanded — higher price = lower demand.",
            "difficulty": "easy"
        },
        {
            "question_text": "Opportunity cost is best defined as:",
            "option_a": "The total cost of a product",
            "option_b": "The value of the next best alternative forgone",
            "option_c": "The profit earned from a decision",
            "option_d": "The price paid in the market",
            "correct_answer": "B",
            "explanation": "Opportunity cost is the value of the best alternative you give up when making a choice.",
            "difficulty": "easy"
        },
        {
            "question_text": "When supply increases and demand stays the same, the equilibrium price will:",
            "option_a": "Increase",
            "option_b": "Stay the same",
            "option_c": "Decrease",
            "option_d": "Double",
            "correct_answer": "C",
            "explanation": "An increase in supply with constant demand creates a surplus, pushing the equilibrium price down.",
            "difficulty": "medium"
        },
        {
            "question_text": "A perfectly competitive market is characterized by:",
            "option_a": "A single seller dominating the market",
            "option_b": "Many sellers selling identical products with free entry and exit",
            "option_c": "A few large firms controlling the market",
            "option_d": "High barriers to entry",
            "correct_answer": "B",
            "explanation": "Perfect competition has many buyers and sellers, homogeneous products, and no barriers to entry or exit.",
            "difficulty": "medium"
        },
        {
            "question_text": "What is a monopoly?",
            "option_a": "A market with many competing sellers",
            "option_b": "A market with only two sellers",
            "option_c": "A market dominated by a single seller",
            "option_d": "A government-controlled market",
            "correct_answer": "C",
            "explanation": "A monopoly exists when a single firm is the sole supplier of a product with no close substitutes.",
            "difficulty": "easy"
        },
    ],
    "Macroeconomics": [
        {
            "question_text": "GDP stands for:",
            "option_a": "General Domestic Product",
            "option_b": "Gross Domestic Product",
            "option_c": "Global Demand Price",
            "option_d": "Growth Driven Policy",
            "correct_answer": "B",
            "explanation": "GDP (Gross Domestic Product) measures the total monetary value of all goods and services produced within a country in a given period.",
            "difficulty": "easy"
        },
        {
            "question_text": "Inflation is defined as:",
            "option_a": "A decrease in the general price level",
            "option_b": "A sustained increase in the general price level",
            "option_c": "An increase in a country's GDP",
            "option_d": "A decrease in unemployment",
            "correct_answer": "B",
            "explanation": "Inflation refers to the sustained and general rise in the price level of goods and services over time.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which government policy is used to control inflation by raising interest rates?",
            "option_a": "Fiscal policy",
            "option_b": "Monetary policy",
            "option_c": "Trade policy",
            "option_d": "Supply-side policy",
            "correct_answer": "B",
            "explanation": "Monetary policy, managed by central banks, uses tools like interest rate changes to control inflation and money supply.",
            "difficulty": "medium"
        },
        {
            "question_text": "Unemployment that occurs when workers are between jobs is called:",
            "option_a": "Structural unemployment",
            "option_b": "Cyclical unemployment",
            "option_c": "Frictional unemployment",
            "option_d": "Seasonal unemployment",
            "correct_answer": "C",
            "explanation": "Frictional unemployment is short-term unemployment that arises when people are transitioning between jobs.",
            "difficulty": "medium"
        },
        {
            "question_text": "A budget deficit occurs when a government's:",
            "option_a": "Revenue exceeds expenditure",
            "option_b": "Expenditure exceeds revenue",
            "option_c": "Exports exceed imports",
            "option_d": "GDP growth rate is zero",
            "correct_answer": "B",
            "explanation": "A budget deficit happens when a government spends more than it earns in tax revenue in a given period.",
            "difficulty": "easy"
        },
    ],
    "International Trade": [
        {
            "question_text": "Comparative advantage means a country should produce goods it can produce:",
            "option_a": "At the highest quality",
            "option_b": "At the lowest opportunity cost",
            "option_c": "In the largest quantities",
            "option_d": "At the fastest rate",
            "correct_answer": "B",
            "explanation": "Comparative advantage occurs when a country can produce a good at a lower opportunity cost than other countries.",
            "difficulty": "medium"
        },
        {
            "question_text": "A tariff is a:",
            "option_a": "Limit on the quantity of imports",
            "option_b": "Government subsidy for exports",
            "option_c": "Tax imposed on imported goods",
            "option_d": "Free trade agreement",
            "correct_answer": "C",
            "explanation": "A tariff is a tax placed on imported goods to make them more expensive and protect domestic industries.",
            "difficulty": "easy"
        },
        {
            "question_text": "Which international organization regulates global trade rules?",
            "option_a": "IMF",
            "option_b": "World Bank",
            "option_c": "WTO",
            "option_d": "UNICEF",
            "correct_answer": "C",
            "explanation": "The World Trade Organization (WTO) sets and enforces international trade rules and resolves trade disputes between member nations.",
            "difficulty": "easy"
        },
        {
            "question_text": "A trade surplus occurs when a country's:",
            "option_a": "Imports exceed exports",
            "option_b": "Exports exceed imports",
            "option_c": "Government spends more than it earns",
            "option_d": "Inflation rate is very low",
            "correct_answer": "B",
            "explanation": "A trade surplus means a country exports more goods and services than it imports, resulting in a net inflow of money.",
            "difficulty": "easy"
        },
        {
            "question_text": "Exchange rate depreciation of a country's currency will most likely:",
            "option_a": "Make imports cheaper",
            "option_b": "Make exports cheaper for foreign buyers",
            "option_c": "Reduce the country's exports",
            "option_d": "Decrease foreign investment",
            "correct_answer": "B",
            "explanation": "When a currency depreciates, it becomes cheaper for foreign buyers to purchase that country's exports, boosting export competitiveness.",
            "difficulty": "hard"
        },
    ],
}


def seed_questions():
    print("Seeding questions and answers...")
    total_created = 0
    total_skipped = 0

    for topic_name, questions in questions_data.items():
        try:
            topic = Topic.objects.get(topic_name=topic_name)
        except Topic.DoesNotExist:
            print(f"  [SKIP] Topic not found: {topic_name}")
            continue

        for i, q in enumerate(questions, start=1):
            obj, created = RevisionQuestion.objects.get_or_create(
                topic=topic,
                question_text=q['question_text'],
                defaults={
                    'option_a': q['option_a'],
                    'option_b': q['option_b'],
                    'option_c': q['option_c'],
                    'option_d': q['option_d'],
                    'correct_answer': q['correct_answer'],
                    'explanation': q['explanation'],
                    'difficulty': q['difficulty'],
                }
            )
            if created:
                print(f"  [{topic_name}] Q{i}: Created")
                total_created += 1
            else:
                print(f"  [{topic_name}] Q{i}: Already exists")
                total_skipped += 1

    print(f"\nDone! Created: {total_created} | Skipped (already exist): {total_skipped}")


seed_questions()

import os
import django
import random

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'baroplus.settings')
django.setup()

from apps.academics.models import Subject, Grade, School
from apps.exams.models import Question, Choice

def seed():
    print("Seeding database...")

    # Create dummy school and grade if they don't exist
    school, _ = School.objects.get_or_create(
        name="Global High School",
        type="high_school",
        city="Mogadishu",
        address="123 Main St",
        code="GHS001"
    )
    grade, _ = Grade.objects.get_or_create(
        name="Grade 12",
        level="secondary",
        school=school
    )

    subjects_data = {
        "Chemistry": {
            "topic": "Organic Chemistry Basics",
            "questions": [
                {
                    "q": "What is the simplest alkane?",
                    "options": [("Methane", True), ("Ethane", False), ("Propane", False), ("Butane", False)],
                    "exp": "Methane (CH4) is the simplest alkane."
                },
                {
                    "q": "Which element is the basis of organic chemistry?",
                    "options": [("Carbon", True), ("Oxygen", False), ("Hydrogen", False), ("Nitrogen", False)],
                    "exp": "Carbon forms the backbone of all organic molecules."
                },
                {
                    "q": "What is the functional group of an alcohol?",
                    "options": [("-OH", True), ("-COOH", False), ("-CHO", False), ("-NH2", False)],
                    "exp": "The hydroxyl group (-OH) defines alcohols."
                },
                {
                    "q": "Which of these is a noble gas?",
                    "options": [("Neon", True), ("Oxygen", False), ("Nitrogen", False), ("Fluorine", False)],
                    "exp": "Neon is a noble gas, group 18 of the periodic table."
                },
                {
                    "q": "What is the pH of pure water at 25°C?",
                    "options": [("7", True), ("0", False), ("14", False), ("5", False)],
                    "exp": "Pure water is neutral, with a pH of exactly 7."
                },
                {
                    "q": "Which acid is found in the stomach?",
                    "options": [("Hydrochloric acid", True), ("Sulfuric acid", False), ("Nitric acid", False), ("Acetic acid", False)],
                    "exp": "HCl (hydrochloric acid) is naturally produced in the stomach."
                },
                {
                    "q": "What is the chemical symbol for Gold?",
                    "options": [("Au", True), ("Ag", False), ("Gd", False), ("Go", False)],
                    "exp": "Au comes from the Latin word 'Aurum'."
                },
                {
                    "q": "How many states of matter are conventionally recognized?",
                    "options": [("4", True), ("3", False), ("5", False), ("2", False)],
                    "exp": "Solid, Liquid, Gas, and Plasma are the 4 main states."
                },
                {
                    "q": "What type of bond involves sharing of electrons?",
                    "options": [("Covalent", True), ("Ionic", False), ("Hydrogen", False), ("Metallic", False)],
                    "exp": "Covalent bonds occur when atoms share electron pairs."
                },
                {
                    "q": "What is the atomic number of Oxygen?",
                    "options": [("8", True), ("6", False), ("16", False), ("12", False)],
                    "exp": "Oxygen is element number 8 on the periodic table."
                }
            ]
        },
        "Biology": {
            "topic": "Cellular Energy",
            "questions": [
                {
                    "q": "Which organelle is known as the powerhouse of the cell?",
                    "options": [("Mitochondria", True), ("Nucleus", False), ("Ribosome", False), ("Golgi Apparatus", False)],
                    "exp": "Mitochondria generate most of the cell's supply of ATP."
                },
                {
                    "q": "What process do plants use to convert sunlight into food?",
                    "options": [("Photosynthesis", True), ("Respiration", False), ("Fermentation", False), ("Transpiration", False)],
                    "exp": "Plants use photosynthesis to make glucose."
                },
                {
                    "q": "What is the primary energy currency of the cell?",
                    "options": [("ATP", True), ("DNA", False), ("RNA", False), ("Glucose", False)],
                    "exp": "Adenosine Triphosphate (ATP) stores and provides energy."
                },
                {
                    "q": "Where does glycolysis occur?",
                    "options": [("Cytoplasm", True), ("Mitochondria", False), ("Nucleus", False), ("Chloroplast", False)],
                    "exp": "Glycolysis takes place in the cytoplasm of the cell."
                },
                {
                    "q": "What is the byproduct of anaerobic respiration in humans?",
                    "options": [("Lactic Acid", True), ("Ethanol", False), ("Carbon Dioxide", False), ("Oxygen", False)],
                    "exp": "Lactic acid builds up in muscles during intense exercise."
                },
                {
                    "q": "Which pigment is responsible for the green color in plants?",
                    "options": [("Chlorophyll", True), ("Carotene", False), ("Melanin", False), ("Xanthophyll", False)],
                    "exp": "Chlorophyll absorbs light energy for photosynthesis."
                },
                {
                    "q": "What gas is released during photosynthesis?",
                    "options": [("Oxygen", True), ("Carbon Dioxide", False), ("Nitrogen", False), ("Hydrogen", False)],
                    "exp": "Oxygen is a byproduct of the light-dependent reactions."
                },
                {
                    "q": "How many ATP molecules are roughly produced in aerobic respiration?",
                    "options": [("36-38", True), ("2", False), ("4", False), ("12-14", False)],
                    "exp": "Aerobic respiration is highly efficient, producing up to 38 ATP."
                },
                {
                    "q": "What is the starting molecule for glycolysis?",
                    "options": [("Glucose", True), ("Pyruvate", False), ("Acetyl-CoA", False), ("Citric Acid", False)],
                    "exp": "Glucose is broken down to extract energy."
                },
                {
                    "q": "In which cellular organelle does photosynthesis occur?",
                    "options": [("Chloroplast", True), ("Mitochondria", False), ("Vacuole", False), ("Lysosome", False)],
                    "exp": "Chloroplasts contain chlorophyll where photosynthesis occurs."
                }
            ]
        },
        "Physics": {
            "topic": "Mechanics",
            "questions": [
                {
                    "q": "What is the unit of force?",
                    "options": [("Newton", True), ("Joule", False), ("Watt", False), ("Pascal", False)],
                    "exp": "Force is measured in Newtons (N)."
                },
                {
                    "q": "What is Newton's First Law also known as?",
                    "options": [("Law of Inertia", True), ("Law of Acceleration", False), ("Law of Gravity", False), ("Law of Thermodynamics", False)],
                    "exp": "An object in motion stays in motion due to inertia."
                },
                {
                    "q": "What is the formula for calculating speed?",
                    "options": [("Distance/Time", True), ("Mass*Acceleration", False), ("Work/Time", False), ("Force*Distance", False)],
                    "exp": "Speed is the distance traveled per unit of time."
                },
                {
                    "q": "What is the acceleration due to gravity on Earth?",
                    "options": [("9.8 m/s²", True), ("9.8 km/s", False), ("10 m/s", False), ("8.9 m/s²", False)],
                    "exp": "Earth's gravity accelerates objects at 9.8 m/s²."
                },
                {
                    "q": "What kind of energy does a moving object possess?",
                    "options": [("Kinetic", True), ("Potential", False), ("Thermal", False), ("Chemical", False)],
                    "exp": "Kinetic energy is the energy of motion."
                },
                {
                    "q": "Who formulated the laws of motion?",
                    "options": [("Isaac Newton", True), ("Albert Einstein", False), ("Galileo Galilei", False), ("Nikola Tesla", False)],
                    "exp": "Sir Isaac Newton published the three laws of motion in 1687."
                },
                {
                    "q": "What is the rate of change of velocity?",
                    "options": [("Acceleration", True), ("Speed", False), ("Displacement", False), ("Momentum", False)],
                    "exp": "Acceleration is how quickly velocity changes over time."
                },
                {
                    "q": "What force opposes motion between two surfaces?",
                    "options": [("Friction", True), ("Gravity", False), ("Tension", False), ("Normal Force", False)],
                    "exp": "Friction is the resistance to motion."
                },
                {
                    "q": "What is the product of mass and velocity?",
                    "options": [("Momentum", True), ("Force", False), ("Inertia", False), ("Work", False)],
                    "exp": "Momentum (p) = mass (m) * velocity (v)."
                },
                {
                    "q": "What is the unit of work?",
                    "options": [("Joule", True), ("Newton", False), ("Watt", False), ("Ampere", False)],
                    "exp": "Work and energy are measured in Joules (J)."
                }
            ]
        },
        "English": {
            "topic": "Grammar and Syntax",
            "questions": [
                {
                    "q": "What is a noun?",
                    "options": [("A person, place, or thing", True), ("An action word", False), ("A describing word", False), ("A joining word", False)],
                    "exp": "Nouns represent entities like people, places, concepts, and things."
                },
                {
                    "q": "Which sentence uses the correct form of 'there'?",
                    "options": [("They left their coats there.", True), ("They left they're coats there.", False), ("There leaving now.", False), ("Their going to the store.", False)],
                    "exp": "'Their' is possessive, 'there' is a place, and 'they're' means they are."
                },
                {
                    "q": "What is an adjective?",
                    "options": [("A word that describes a noun", True), ("An action word", False), ("A word that connects sentences", False), ("A replacement for a noun", False)],
                    "exp": "Adjectives modify or describe nouns."
                },
                {
                    "q": "Identify the verb in this sentence: 'The quick brown fox jumps over the lazy dog.'",
                    "options": [("jumps", True), ("fox", False), ("quick", False), ("over", False)],
                    "exp": "'Jumps' is the action taking place."
                },
                {
                    "q": "Which of these is a preposition?",
                    "options": [("Under", True), ("Beautiful", False), ("Quickly", False), ("Because", False)],
                    "exp": "Prepositions show relationship in space or time, like 'under'."
                },
                {
                    "q": "What is the plural of 'child'?",
                    "options": [("Children", True), ("Childs", False), ("Childrens", False), ("Childes", False)],
                    "exp": "'Children' is an irregular plural noun."
                },
                {
                    "q": "Choose the correct synonym for 'happy'.",
                    "options": [("Joyful", True), ("Sad", False), ("Angry", False), ("Tired", False)],
                    "exp": "Joyful and happy have similar meanings."
                },
                {
                    "q": "What punctuation ends a question?",
                    "options": [("Question mark", True), ("Period", False), ("Comma", False), ("Exclamation point", False)],
                    "exp": "A question mark (?) is used at the end of an interrogative sentence."
                },
                {
                    "q": "Which word is an adverb?",
                    "options": [("Quickly", True), ("Quick", False), ("Car", False), ("Run", False)],
                    "exp": "Adverbs typically end in -ly and describe verbs, adjectives, or other adverbs."
                },
                {
                    "q": "What is the past tense of 'run'?",
                    "options": [("Ran", True), ("Runned", False), ("Running", False), ("Runs", False)],
                    "exp": "The irregular past tense of run is ran."
                }
            ]
        }
    }

    colors = ['#3B82F6', '#10B981', '#8B5CF6', '#F59E0B']

    for i, (subj_name, data) in enumerate(subjects_data.items()):
        # Create Main Subject
        subject, _ = Subject.objects.get_or_create(
            name=subj_name,
            grade=grade,
            defaults={'color': colors[i], 'is_core': True}
        )
        print(f"Created/Found Subject: {subject.name}")

        # Create Topic
        topic_name = data["topic"]
        topic, _ = Subject.objects.get_or_create(
            name=topic_name,
            grade=grade,
            parent_subject=subject,
            defaults={'color': colors[i]}
        )
        print(f"Created/Found Topic: {topic.name}")

        # Create Questions
        questions = data["questions"]
        for q_data in questions:
            question, created = Question.objects.get_or_create(
                text=q_data["q"],
                subject=topic,  # Attach to the topic, not the main subject
                defaults={
                    'question_type': 'multiple_choice',
                    'difficulty': 'medium',
                    'explanation': q_data["exp"],
                    'is_approved': True,
                    'grade': grade
                }
            )
            
            if created:
                options = q_data["options"]
                random.shuffle(options) # Shuffle options
                for order, (text, is_correct) in enumerate(options):
                    Choice.objects.create(
                        question=question,
                        text=text,
                        is_correct=is_correct,
                        order=order
                    )
        
        print(f"Added {len(questions)} questions for {topic.name}")

    print("Seeding complete!")

if __name__ == '__main__':
    seed()

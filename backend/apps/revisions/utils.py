import io
from datetime import datetime
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer
from reportlab.lib.enums import TA_CENTER
from reportlab.lib import colors

def generate_topic_qa_pdf(topic, questions):
    """
    Generates a PDF containing all questions and answers for a given Topic.
    Returns a BytesIO object.
    """
    buffer = io.BytesIO()
    
    # Create the PDF document
    # A4 page size, standard margins
    doc = SimpleDocTemplate(
        buffer,
        pagesize=A4,
        rightMargin=50,
        leftMargin=50,
        topMargin=50,
        bottomMargin=50,
        title=f"{topic.subject.subject_name} - {topic.topic_name} Revision Q&A"
    )

    story = []
    styles = getSampleStyleSheet()
    
    # Custom Styles
    title_style = ParagraphStyle(
        'TitleStyle',
        parent=styles['Heading1'],
        alignment=TA_CENTER,
        fontSize=24,
        spaceAfter=20,
        textColor=colors.HexColor('#1E3A8A')  # Primary Navy
    )
    
    header_style = ParagraphStyle(
        'HeaderStyle',
        parent=styles['Normal'],
        alignment=TA_CENTER,
        fontSize=12,
        spaceAfter=30,
        textColor=colors.HexColor('#6B7280')  # Gray
    )
    
    question_title_style = ParagraphStyle(
        'QuestionTitleStyle',
        parent=styles['Heading3'],
        fontSize=14,
        spaceAfter=5,
        textColor=colors.HexColor('#1E3A8A')
    )
    
    question_text_style = ParagraphStyle(
        'QuestionTextStyle',
        parent=styles['Normal'],
        fontSize=12,
        spaceAfter=10,
        leading=16
    )
    
    answer_title_style = ParagraphStyle(
        'AnswerTitleStyle',
        parent=styles['Heading4'],
        fontSize=12,
        spaceAfter=5,
        textColor=colors.HexColor('#10B981')  # Green
    )
    
    answer_text_style = ParagraphStyle(
        'AnswerTextStyle',
        parent=styles['Normal'],
        fontSize=12,
        spaceAfter=25,
        leading=16,
        textColor=colors.HexColor('#374151')  # Dark Gray
    )

    # 1. Document Header
    story.append(Paragraph("BaroPlus Revision", title_style))
    
    header_text = f"<b>Subject:</b> {topic.subject.subject_name}<br/>"
    header_text += f"<b>Topic:</b> {topic.topic_name}<br/>"
    header_text += f"<b>Generated on:</b> {datetime.now().strftime('%B %d, %Y')}<br/>"
    header_text += f"<b>Total Questions:</b> {len(questions)}"
    
    story.append(Paragraph(header_text, header_style))
    story.append(Spacer(1, 20))

    # 2. Questions and Answers loop
    for i, q in enumerate(questions, start=1):
        # Question Block
        story.append(Paragraph(f"Question {i}", question_title_style))
        story.append(Paragraph(q.question_text, question_text_style))

        # Answer Block — show only the correct option text, NOT the A/B/C/D choices
        story.append(Paragraph("Answer", answer_title_style))

        correct_option_text = q.correct_option_text  # uses the model property
        answer_content = correct_option_text or "(No answer provided)"

        if q.explanation:
            answer_content += f"<br/><br/><b>Explanation:</b> {q.explanation}"

        story.append(Paragraph(answer_content, answer_text_style))

    # Build the PDF
    def add_page_number(canvas, doc):
        canvas.saveState()
        canvas.setFont('Helvetica', 9)
        page_number_text = f"Page {doc.page}"
        canvas.drawCentredString(A4[0] / 2.0, 30, page_number_text)
        canvas.restoreState()

    doc.build(story, onFirstPage=add_page_number, onLaterPages=add_page_number)
    
    buffer.seek(0)
    return buffer

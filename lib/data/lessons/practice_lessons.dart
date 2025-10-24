import '../../models/lesson_model.dart';

class PracticeLessons {
  // 1. Bài tập tổng hợp Module 1
  static Lesson getBasicPractice() {
    return Lesson(
      id: 'p001',
      title: 'Bài tập tổng hợp',
      type: 'practice',
      content: LessonContent(
        title: 'Bài tập tổng hợp - Ngữ pháp cơ bản',
        sections: [
          LessonSection(
            heading: 'Hướng dẫn',
            content: 'Bài tập này kiểm tra kiến thức về:',
            bulletPoints: [
              'Thì hiện tại đơn',
              'Thì hiện tại tiếp diễn',
              'Thì quá khứ đơn',
              'Thì tương lai đơn',
            ],
          ),
        ],
        examples: [],
        exercises: [
          LessonExercise(
            id: 'p001_01',
            question: 'She _____ to work every day.',
            options: ['go', 'goes', 'going', 'went'],
            correctAnswer: 1,
            explanation: 'Dùng "goes" vì thì hiện tại đơn, chủ ngữ "She"',
          ),
          LessonExercise(
            id: 'p001_02',
            question: 'I _____ TV right now.',
            options: ['watch', 'am watching', 'watched', 'will watch'],
            correctAnswer: 1,
            explanation: 'Dùng "am watching" vì có "right now" - hiện tại tiếp diễn',
          ),
          LessonExercise(
            id: 'p001_03',
            question: 'They _____ the meeting yesterday.',
            options: ['attend', 'attends', 'attended', 'attending'],
            correctAnswer: 2,
            explanation: 'Dùng "attended" vì có "yesterday" - quá khứ đơn',
          ),
          LessonExercise(
            id: 'p001_04',
            question: 'We _____ lunch at the moment.',
            options: ['have', 'has', 'having', 'are having'],
            correctAnswer: 3,
            explanation: 'Dùng "are having" vì "at the moment" - hiện tại tiếp diễn',
          ),
          LessonExercise(
            id: 'p001_05',
            question: 'He _____ his homework last night.',
            options: ['finish', 'finishes', 'finished', 'finishing'],
            correctAnswer: 2,
            explanation: 'Dùng "finished" vì "last night" - quá khứ đơn',
          ),
          LessonExercise(
            id: 'p001_06',
            question: 'The company _____ a new product next month.',
            options: ['launch', 'launches', 'will launch', 'launching'],
            correctAnswer: 2,
            explanation: 'Dùng "will launch" vì "next month" - tương lai đơn',
          ),
          LessonExercise(
            id: 'p001_07',
            question: '_____ you speak English?',
            options: ['Do', 'Does', 'Did', 'Are'],
            correctAnswer: 0,
            explanation: 'Dùng "Do" cho câu hỏi hiện tại đơn với "you"',
          ),
          LessonExercise(
            id: 'p001_08',
            question: 'She _____ coffee every morning.',
            options: ['drink', 'drinks', 'drinking', 'drank'],
            correctAnswer: 1,
            explanation: 'Dùng "drinks" - hiện tại đơn với "She"',
          ),
          LessonExercise(
            id: 'p001_09',
            question: 'Look! The children _____ in the park.',
            options: ['play', 'plays', 'played', 'are playing'],
            correctAnswer: 3,
            explanation: 'Dùng "are playing" vì có "Look!" - hiện tại tiếp diễn',
          ),
          LessonExercise(
            id: 'p001_10',
            question: 'I _____ visit my grandparents tomorrow.',
            options: ['will', 'am', 'do', 'was'],
            correctAnswer: 0,
            explanation: 'Dùng "will" vì "tomorrow" - tương lai đơn',
          ),
          LessonExercise(
            id: 'p001_11',
            question: 'They _____ in London in 2020.',
            options: ['live', 'lives', 'lived', 'living'],
            correctAnswer: 2,
            explanation: 'Dùng "lived" vì "in 2020" - quá khứ đơn',
          ),
          LessonExercise(
            id: 'p001_12',
            question: 'He _____ not like vegetables.',
            options: ['do', 'does', 'is', 'did'],
            correctAnswer: 1,
            explanation: 'Dùng "does" cho phủ định hiện tại đơn với "He"',
          ),
          LessonExercise(
            id: 'p001_13',
            question: 'We _____ to the cinema last weekend.',
            options: ['go', 'goes', 'went', 'going'],
            correctAnswer: 2,
            explanation: 'Dùng "went" vì "last weekend" - quá khứ đơn',
          ),
          LessonExercise(
            id: 'p001_14',
            question: 'She _____ a book at the moment.',
            options: ['read', 'reads', 'is reading', 'will read'],
            correctAnswer: 2,
            explanation: 'Dùng "is reading" vì "at the moment" - hiện tại tiếp diễn',
          ),
          LessonExercise(
            id: 'p001_15',
            question: 'The train _____ at 8 AM tomorrow.',
            options: ['leave', 'leaves', 'left', 'leaving'],
            correctAnswer: 1,
            explanation: 'Dùng "leaves" vì lịch trình cố định - hiện tại đơn',
          ),
        ],
      ),
    );
  }

  // 2. Luyện tập Part 5 - Set 1
  static Lesson getPart5Test1() {
    return Lesson(
      id: 'p5_test_1',
      title: 'Luyện tập Part 5 - Set 1',
      type: 'practice',
      content: LessonContent(
        title: 'Part 5 Practice Test - Set 1',
        sections: [
          LessonSection(
            heading: 'Instructions',
            content: 'Complete the sentences by choosing the best answer (A, B, C, or D).',
            bulletPoints: [
              '20 questions',
              'Mix of grammar and vocabulary',
              'Time limit: 10 minutes',
            ],
          ),
        ],
        examples: [],
        exercises: [
          LessonExercise(
            id: 'p5_01',
            question: 'The manager _____ the report yesterday.',
            options: ['review', 'reviewed', 'reviewing', 'reviews'],
            correctAnswer: 1,
            explanation: 'Dùng "reviewed" (quá khứ đơn) vì có "yesterday"',
          ),
          LessonExercise(
            id: 'p5_02',
            question: 'All employees must _____ the new policy.',
            options: ['follow', 'follows', 'following', 'followed'],
            correctAnswer: 0,
            explanation: 'Sau "must" dùng động từ nguyên mẫu',
          ),
          LessonExercise(
            id: 'p5_03',
            question: 'The meeting will be held _____ Conference Room A.',
            options: ['at', 'in', 'on', 'for'],
            correctAnswer: 1,
            explanation: 'Dùng "in" cho phòng kín',
          ),
          LessonExercise(
            id: 'p5_04',
            question: 'Ms. Johnson is responsible _____ training new staff.',
            options: ['for', 'to', 'with', 'at'],
            correctAnswer: 0,
            explanation: 'Cụm từ "responsible for" = chịu trách nhiệm về',
          ),
          LessonExercise(
            id: 'p5_05',
            question: 'The new product was _____ launched last month.',
            options: ['success', 'successful', 'successfully', 'succeed'],
            correctAnswer: 2,
            explanation: 'Dùng trạng từ "successfully" bổ nghĩa cho động từ "launched"',
          ),
          LessonExercise(
            id: 'p5_06',
            question: '_____ the weather is bad, we will postpone the event.',
            options: ['Because', 'Although', 'If', 'While'],
            correctAnswer: 2,
            explanation: 'Dùng "If" cho câu điều kiện',
          ),
          LessonExercise(
            id: 'p5_07',
            question: 'Please submit your application _____ Friday.',
            options: ['by', 'until', 'at', 'in'],
            correctAnswer: 0,
            explanation: 'Dùng "by" = trước thời hạn (deadline)',
          ),
          LessonExercise(
            id: 'p5_08',
            question: 'The company _____ expand into new markets next year.',
            options: ['plan', 'plans', 'planning', 'to plan'],
            correctAnswer: 1,
            explanation: 'Dùng "plans" (hiện tại đơn) cho kế hoạch tương lai',
          ),
          LessonExercise(
            id: 'p5_09',
            question: 'She has worked here _____ five years.',
            options: ['since', 'for', 'during', 'in'],
            correctAnswer: 1,
            explanation: 'Dùng "for" + khoảng thời gian',
          ),
          LessonExercise(
            id: 'p5_10',
            question: 'The contract must be _____ by both parties.',
            options: ['sign', 'signed', 'signing', 'signs'],
            correctAnswer: 1,
            explanation: 'Câu bị động: be + V3/ed',
          ),
          LessonExercise(
            id: 'p5_11',
            question: 'Our sales team works _____ to meet targets.',
            options: ['hard', 'hardly', 'harder', 'hardest'],
            correctAnswer: 0,
            explanation: 'Dùng "hard" (trạng từ) = chăm chỉ',
          ),
          LessonExercise(
            id: 'p5_12',
            question: 'The director, _____ is very experienced, will lead the project.',
            options: ['who', 'which', 'whose', 'whom'],
            correctAnswer: 0,
            explanation: 'Dùng "who" thay thế cho người (the director)',
          ),
          LessonExercise(
            id: 'p5_13',
            question: 'We need to _____ our inventory before the sale.',
            options: ['check', 'checks', 'checking', 'checked'],
            correctAnswer: 0,
            explanation: 'Sau "need to" dùng động từ nguyên mẫu',
          ),
          LessonExercise(
            id: 'p5_14',
            question: 'The staff meeting is scheduled _____ 2 PM.',
            options: ['at', 'in', 'on', 'for'],
            correctAnswer: 0,
            explanation: 'Dùng "at" với giờ cụ thể',
          ),
          LessonExercise(
            id: 'p5_15',
            question: '_____ the delay, the project was completed on time.',
            options: ['Despite', 'Although', 'Because', 'Since'],
            correctAnswer: 0,
            explanation: 'Dùng "Despite" + danh từ = mặc dù',
          ),
          LessonExercise(
            id: 'p5_16',
            question: 'Employees should _____ their managers about any problems.',
            options: ['inform', 'informs', 'informed', 'informing'],
            correctAnswer: 0,
            explanation: 'Sau "should" dùng động từ nguyên mẫu',
          ),
          LessonExercise(
            id: 'p5_17',
            question: 'The company\'s _____ increased by 15% last quarter.',
            options: ['revenue', 'revenues', 'revenueing', 'revenued'],
            correctAnswer: 0,
            explanation: 'Dùng "revenue" (danh từ không đếm được)',
          ),
          LessonExercise(
            id: 'p5_18',
            question: 'We look forward to _____ from you soon.',
            options: ['hear', 'hears', 'hearing', 'heard'],
            correctAnswer: 2,
            explanation: 'Sau "look forward to" dùng V-ing',
          ),
          LessonExercise(
            id: 'p5_19',
            question: 'The new office is _____ than the old one.',
            options: ['large', 'larger', 'largest', 'largely'],
            correctAnswer: 1,
            explanation: 'Dùng "larger" (so sánh hơn) vì có "than"',
          ),
          LessonExercise(
            id: 'p5_20',
            question: 'All documents _____ be filed before 5 PM.',
            options: ['must', 'should', 'can', 'may'],
            correctAnswer: 0,
            explanation: 'Dùng "must" thể hiện yêu cầu bắt buộc',
          ),
        ],
      ),
    );
  }

  // Map để lấy lesson theo ID
  static Map<String, Lesson Function()> lessonMap = {
    'p001': getBasicPractice,
    'p5_test_1': getPart5Test1,
  };

  static Lesson? getLessonById(String id) {
    final lessonBuilder = lessonMap[id];
    return lessonBuilder?.call();
  }
}
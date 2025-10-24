import '../../models/lesson_model.dart';

class GrammarLessons {
  static Lesson getPresentSimple() {
    return Lesson(
      id: 'g001',
      title: 'Thì hiện tại đơn (Present Simple)',
      type: 'grammar',
      content: LessonContent(
        title: 'Thì hiện tại đơn - Present Simple',
        sections: [
          // 1. Định nghĩa
          LessonSection(
            heading: '1. Định nghĩa',
            content: 'Thì hiện tại đơn dùng để diễn tả:',
            bulletPoints: [
              'Thói quen, hành động lặp đi lặp lại',
              'Sự thật hiển nhiên, chân lý',
              'Lịch trình, thời gian biểu cố định',
              'Sở thích, khả năng',
            ],
          ),
          
          // 2. Công thức
          LessonSection(
            heading: '2. Công thức',
            content: '**Câu khẳng định:**\n'
                'S + V(s/es) + O\n'
                '- I/You/We/They + V (nguyên mẫu)\n'
                '- He/She/It + V-s/es\n\n'
                '**Câu phủ định:**\n'
                'S + do/does + not + V (nguyên mẫu)\n'
                '- I/You/We/They + do not (don\'t) + V\n'
                '- He/She/It + does not (doesn\'t) + V\n\n'
                '**Câu nghi vấn:**\n'
                'Do/Does + S + V (nguyên mẫu)?',
          ),
          
          // 3. Cách thêm s/es
          LessonSection(
            heading: '3. Cách thêm s/es vào động từ',
            content: 'Với ngôi thứ 3 số ít (he, she, it):',
            bulletPoints: [
              'Thông thường: thêm -s (work → works)',
              'Tận cùng -o, -s, -x, -ch, -sh: thêm -es (go → goes, watch → watches)',
              'Tận cùng phụ âm + y: đổi y → ies (study → studies)',
              'Động từ bất quy tắc: have → has',
            ],
          ),
          
          // 4. Dấu hiệu nhận biết
          LessonSection(
            heading: '4. Dấu hiệu nhận biết',
            content: 'Các trạng từ tần suất:',
            bulletPoints: [
              'always, usually, often, sometimes, rarely, seldom, never',
              'every day/week/month/year',
              'once/twice a week',
              'in the morning/afternoon/evening',
            ],
          ),
        ],
        
        // Ví dụ
        examples: [
          LessonExample(
            sentence: 'I work in an office.',
            translation: 'Tôi làm việc ở văn phòng.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'She goes to school every day.',
            translation: 'Cô ấy đi học mỗi ngày.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'The sun rises in the east.',
            translation: 'Mặt trời mọc ở phía đông.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'They don\'t like coffee.',
            translation: 'Họ không thích cà phê.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'Does he play tennis?',
            translation: 'Anh ấy có chơi tennis không?',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'He go to work by bus. ❌',
            translation: '(Sai: phải là "goes")',
            isCorrect: false,
          ),
          LessonExample(
            sentence: 'She don\'t understand. ❌',
            translation: '(Sai: phải là "doesn\'t")',
            isCorrect: false,
          ),
        ],
        
        // Bài tập
        exercises: [
          LessonExercise(
            id: 'ex001',
            question: 'She _____ to work every morning.',
            options: ['go', 'goes', 'going', 'went'],
            correctAnswer: 1,
            explanation: 'Dùng "goes" vì chủ ngữ là "She" (ngôi thứ 3 số ít)',
          ),
          LessonExercise(
            id: 'ex002',
            question: 'They _____ in London.',
            options: ['lives', 'living', 'live', 'lived'],
            correctAnswer: 2,
            explanation: 'Dùng "live" vì chủ ngữ là "They" (số nhiều)',
          ),
          LessonExercise(
            id: 'ex003',
            question: 'He _____ play football on weekends.',
            options: ['don\'t', 'doesn\'t', 'isn\'t', 'aren\'t'],
            correctAnswer: 1,
            explanation: 'Dùng "doesn\'t" vì chủ ngữ là "He" (ngôi thứ 3 số ít)',
          ),
          LessonExercise(
            id: 'ex004',
            question: '_____ you speak English?',
            options: ['Do', 'Does', 'Is', 'Are'],
            correctAnswer: 0,
            explanation: 'Dùng "Do" vì chủ ngữ là "you"',
          ),
          LessonExercise(
            id: 'ex005',
            question: 'The Earth _____ around the Sun.',
            options: ['move', 'moves', 'moving', 'moved'],
            correctAnswer: 1,
            explanation: 'Dùng "moves" vì đây là chân lý và "Earth" là ngôi thứ 3 số ít',
          ),
        ],
      ),
    );
  }
  
  // Thêm các bài học khác
  static Lesson getPresentContinuous() {
    return Lesson(
      id: 'g002',
      title: 'Thì hiện tại tiếp diễn (Present Continuous)',
      type: 'grammar',
      content: LessonContent(
        title: 'Thì hiện tại tiếp diễn - Present Continuous',
        sections: [
          LessonSection(
            heading: '1. Định nghĩa',
            content: 'Thì hiện tại tiếp diễn dùng để diễn tả:',
            bulletPoints: [
              'Hành động đang xảy ra tại thời điểm nói',
              'Hành động xảy ra xung quanh thời điểm nói',
              'Kế hoạch trong tương lai gần',
              'Phàn nàn về điều gì đó (với always)',
            ],
          ),
          LessonSection(
            heading: '2. Công thức',
            content: '**Câu khẳng định:**\n'
                'S + am/is/are + V-ing\n\n'
                '**Câu phủ định:**\n'
                'S + am/is/are + not + V-ing\n\n'
                '**Câu nghi vấn:**\n'
                'Am/Is/Are + S + V-ing?',
          ),
          LessonSection(
            heading: '3. Cách thêm -ing',
            content: 'Quy tắc thêm -ing:',
            bulletPoints: [
              'Thông thường: thêm -ing (work → working)',
              'Tận cùng -e: bỏ e, thêm -ing (make → making)',
              'Tận cùng 1 phụ âm + 1 nguyên âm + 1 phụ âm: gấp đôi phụ âm cuối (run → running)',
              'Tận cùng -ie: đổi ie → y + ing (lie → lying)',
            ],
          ),
          LessonSection(
            heading: '4. Dấu hiệu nhận biết',
            content: 'Các từ/cụm từ:',
            bulletPoints: [
              'now, right now, at the moment, at present',
              'Look! Listen! Be careful!',
              'today, this week/month/year',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'I am working now.',
            translation: 'Tôi đang làm việc bây giờ.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'She is studying English this week.',
            translation: 'Cô ấy đang học tiếng Anh tuần này.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'Look! They are playing football.',
            translation: 'Nhìn kìa! Họ đang chơi bóng đá.',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'ex101',
            question: 'I _____ TV right now.',
            options: ['watch', 'am watching', 'watches', 'watching'],
            correctAnswer: 1,
            explanation: 'Dùng "am watching" vì có "right now"',
          ),
        ],
      ),
    );
  }
  
  // 3. Thì quá khứ đơn
  static Lesson getPastSimple() {
    return Lesson(
      id: 'g003',
      title: 'Thì quá khứ đơn (Past Simple)',
      type: 'grammar',
      content: LessonContent(
        title: 'Thì quá khứ đơn - Past Simple',
        sections: [
          LessonSection(
            heading: '1. Công thức',
            content: '**Câu khẳng định:** S + V-ed/V2\n'
                '**Câu phủ định:** S + did not (didn\'t) + V\n'
                '**Câu nghi vấn:** Did + S + V?',
          ),
          LessonSection(
            heading: '2. Cách thêm -ed',
            content: 'Quy tắc với động từ có quy tắc:',
            bulletPoints: [
              'Thêm -ed: work → worked',
              'Tận cùng -e: thêm -d (like → liked)',
              'Phụ âm + y: đổi y → ied (study → studied)',
              'Nguyên âm + y: thêm -ed (play → played)',
              'Gấp đôi phụ âm cuối: stop → stopped',
            ],
          ),
          LessonSection(
            heading: '3. Dấu hiệu nhận biết',
            content: 'Các trạng từ:',
            bulletPoints: [
              'yesterday, last week/month/year',
              'ago (2 days ago)',
              'in + năm trong quá khứ (in 2020)',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'I worked yesterday.',
            translation: 'Tôi đã làm việc hôm qua.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'She didn\'t go to school last week.',
            translation: 'Cô ấy không đi học tuần trước.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'Did you watch TV last night?',
            translation: 'Bạn có xem TV tối qua không?',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'ex201',
            question: 'She _____ to London last year.',
            options: ['go', 'goes', 'went', 'going'],
            correctAnswer: 2,
            explanation: 'Dùng "went" (quá khứ của go) vì có "last year"',
          ),
          LessonExercise(
            id: 'ex202',
            question: 'They _____ watch the movie yesterday.',
            options: ['don\'t', 'doesn\'t', 'didn\'t', 'not'],
            correctAnswer: 2,
            explanation: 'Dùng "didn\'t" cho câu phủ định quá khứ',
          ),
        ],
      ),
    );
  }

  // 4. Thì tương lai đơn
  static Lesson getFutureSimple() {
    return Lesson(
      id: 'g004',
      title: 'Thì tương lai đơn (Future Simple)',
      type: 'grammar',
      content: LessonContent(
        title: 'Thì tương lai đơn - Future Simple',
        sections: [
          LessonSection(
            heading: '1. Công thức',
            content: '**Câu khẳng định:** S + will + V\n'
                '**Câu phủ định:** S + will not (won\'t) + V\n'
                '**Câu nghi vấn:** Will + S + V?',
          ),
          LessonSection(
            heading: '2. Cách dùng',
            content: 'Dùng để diễn tả:',
            bulletPoints: [
              'Dự đoán trong tương lai',
              'Quyết định tức thời',
              'Lời hứa, đề nghị',
            ],
          ),
          LessonSection(
            heading: '3. Dấu hiệu nhận biết',
            content: 'Các từ khóa:',
            bulletPoints: [
              'tomorrow, next week/month/year',
              'in the future',
              'soon, someday',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'I will call you tomorrow.',
            translation: 'Tôi sẽ gọi cho bạn ngày mai.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'She won\'t come to the party.',
            translation: 'Cô ấy sẽ không đến bữa tiệc.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'Will you help me?',
            translation: 'Bạn sẽ giúp tôi chứ?',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'ex301',
            question: 'I _____ visit my parents next week.',
            options: ['will', 'would', 'am', 'going'],
            correctAnswer: 0,
            explanation: 'Dùng "will" cho thì tương lai đơn',
          ),
          LessonExercise(
            id: 'ex302',
            question: 'She _____ not attend the meeting tomorrow.',
            options: ['will', 'is', 'does', 'has'],
            correctAnswer: 0,
            explanation: 'Dùng "will not" cho câu phủ định tương lai',
          ),
        ],
      ),
    );
  }

  // Module 3: Part 5

  // 5. Giới thiệu Part 5
  static Lesson getPart5Intro() {
    return Lesson(
      id: 'g005',
      title: 'Giới thiệu Part 5',
      type: 'grammar',
      content: LessonContent(
        title: 'Part 5 - Incomplete Sentences',
        sections: [
          LessonSection(
            heading: '1. Tổng quan Part 5',
            content: 'Part 5 gồm 30 câu điền vào chỗ trống',
            bulletPoints: [
              'Thời gian khuyến nghị: 10-15 phút',
              'Mỗi câu có 4 đáp án',
              'Kiểm tra ngữ pháp và từ vựng',
            ],
          ),
          LessonSection(
            heading: '2. Các dạng bài thường gặp',
            content: 'Dạng câu hỏi:',
            bulletPoints: [
              'Dạng từ (word form)',
              'Thì của động từ',
              'Giới từ',
              'Liên từ',
              'Đại từ quan hệ',
              'So sánh',
            ],
          ),
          LessonSection(
            heading: '3. Chiến lược làm bài',
            content: 'Tips:',
            bulletPoints: [
              'Đọc cả câu trước khi chọn đáp án',
              'Xác định từ loại cần điền',
              'Loại trừ đáp án sai',
              'Không dành quá nhiều thời gian cho 1 câu',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'The meeting will be held _____ 3 PM.\nA. at  B. in  C. on  D. for',
            translation: 'Cuộc họp sẽ được tổ chức lúc 3 giờ chiều. → Đáp án: A',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'ex401',
            question: 'The report must be _____ by Friday.',
            options: ['submit', 'submitted', 'submitting', 'submits'],
            correctAnswer: 1,
            explanation: 'Dùng "submitted" (bị động) vì báo cáo được nộp',
          ),
        ],
      ),
    );
  }

  // 6. Các dạng động từ trong Part 5
  static Lesson getPart5Verbs() {
    return Lesson(
      id: 'g006',
      title: 'Các dạng động từ',
      type: 'grammar',
      content: LessonContent(
        title: 'Động từ trong Part 5',
        sections: [
          LessonSection(
            heading: '1. Thì của động từ',
            content: 'Xác định thì dựa vào:',
            bulletPoints: [
              'Trạng từ chỉ thời gian',
              'Ngữ cảnh câu',
              'Động từ khác trong câu',
            ],
          ),
          LessonSection(
            heading: '2. Câu bị động',
            content: 'Công thức: be + V3/ed',
            bulletPoints: [
              'Sử dụng khi chủ ngữ bị tác động',
              'Chú ý thì của "be"',
            ],
          ),
          LessonSection(
            heading: '3. Động từ nguyên mẫu vs V-ing',
            content: 'Phân biệt:',
            bulletPoints: [
              'to + V: sau want, plan, decide...',
              'V-ing: sau enjoy, finish, avoid...',
              'V nguyên: sau modal verbs (can, will, must...)',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'The document was _____ yesterday.\nA. sign  B. signed  C. signing  D. signs',
            translation: 'Tài liệu đã được ký hôm qua. → Đáp án: B',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'We plan _____ a new office.\nA. open  B. opened  C. to open  D. opening',
            translation: 'Chúng tôi dự định mở văn phòng mới. → Đáp án: C',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'ex501',
            question: 'The product will be _____ next month.',
            options: ['launch', 'launched', 'launching', 'launches'],
            correctAnswer: 1,
            explanation: 'Dùng "launched" (bị động) với "will be"',
          ),
          LessonExercise(
            id: 'ex502',
            question: 'She enjoys _____ with her colleagues.',
            options: ['work', 'to work', 'working', 'works'],
            correctAnswer: 2,
            explanation: 'Sau "enjoy" dùng V-ing',
          ),
          LessonExercise(
            id: 'ex503',
            question: 'Employees must _____ the policy.',
            options: ['follow', 'follows', 'followed', 'following'],
            correctAnswer: 0,
            explanation: 'Sau "must" dùng động từ nguyên mẫu',
          ),
        ],
      ),
    );
  }

  // Cập nhật lessonMap
  static Map<String, Lesson Function()> lessonMap = {
    'g001': getPresentSimple,
    'g002': getPresentContinuous,
    'g003': getPastSimple,        // ✅ Thêm
    'g004': getFutureSimple,       // ✅ Thêm
    'g005': getPart5Intro,         // ✅ Thêm
    'g006': getPart5Verbs,         // ✅ Thêm
  };

  static Lesson? getLessonById(String id) {
    final lessonBuilder = lessonMap[id];
    return lessonBuilder?.call();
  }
}
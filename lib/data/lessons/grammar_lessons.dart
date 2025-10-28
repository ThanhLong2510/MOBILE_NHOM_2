import '../../models/lesson_model.dart';

class GrammarLessons {
  // ==================== EXISTING BEGINNER LESSONS ====================
  // g001: Present Simple
  // g002: Present Continuous
  // g003: Past Simple
  // g004: Future Simple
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

  // ==================== INTERMEDIATE LESSONS ====================
  
  // G101: Thì hiện tại hoàn thành
  static Lesson getPresentPerfect() {
    return Lesson(
      id: 'g101',
      title: 'Thì hiện tại hoàn thành',
      type: 'grammar',
      content: LessonContent(
        title: 'Present Perfect Tense',
        sections: [
          LessonSection(
            heading: '📌 Công thức',
            content: 'Cách sử dụng thì hiện tại hoàn thành:',
            bulletPoints: [
              'Khẳng định: S + have/has + V3/ed',
              'Phủ định: S + have/has + not + V3/ed',
              'Nghi vấn: Have/Has + S + V3/ed?',
              'He/She/It dùng "has", các ngôi còn lại dùng "have"',
            ],
          ),
          LessonSection(
            heading: '🎯 Cách dùng',
            content: 'Thì hiện tại hoàn thành được dùng để:',
            bulletPoints: [
              'Hành động bắt đầu trong quá khứ, kéo dài đến hiện tại (và có thể tiếp tục)',
              'Hành động vừa mới xảy ra (just, recently)',
              'Kinh nghiệm trong đời (ever, never)',
              'Hành động đã hoàn thành nhưng kết quả còn liên quan đến hiện tại',
            ],
          ),
          LessonSection(
            heading: '⏰ Dấu hiệu nhận biết',
            content: 'Các trạng từ thường gặp:',
            bulletPoints: [
              'already (đã... rồi), yet (chưa - câu phủ định/nghi vấn)',
              'just (vừa mới), recently (gần đây)',
              'ever (đã từng), never (chưa bao giờ)',
              'since (từ khi - mốc thời gian), for (trong khoảng - khoảng thời gian)',
              'so far (cho đến nay), up to now (đến bây giờ)',
              'before (trước đây)',
            ],
          ),
          LessonSection(
            heading: '⚠️ Lưu ý',
            content: 'Phân biệt since vs for:',
            bulletPoints: [
              'SINCE + mốc thời gian: since 2010, since Monday, since last year',
              'FOR + khoảng thời gian: for 5 years, for 2 months, for a long time',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'I have lived here for 5 years.',
            translation: 'Tôi đã sống ở đây được 5 năm. (vẫn đang sống)',
          ),
          LessonExample(
            sentence: 'She has just finished her homework.',
            translation: 'Cô ấy vừa mới hoàn thành bài tập.',
          ),
          LessonExample(
            sentence: 'Have you ever been to Japan?',
            translation: 'Bạn đã từng đến Nhật Bản chưa?',
          ),
          LessonExample(
            sentence: 'They have worked here since 2015.',
            translation: 'Họ đã làm việc ở đây từ năm 2015.',
          ),
          LessonExample(
            sentence: 'I haven\'t seen him recently.',
            translation: 'Tôi không gặp anh ấy gần đây.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'g101_01',
            question: 'I _____ in this company since 2010.',
            options: ['work', 'worked', 'have worked', 'am working'],
            correctAnswer: 2,
            explanation: 'Dùng Present Perfect với "since" (từ năm 2010 đến nay)',
          ),
          LessonExercise(
            id: 'g101_02',
            question: 'She _____ already _____ her homework.',
            options: ['has/finished', 'have/finished', 'had/finished', 'is/finishing'],
            correctAnswer: 0,
            explanation: 'Has + already + V3/ed (đã hoàn thành rồi)',
          ),
          LessonExercise(
            id: 'g101_03',
            question: '_____ you ever _____ sushi?',
            options: ['Do/eat', 'Did/eat', 'Have/eaten', 'Are/eating'],
            correctAnswer: 2,
            explanation: 'Have + ever + V3 (kinh nghiệm trong đời)',
          ),
          LessonExercise(
            id: 'g101_04',
            question: 'They _____ not _____ the report yet.',
            options: ['have/submitted', 'has/submitted', 'had/submitted', 'do/submit'],
            correctAnswer: 0,
            explanation: 'Have not + V3 + yet (chưa hoàn thành)',
          ),
          LessonExercise(
            id: 'g101_05',
            question: 'He _____ just _____ from work.',
            options: ['have/returned', 'has/returned', 'had/returned', 'is/returning'],
            correctAnswer: 1,
            explanation: 'Has + just + V3 (vừa mới về)',
          ),
          LessonExercise(
            id: 'g101_06',
            question: 'We _____ here _____ three months.',
            options: ['have lived/for', 'has lived/for', 'have lived/since', 'lived/for'],
            correctAnswer: 0,
            explanation: 'Have + V3 + for + khoảng thời gian',
          ),
          LessonExercise(
            id: 'g101_07',
            question: 'I _____ never _____ such a beautiful beach.',
            options: ['have/seen', 'has/seen', 'had/seen', 'do/see'],
            correctAnswer: 0,
            explanation: 'Have + never + V3 (chưa bao giờ)',
          ),
          LessonExercise(
            id: 'g101_08',
            question: '_____ she _____ the email yet?',
            options: ['Does/send', 'Did/send', 'Has/sent', 'Is/sending'],
            correctAnswer: 2,
            explanation: 'Has + S + V3 + yet? (đã gửi chưa?)',
          ),
          LessonExercise(
            id: 'g101_09',
            question: 'They _____ in Paris _____ last year.',
            options: ['have lived/since', 'has lived/since', 'have lived/for', 'lived/in'],
            correctAnswer: 0,
            explanation: 'Have + V3 + since + mốc thời gian',
          ),
          LessonExercise(
            id: 'g101_10',
            question: 'I _____ recently _____ a new job.',
            options: ['have/found', 'has/found', 'had/found', 'am/finding'],
            correctAnswer: 0,
            explanation: 'Have + recently + V3 (gần đây đã tìm được)',
          ),
        ],
      ),
    );
  }

  // G102: Thì quá khứ hoàn thành
  static Lesson getPastPerfect() {
    return Lesson(
      id: 'g102',
      title: 'Thì quá khứ hoàn thành',
      type: 'grammar',
      content: LessonContent(
        title: 'Past Perfect Tense',
        sections: [
          LessonSection(
            heading: '📌 Công thức',
            content: 'Cách sử dụng thì quá khứ hoàn thành:',
            bulletPoints: [
              'Khẳng định: S + had + V3/ed',
              'Phủ định: S + had not (hadn\'t) + V3/ed',
              'Nghi vấn: Had + S + V3/ed?',
              'Tất cả các ngôi đều dùng "had"',
            ],
          ),
          LessonSection(
            heading: '🎯 Cách dùng',
            content: 'Thì quá khứ hoàn thành được dùng để:',
            bulletPoints: [
              'Hành động xảy ra TRƯỚC một hành động khác trong quá khứ',
              'Nhấn mạnh hành động nào xảy ra trước, hành động nào xảy ra sau',
              'Thường đi với: before, after, when, by the time',
              'Diễn tả hành động đã hoàn thành trước một thời điểm trong quá khứ',
            ],
          ),
          LessonSection(
            heading: '⏰ Dấu hiệu nhận biết',
            content: 'Các từ khóa thường gặp:',
            bulletPoints: [
              'before (trước khi)',
              'after (sau khi)',
              'when (khi)',
              'by the time (vào lúc)',
              'already (đã... rồi)',
              'just (vừa mới)',
              'never (chưa bao giờ)',
            ],
          ),
          LessonSection(
            heading: '💡 Công thức kết hợp',
            content: 'Cấu trúc câu thường gặp:',
            bulletPoints: [
              'Before + S + V2, S + had + V3 (Trước khi..., đã...)',
              'After + S + had + V3, S + V2 (Sau khi đã..., thì...)',
              'When + S + V2, S + had + already + V3 (Khi..., đã... rồi)',
              'By the time + S + V2, S + had + V3 (Vào lúc..., đã...)',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'When I arrived, they had already left.',
            translation: 'Khi tôi đến, họ đã rời đi rồi. (họ đi trước, tôi đến sau)',
          ),
          LessonExample(
            sentence: 'She had finished dinner before he came home.',
            translation: 'Cô ấy đã ăn tối xong trước khi anh ấy về nhà.',
          ),
          LessonExample(
            sentence: 'After we had completed the project, we celebrated.',
            translation: 'Sau khi chúng tôi hoàn thành dự án, chúng tôi ăn mừng.',
          ),
          LessonExample(
            sentence: 'By the time the police arrived, the thief had escaped.',
            translation: 'Vào lúc cảnh sát đến, tên trộm đã trốn thoát rồi.',
          ),
          LessonExample(
            sentence: 'I had never seen such a beautiful sunset before that day.',
            translation: 'Tôi chưa bao giờ thấy hoàng hôn đẹp như vậy trước ngày đó.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'g102_01',
            question: 'When I arrived, the meeting _____ already _____.',
            options: ['has/started', 'had/started', 'have/started', 'was/starting'],
            correctAnswer: 1,
            explanation: 'Had + already + V3 (cuộc họp bắt đầu trước khi tôi đến)',
          ),
          LessonExercise(
            id: 'g102_02',
            question: 'She _____ dinner before he _____ home.',
            options: ['finished/came', 'had finished/came', 'has finished/came', 'finishes/came'],
            correctAnswer: 1,
            explanation: 'Had finished trước, came sau (ăn xong rồi mới về)',
          ),
          LessonExercise(
            id: 'g102_03',
            question: 'After they _____ the report, they _____ it to the manager.',
            options: ['completed/submitted', 'had completed/submitted', 'have completed/submitted', 'complete/submit'],
            correctAnswer: 1,
            explanation: 'After + had V3, S + V2 (hoàn thành trước, nộp sau)',
          ),
          LessonExercise(
            id: 'g102_04',
            question: 'By the time we _____ at the station, the train _____.',
            options: ['arrived/left', 'arrived/had left', 'had arrived/left', 'arrive/leaves'],
            correctAnswer: 1,
            explanation: 'By the time + V2, S + had V3 (tàu đi trước, chúng tôi đến sau)',
          ),
          LessonExercise(
            id: 'g102_05',
            question: 'I _____ never _____ such a difficult exam before.',
            options: ['have/taken', 'had/taken', 'has/taken', 'did/take'],
            correctAnswer: 1,
            explanation: 'Had never V3 before (chưa bao giờ... trước đó)',
          ),
          LessonExercise(
            id: 'g102_06',
            question: 'They _____ the house before the storm _____.',
            options: ['left/came', 'had left/came', 'have left/came', 'leave/comes'],
            correctAnswer: 1,
            explanation: 'Had left trước, came sau (rời nhà trước cơn bão)',
          ),
          LessonExercise(
            id: 'g102_07',
            question: 'When she _____ back, everyone _____ home.',
            options: ['came/went', 'came/had gone', 'had come/went', 'comes/go'],
            correctAnswer: 1,
            explanation: 'Came sau, had gone trước (mọi người về trước cô ấy)',
          ),
          LessonExercise(
            id: 'g102_08',
            question: 'He _____ already _____ the movie before.',
            options: ['has/seen', 'had/seen', 'have/seen', 'did/see'],
            correctAnswer: 1,
            explanation: 'Had already seen (đã xem rồi trước đó)',
          ),
          LessonExercise(
            id: 'g102_09',
            question: 'After I _____ my homework, I _____ TV.',
            options: ['finished/watched', 'had finished/watched', 'have finished/watched', 'finish/watch'],
            correctAnswer: 1,
            explanation: 'After + had V3, S + V2 (làm xong bài rồi mới xem TV)',
          ),
          LessonExercise(
            id: 'g102_10',
            question: 'By the time the ambulance _____, the patient _____.',
            options: ['arrived/died', 'arrived/had died', 'had arrived/died', 'arrives/dies'],
            correctAnswer: 1,
            explanation: 'By the time + V2, S + had V3 (bệnh nhân chết trước khi xe cứu thương đến)',
          ),
        ],
      ),
    );
  }

  // G103: Câu điều kiện loại 1
  static Lesson getConditionalType1() {
    return Lesson(
      id: 'g103',
      title: 'Câu điều kiện loại 1',
      type: 'grammar',
      content: LessonContent(
        title: 'First Conditional (Real Condition)',
        sections: [
          LessonSection(
            heading: '📌 Công thức',
            content: 'Diễn tả điều kiện có thể xảy ra trong tương lai:',
            bulletPoints: [
              'If + S + V(s/es) (hiện tại đơn), S + will + V (tương lai đơn)',
              'S + will + V + if + S + V(s/es)',
              'Có thể thay "will" bằng: can, may, might, must, should',
            ],
          ),
          LessonSection(
            heading: '🎯 Cách dùng',
            content: 'Câu điều kiện loại 1 dùng khi:',
            bulletPoints: [
              'Điều kiện CÓ THỂ xảy ra ở hiện tại hoặc tương lai',
              'Kết quả chắc chắn xảy ra nếu điều kiện đúng',
              'Diễn tả lời đe dọa, cảnh báo, lời khuyên, lời hứa',
              'Điều kiện là sự thật hiển nhiên',
            ],
          ),
          LessonSection(
            heading: '💡 Các dạng đặc biệt',
            content: 'Biến thể của câu điều kiện loại 1:',
            bulletPoints: [
              'If + S + V, S + will + V (thông thường)',
              'If + S + V, S + can/may/might + V (có thể)',
              'If + S + V, S + must/should + V (bắt buộc/nên)',
              'Unless + S + V = If... not (trừ khi)',
            ],
          ),
          LessonSection(
            heading: '⚠️ Lưu ý',
            content: 'Những điểm cần nhớ:',
            bulletPoints: [
              'Mệnh đề IF luôn dùng thì hiện tại đơn, KHÔNG dùng will',
              'Mệnh đề chính dùng will/can/may/must',
              'Có thể đảo ngược 2 mệnh đề (không cần dấu phẩy khi mệnh đề chính đứng trước)',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'If it rains, I will stay home.',
            translation: 'Nếu trời mưa, tôi sẽ ở nhà.',
          ),
          LessonExample(
            sentence: 'You will pass the test if you study hard.',
            translation: 'Bạn sẽ đậu nếu học chăm chỉ.',
          ),
          LessonExample(
            sentence: 'If she is late, we will leave without her.',
            translation: 'Nếu cô ấy đến muộn, chúng ta sẽ đi không có cô ấy.',
          ),
          LessonExample(
            sentence: 'I can help you if I have time.',
            translation: 'Tôi có thể giúp bạn nếu tôi có thời gian.',
          ),
          LessonExample(
            sentence: 'Unless you hurry, you will miss the bus.',
            translation: 'Trừ khi bạn nhanh lên, bạn sẽ lỡ xe buýt.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'g103_01',
            question: 'If she _____ late, we _____ without her.',
            options: ['is/will leave', 'will be/leave', 'is/leave', 'will be/will leave'],
            correctAnswer: 0,
            explanation: 'If + hiện tại đơn (is), will + V (will leave)',
          ),
          LessonExercise(
            id: 'g103_02',
            question: 'I _____ you if I _____ time.',
            options: ['will help/have', 'help/will have', 'will help/will have', 'help/have'],
            correctAnswer: 0,
            explanation: 'Will + V (will help) + if + hiện tại đơn (have)',
          ),
          LessonExercise(
            id: 'g103_03',
            question: 'If it _____ tomorrow, we _____ the picnic.',
            options: ['rains/will cancel', 'will rain/cancel', 'rains/cancel', 'rain/will cancel'],
            correctAnswer: 0,
            explanation: 'If + V(s/es), will + V',
          ),
          LessonExercise(
            id: 'g103_04',
            question: 'You _____ the exam if you _____ hard.',
            options: ['pass/study', 'will pass/study', 'will pass/will study', 'pass/will study'],
            correctAnswer: 1,
            explanation: 'Will + V + if + V(s/es)',
          ),
          LessonExercise(
            id: 'g103_05',
            question: 'If he _____ the train, he _____ on time.',
            options: ['catches/will arrive', 'will catch/arrives', 'catches/arrives', 'catch/will arrive'],
            correctAnswer: 0,
            explanation: 'If + catches (V-es), will + arrive',
          ),
          LessonExercise(
            id: 'g103_06',
            question: 'We _____ to the beach if the weather _____ nice.',
            options: ['go/is', 'will go/is', 'will go/will be', 'go/will be'],
            correctAnswer: 1,
            explanation: 'Will + go + if + is (hiện tại đơn)',
          ),
          LessonExercise(
            id: 'g103_07',
            question: 'If you _____ hungry, I _____ make you a sandwich.',
            options: ['are/will', 'will be/can', 'are/can', 'be/will'],
            correctAnswer: 2,
            explanation: 'If + are, can + V (có thể làm)',
          ),
          LessonExercise(
            id: 'g103_08',
            question: 'Unless you _____, you _____ the bus.',
            options: ['hurry/will miss', 'will hurry/miss', 'hurries/will miss', 'hurry/miss'],
            correctAnswer: 0,
            explanation: 'Unless + V (hurry), will + miss (trừ khi... sẽ...)',
          ),
          LessonExercise(
            id: 'g103_09',
            question: 'If she _____ to the party, everyone _____ happy.',
            options: ['comes/will be', 'will come/is', 'comes/is', 'come/will be'],
            correctAnswer: 0,
            explanation: 'If + comes, will + be',
          ),
          LessonExercise(
            id: 'g103_10',
            question: 'I _____ angry if you _____ my secret.',
            options: ['am/tell', 'will be/tell', 'will be/will tell', 'am/will tell'],
            correctAnswer: 1,
            explanation: 'Will + be + if + tell (hiện tại đơn)',
          ),
        ],
      ),
    );
  }

  // G104: Câu điều kiện loại 2
  static Lesson getConditionalType2() {
    return Lesson(
      id: 'g104',
      title: 'Câu điều kiện loại 2',
      type: 'grammar',
      content: LessonContent(
        title: 'Second Conditional (Unreal Condition)',
        sections: [
          LessonSection(
            heading: '📌 Công thức',
            content: 'Diễn tả điều kiện KHÔNG CÓ THẬT ở hiện tại:',
            bulletPoints: [
              'If + S + V2/ed (quá khứ đơn), S + would/could/might + V',
              'S + would/could/might + V + if + S + V2/ed',
              'Đặc biệt: "were" cho tất cả các ngôi (I/he/she/it/we/they were)',
            ],
          ),
          LessonSection(
            heading: '🎯 Cách dùng',
            content: 'Câu điều kiện loại 2 dùng khi:',
            bulletPoints: [
              'Điều kiện KHÔNG CÓ THẬT ở hiện tại (trái với thực tế hiện tại)',
              'Diễn tả điều ước, mơ ước không thể xảy ra',
              'Đưa ra lời khuyên giả định',
              'Nói về tình huống không thể xảy ra hoặc khó xảy ra',
            ],
          ),
          LessonSection(
            heading: '💡 Ví dụ thực tế',
            content: 'Phân biệt với loại 1:',
            bulletPoints: [
              'Loại 1: If I have money, I will buy a car. (có thể có tiền)',
              'Loại 2: If I had money, I would buy a car. (không có tiền - trái thực tế)',
              'Loại 1: If it rains, I will stay home. (có thể mưa)',
              'Loại 2: If I were you, I would study harder. (không thể là bạn)',
            ],
          ),
          LessonSection(
            heading: '⚠️ Lưu ý đặc biệt',
            content: 'Quy tắc với "to be":',
            bulletPoints: [
              'Với động từ "to be", dùng "were" cho TẤT CẢ các ngôi',
              'I/He/She/It/We/They + were (không dùng "was")',
              'If I were rich... (không dùng "was")',
              'If she were here... (không dùng "was")',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'If I had a million dollars, I would travel around the world.',
            translation: 'Nếu tôi có một triệu đô la, tôi sẽ đi du lịch vòng quanh thế giới. (thực tế: không có)',
          ),
          LessonExample(
            sentence: 'If I were you, I would accept that job offer.',
            translation: 'Nếu tôi là bạn, tôi sẽ chấp nhận lời đề nghị công việc đó. (lời khuyên)',
          ),
          LessonExample(
            sentence: 'She would be happier if she lived closer to her family.',
            translation: 'Cô ấy sẽ hạnh phúc hơn nếu sống gần gia đình. (thực tế: sống xa)',
          ),
          LessonExample(
            sentence: 'If he knew the answer, he would tell you.',
            translation: 'Nếu anh ấy biết câu trả lời, anh ấy sẽ nói cho bạn. (thực tế: không biết)',
          ),
          LessonExample(
            sentence: 'I could help you if I had more time.',
            translation: 'Tôi có thể giúp bạn nếu tôi có nhiều thời gian hơn. (thực tế: không có)',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'g104_01',
            question: 'If I _____ rich, I _____ a big house.',
            options: ['am/will buy', 'were/would buy', 'was/would buy', 'am/would buy'],
            correctAnswer: 1,
            explanation: 'If + were (tất cả ngôi), would + V (điều không có thật)',
          ),
          LessonExercise(
            id: 'g104_02',
            question: 'If I _____ you, I _____ harder.',
            options: ['am/will study', 'were/would study', 'was/would study', 'were/will study'],
            correctAnswer: 1,
            explanation: 'If I were you (cố định) + would + V (lời khuyên)',
          ),
          LessonExercise(
            id: 'g104_03',
            question: 'She _____ travel more if she _____ more money.',
            options: ['will/has', 'would/had', 'will/had', 'would/has'],
            correctAnswer: 1,
            explanation: 'Would + V + if + V2/ed (điều không có thật)',
          ),
          LessonExercise(
            id: 'g104_04',
            question: 'If he _____ the answer, he _____ you.',
            options: ['knows/will tell', 'knew/would tell', 'knows/would tell', 'knew/will tell'],
            correctAnswer: 1,
            explanation: 'If + V2 (knew), would + V (tell) - thực tế: không biết',
          ),
          LessonExercise(
            id: 'g104_05',
            question: 'I _____ buy a car if I _____ enough money.',
            options: ['will/have', 'would/had', 'will/had', 'would/have'],
            correctAnswer: 1,
            explanation: 'Would + V + if + had (không đủ tiền)',
          ),
          LessonExercise(
            id: 'g104_06',
            question: 'If they _____ here, they _____ help us.',
            options: ['are/will', 'were/would', 'was/would', 'were/will'],
            correctAnswer: 1,
            explanation: 'If + were, would + V (thực tế: không ở đây)',
          ),
          LessonExercise(
            id: 'g104_07',
            question: 'She _____ happier if she _____ a better job.',
            options: ['will be/has', 'would be/had', 'will be/had', 'would be/has'],
            correctAnswer: 1,
            explanation: 'Would + be + if + had (công việc hiện tại không tốt)',
          ),
          LessonExercise(
            id: 'g104_08',
            question: 'If I _____ more time, I _____ learn French.',
            options: ['have/will', 'had/would', 'have/would', 'had/will'],
            correctAnswer: 1,
            explanation: 'If + had, would + V (không có đủ thời gian)',
          ),
          LessonExercise(
            id: 'g104_09',
            question: 'What _____ you do if you _____ a million dollars?',
            options: ['will/win', 'would/won', 'will/won', 'would/win'],
            correctAnswer: 1,
            explanation: 'Would + V + if + V2 (tình huống giả định)',
          ),
          LessonExercise(
            id: 'g104_10',
            question: 'If she _____ the truth, she _____ angry.',
            options: ['knows/will be', 'knew/would be', 'knows/would be', 'knew/will be'],
            correctAnswer: 1,
            explanation: 'If + knew, would + be (thực tế: không biết sự thật)',
          ),
        ],
      ),
    );
  }

  // G105: Câu bị động (Passive Voice)
  static Lesson getPassiveVoice() {
    return Lesson(
      id: 'g105',
      title: 'Câu bị động',
      type: 'grammar',
      content: LessonContent(
        title: 'Passive Voice - Câu bị động',
        sections: [
          LessonSection(
            heading: '📌 Công thức chung',
            content: 'Cấu trúc câu bị động:',
            bulletPoints: [
              'S (chủ ngữ) + BE (chia theo thì) + V3/ed + (by + O)',
              'Chủ động: Someone does something',
              'Bị động: Something is done (by someone)',
              '"by + O" có thể lược bỏ nếu không quan trọng',
            ],
          ),
          LessonSection(
            heading: '🎯 Các thì trong câu bị động',
            content: 'Chia BE theo từng thì:',
            bulletPoints: [
              'Hiện tại đơn: am/is/are + V3/ed',
              'Hiện tại tiếp diễn: am/is/are + being + V3/ed',
              'Quá khứ đơn: was/were + V3/ed',
              'Quá khứ tiếp diễn: was/were + being + V3/ed',
              'Hiện tại hoàn thành: have/has + been + V3/ed',
              'Quá khứ hoàn thành: had + been + V3/ed',
              'Tương lai đơn: will + be + V3/ed',
              'Modal verbs: can/could/may/might/must/should + be + V3/ed',
            ],
          ),
          LessonSection(
            heading: '💡 Khi nào dùng câu bị động',
            content: 'Sử dụng câu bị động khi:',
            bulletPoints: [
              'Không biết ai là người thực hiện hành động',
              'Người thực hiện không quan trọng',
              'Muốn nhấn mạnh đối tượng chịu tác động',
              'Văn phong trang trọng (báo cáo, nghiên cứu khoa học)',
            ],
          ),
          LessonSection(
            heading: '⚠️ Lưu ý',
            content: 'Những điểm cần chú ý:',
            bulletPoints: [
              'Chỉ động từ có tân ngữ mới chuyển sang bị động',
              'By + O có thể lược bỏ nếu không cần thiết',
              'Các động từ tri giác: see, hear, watch... có cấu trúc đặc biệt',
              'Thường dùng trong TOEIC Part 5, 6',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'Active: They build a new hospital every year.',
            translation: 'Chủ động: Họ xây một bệnh viện mới mỗi năm.',
          ),
          LessonExample(
            sentence: 'Passive: A new hospital is built every year.',
            translation: 'Bị động: Một bệnh viện mới được xây mỗi năm.',
          ),
          LessonExample(
            sentence: 'Active: The company will launch a new product next month.',
            translation: 'Chủ động: Công ty sẽ ra mắt sản phẩm mới tháng tới.',
          ),
          LessonExample(
            sentence: 'Passive: A new product will be launched next month.',
            translation: 'Bị động: Một sản phẩm mới sẽ được ra mắt tháng tới.',
          ),
          LessonExample(
            sentence: 'The document has been signed by the manager.',
            translation: 'Tài liệu đã được ký bởi quản lý.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'g105_01',
            question: 'The report _____ by the manager yesterday.',
            options: ['reviews', 'reviewed', 'was reviewed', 'is reviewed'],
            correctAnswer: 2,
            explanation: 'Was + V3/ed (quá khứ đơn bị động với "yesterday")',
          ),
          LessonExercise(
            id: 'g105_02',
            question: 'A new bridge _____ in this city next year.',
            options: ['builds', 'will build', 'will be built', 'is built'],
            correctAnswer: 2,
            explanation: 'Will + be + V3/ed (tương lai đơn bị động)',
          ),
          LessonExercise(
            id: 'g105_03',
            question: 'The documents _____ by the secretary right now.',
            options: ['are preparing', 'are being prepared', 'is being prepared', 'prepare'],
            correctAnswer: 1,
            explanation: 'Are + being + V3/ed (hiện tại tiếp diễn bị động với "right now")',
          ),
          LessonExercise(
            id: 'g105_04',
            question: 'English _____ in many countries around the world.',
            options: ['speaks', 'is spoken', 'was spoken', 'has spoken'],
            correctAnswer: 1,
            explanation: 'Is + V3/ed (hiện tại đơn bị động - sự thật hiển nhiên)',
          ),
          LessonExercise(
            id: 'g105_05',
            question: 'The project _____ already _____ by the team.',
            options: ['has/completed', 'has/been completed', 'have/been completed', 'was/completed'],
            correctAnswer: 1,
            explanation: 'Has + been + V3/ed (hiện tại hoàn thành bị động với "already")',
          ),
          LessonExercise(
            id: 'g105_06',
            question: 'All employees must _____ informed about the new policy.',
            options: ['be', 'been', 'being', 'are'],
            correctAnswer: 0,
            explanation: 'Must + be + V3/ed (modal verb bị động)',
          ),
          LessonExercise(
            id: 'g105_07',
            question: 'The letter _____ before he arrived.',
            options: ['sent', 'had sent', 'had been sent', 'was sent'],
            correctAnswer: 2,
            explanation: 'Had + been + V3/ed (quá khứ hoàn thành bị động)',
          ),
          LessonExercise(
            id: 'g105_08',
            question: 'This room _____ for the meeting.',
            options: ['uses', 'is used', 'used', 'was using'],
            correctAnswer: 1,
            explanation: 'Is + V3/ed (hiện tại đơn bị động)',
          ),
          LessonExercise(
            id: 'g105_09',
            question: 'The package can _____ tomorrow.',
            options: ['deliver', 'delivered', 'be delivered', 'be delivering'],
            correctAnswer: 2,
            explanation: 'Can + be + V3/ed (modal verb bị động)',
          ),
          LessonExercise(
            id: 'g105_10',
            question: 'New computers _____ installed in the office last week.',
            options: ['are', 'were', 'have been', 'had been'],
            correctAnswer: 1,
            explanation: 'Were + V3/ed (quá khứ đơn bị động với "last week")',
          ),
        ],
      ),
    );
  }

  // ==================== CẬP NHẬT MAP ====================
  static Map<String, Lesson Function()> lessonMap = {
    // Beginner lessons
    'g001': getPresentSimple,
    'g002': getPresentContinuous,
    'g003': getPastSimple,
    'g004': getFutureSimple,
    
    // Intermediate lessons - Module 1
    'g101': getPresentPerfect,
    'g102': getPastPerfect,
    'g103': getConditionalType1,
    'g104': getConditionalType2,
    'g105': getPassiveVoice,
  };

  static Lesson? getLessonById(String id) {
    final lessonBuilder = lessonMap[id];
    return lessonBuilder?.call();
  }
}
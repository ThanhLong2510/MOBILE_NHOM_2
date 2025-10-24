import '../../models/lesson_model.dart';

class VocabularyLessons {
  // 1. Từ vựng văn phòng
  static Lesson getOfficeVocabulary() {
    return Lesson(
      id: 'v001',
      title: 'Từ vựng văn phòng (Office Vocabulary)',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Từ vựng văn phòng - Office Vocabulary',
        sections: [
          LessonSection(
            heading: '1. Văn phòng phẩm (Office Supplies)',
            content: 'Các từ vựng về đồ dùng văn phòng:',
            bulletPoints: [
              'stapler (n): cái dập ghim',
              'paper clip (n): kẹp giấy',
              'file folder (n): bìa đựng hồ sơ',
              'binder (n): bìa kẹp tài liệu',
              'highlighter (n): bút đánh dấu',
              'notebook (n): sổ tay',
              'envelope (n): phong bì',
              'calculator (n): máy tính',
              'printer (n): máy in',
              'scanner (n): máy quét',
              'photocopy machine (n): máy photocopy',
              'shredder (n): máy hủy tài liệu',
            ],
          ),
          LessonSection(
            heading: '2. Không gian làm việc (Workspace)',
            content: 'Các từ vựng về nơi làm việc:',
            bulletPoints: [
              'desk (n): bàn làm việc',
              'cubicle (n): ô/buồng làm việc',
              'office (n): văn phòng',
              'conference room (n): phòng họp',
              'meeting room (n): phòng hội thảo',
              'reception (n): lễ tân',
              'lobby (n): sảnh',
              'break room (n): phòng giải lao',
              'pantry (n): phòng ăn nhỏ',
              'storage room (n): phòng kho',
            ],
          ),
          LessonSection(
            heading: '3. Công việc văn phòng (Office Work)',
            content: 'Các động từ và cụm từ thường dùng:',
            bulletPoints: [
              'file documents: lưu trữ tài liệu',
              'schedule a meeting: lên lịch họp',
              'take notes: ghi chú',
              'make copies: photocopy',
              'send an email: gửi email',
              'answer the phone: trả lời điện thoại',
              'organize files: sắp xếp hồ sơ',
              'attend a meeting: tham dự họp',
              'work overtime: làm thêm giờ',
              'submit a report: nộp báo cáo',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'Could you please make 10 copies of this document?',
            translation: 'Bạn có thể photocopy 10 bản tài liệu này được không?',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'The meeting is scheduled in the conference room at 2 PM.',
            translation: 'Cuộc họp được lên lịch trong phòng họp lúc 2 giờ chiều.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'I need a stapler to organize these papers.',
            translation: 'Tôi cần một cái dập ghim để sắp xếp những giấy tờ này.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'Please file these documents in the storage room.',
            translation: 'Vui lòng lưu trữ những tài liệu này trong phòng kho.',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'vex001',
            question: 'We need to _____ these old files.',
            options: ['shred', 'shredder', 'shredding', 'shreds'],
            correctAnswer: 0,
            explanation: 'Dùng "shred" (động từ nguyên mẫu) sau "need to"',
          ),
          LessonExercise(
            id: 'vex002',
            question: 'The _____ will be held in Conference Room B.',
            options: ['meet', 'meeting', 'meets', 'met'],
            correctAnswer: 1,
            explanation: 'Dùng "meeting" (danh từ) làm chủ ngữ',
          ),
          LessonExercise(
            id: 'vex003',
            question: 'Could you _____ a meeting for tomorrow afternoon?',
            options: ['schedule', 'scheduled', 'scheduling', 'schedules'],
            correctAnswer: 0,
            explanation: 'Dùng "schedule" (động từ nguyên mẫu) sau "Could you"',
          ),
        ],
      ),
    );
  }

  // 2. Từ vựng kinh doanh
  static Lesson getBusinessVocabulary() {
    return Lesson(
      id: 'v002',
      title: 'Từ vựng kinh doanh (Business Vocabulary)',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Từ vựng kinh doanh - Business Vocabulary',
        sections: [
          LessonSection(
            heading: '1. Tổ chức công ty (Company Structure)',
            content: 'Các vị trí và chức danh:',
            bulletPoints: [
              'CEO (Chief Executive Officer): Giám đốc điều hành',
              'manager (n): quản lý',
              'supervisor (n): giám sát viên',
              'employee (n): nhân viên',
              'staff (n): nhân viên, đội ngũ',
              'colleague (n): đồng nghiệp',
              'department (n): phòng ban',
              'headquarters (n): trụ sở chính',
              'branch (n): chi nhánh',
              'subsidiary (n): công ty con',
            ],
          ),
          LessonSection(
            heading: '2. Hoạt động kinh doanh (Business Operations)',
            content: 'Các hoạt động và quy trình:',
            bulletPoints: [
              'launch (v): ra mắt (sản phẩm)',
              'expand (v): mở rộng',
              'merge (v): sáp nhập',
              'acquire (v): mua lại, thu mua',
              'negotiate (v): thương lượng',
              'contract (n): hợp đồng',
              'deal (n): thỏa thuận, giao dịch',
              'partnership (n): đối tác',
              'revenue (n): doanh thu',
              'profit (n): lợi nhuận',
              'loss (n): thua lỗ',
              'budget (n): ngân sách',
              'investment (n): đầu tư',
              'market share (n): thị phần',
            ],
          ),
          LessonSection(
            heading: '3. Marketing & Sales',
            content: 'Các từ vựng về tiếp thị và bán hàng:',
            bulletPoints: [
              'campaign (n): chiến dịch',
              'promotion (n): khuyến mãi',
              'discount (n): giảm giá',
              'advertisement (n): quảng cáo',
              'customer (n): khách hàng',
              'client (n): khách hàng (doanh nghiệp)',
              'target audience (n): đối tượng mục tiêu',
              'brand (n): thương hiệu',
              'competitor (n): đối thủ cạnh tranh',
              'market research (n): nghiên cứu thị trường',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'The company plans to expand into Asian markets.',
            translation: 'Công ty có kế hoạch mở rộng vào thị trường châu Á.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'We need to negotiate the terms of the contract.',
            translation: 'Chúng ta cần thương lượng các điều khoản của hợp đồng.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'The new marketing campaign increased our revenue by 20%.',
            translation: 'Chiến dịch marketing mới đã tăng doanh thu của chúng tôi 20%.',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'vex101',
            question: 'The company will _____ a new product next month.',
            options: ['launch', 'launches', 'launching', 'launched'],
            correctAnswer: 0,
            explanation: 'Dùng "launch" (động từ nguyên mẫu) sau "will"',
          ),
          LessonExercise(
            id: 'vex102',
            question: 'Our _____ has grown significantly this year.',
            options: ['revenues', 'revenue', 'revenueing', 'revenued'],
            correctAnswer: 1,
            explanation: 'Dùng "revenue" (danh từ không đếm được)',
          ),
        ],
      ),
    );
  }

  // 3. Từ vựng du lịch
  static Lesson getTravelVocabulary() {
    return Lesson(
      id: 'v003',
      title: 'Từ vựng du lịch (Travel Vocabulary)',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Từ vựng du lịch - Travel Vocabulary',
        sections: [
          LessonSection(
            heading: '1. Sân bay (Airport)',
            content: 'Các từ vựng về sân bay:',
            bulletPoints: [
              'terminal (n): nhà ga',
              'departure (n): khởi hành',
              'arrival (n): đến nơi',
              'check-in (n): làm thủ tục',
              'boarding pass (n): thẻ lên máy bay',
              'gate (n): cổng lên máy bay',
              'baggage claim (n): nơi nhận hành lý',
              'customs (n): hải quan',
              'immigration (n): xuất nhập cảnh',
              'security check (n): kiểm tra an ninh',
              'flight (n): chuyến bay',
              'luggage/baggage (n): hành lý',
              'passport (n): hộ chiếu',
              'visa (n): thị thực',
            ],
          ),
          LessonSection(
            heading: '2. Khách sạn (Hotel)',
            content: 'Các từ vựng về khách sạn:',
            bulletPoints: [
              'reservation (n): đặt phòng',
              'check-in/check-out (v): nhận/trả phòng',
              'reception/front desk (n): lễ tân',
              'room service (n): dịch vụ phòng',
              'amenities (n): tiện nghi',
              'single/double room (n): phòng đơn/đôi',
              'suite (n): phòng suite',
              'lobby (n): sảnh',
              'housekeeping (n): dọn phòng',
              'concierge (n): nhân viên hỗ trợ khách',
            ],
          ),
          LessonSection(
            heading: '3. Phương tiện (Transportation)',
            content: 'Các từ vựng về phương tiện di chuyển:',
            bulletPoints: [
              'taxi/cab (n): taxi',
              'subway/metro (n): tàu điện ngầm',
              'bus (n): xe buýt',
              'train (n): tàu hỏa',
              'rental car (n): xe thuê',
              'shuttle (n): xe đưa đón',
              'ferry (n): phà',
              'ticket (n): vé',
              'fare (n): giá vé',
              'schedule (n): lịch trình',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'Please proceed to gate 15 for boarding.',
            translation: 'Vui lòng đến cổng 15 để lên máy bay.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'I\'d like to make a reservation for two nights.',
            translation: 'Tôi muốn đặt phòng cho hai đêm.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'The taxi fare from the airport is about 30.',
            translation: 'Giá taxi từ sân bay khoảng 30 đô la.',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'vex201',
            question: 'Don\'t forget to collect your _____ at the baggage claim.',
            options: ['luggage', 'luggages', 'lugguage', 'lugage'],
            correctAnswer: 0,
            explanation: 'Dùng "luggage" (danh từ không đếm được)',
          ),
        ],
      ),
    );
  }

  // 4. Từ vựng tài chính
  static Lesson getFinanceVocabulary() {
    return Lesson(
      id: 'v004',
      title: 'Từ vựng tài chính (Finance Vocabulary)',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Từ vựng tài chính - Finance Vocabulary',
        sections: [
          LessonSection(
            heading: '1. Ngân hàng (Banking)',
            content: 'Các từ vựng về ngân hàng:',
            bulletPoints: [
              'account (n): tài khoản',
              'balance (n): số dư',
              'deposit (n/v): tiền gửi/gửi tiền',
              'withdrawal (n): rút tiền',
              'transfer (n/v): chuyển khoản',
              'loan (n): khoản vay',
              'interest rate (n): lãi suất',
              'credit card (n): thẻ tín dụng',
              'debit card (n): thẻ ghi nợ',
              'ATM (Automated Teller Machine): máy rút tiền tự động',
              'transaction (n): giao dịch',
              'statement (n): sao kê',
            ],
          ),
          LessonSection(
            heading: '2. Kế toán (Accounting)',
            content: 'Các từ vựng về kế toán:',
            bulletPoints: [
              'invoice (n): hóa đơn',
              'receipt (n): biên lai',
              'expense (n): chi phí',
              'income (n): thu nhập',
              'profit (n): lợi nhuận',
              'loss (n): lỗ',
              'asset (n): tài sản',
              'liability (n): nợ phải trả',
              'budget (n): ngân sách',
              'financial statement (n): báo cáo tài chính',
              'audit (n): kiểm toán',
              'tax (n): thuế',
            ],
          ),
          LessonSection(
            heading: '3. Đầu tư (Investment)',
            content: 'Các từ vựng về đầu tư:',
            bulletPoints: [
              'stock (n): cổ phiếu',
              'share (n): cổ phần',
              'bond (n): trái phiếu',
              'portfolio (n): danh mục đầu tư',
              'dividend (n): cổ tức',
              'return (n): lợi nhuận',
              'risk (n): rủi ro',
              'investor (n): nhà đầu tư',
              'broker (n): môi giới',
              'market (n): thị trường',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'I need to deposit this check into my account.',
            translation: 'Tôi cần gửi tấm séc này vào tài khoản của tôi.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'The company\'s profit increased by 15% last quarter.',
            translation: 'Lợi nhuận của công ty tăng 15% quý trước.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'Please review the monthly financial statement.',
            translation: 'Vui lòng xem xét báo cáo tài chính hàng tháng.',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'vex301',
            question: 'I need to _____ 500 from my savings account.',
            options: ['withdraw', 'withdrawal', 'withdrawing', 'withdrew'],
            correctAnswer: 0,
            explanation: 'Dùng "withdraw" (động từ nguyên mẫu) sau "need to"',
          ),
        ],
      ),
    );
  }

  // 5. Từ vựng Marketing
  static Lesson getMarketingVocabulary() {
    return Lesson(
      id: 'v005',
      title: 'Từ vựng Marketing',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Từ vựng Marketing - Marketing Vocabulary',
        sections: [
          LessonSection(
            heading: '1. Quảng cáo (Advertising)',
            content: 'Các từ vựng về quảng cáo:',
            bulletPoints: [
              'campaign (n): chiến dịch',
              'slogan (n): khẩu hiệu',
              'logo (n): biểu tượng',
              'brand (n): thương hiệu',
              'commercial (n): quảng cáo (trên TV/radio)',
              'billboard (n): biển quảng cáo',
              'brochure (n): tờ rơi',
              'flyer (n): tờ quảng cáo',
              'sponsor (n/v): nhà tài trợ/tài trợ',
              'promotion (n): khuyến mãi',
            ],
          ),
          LessonSection(
            heading: '2. Nghiên cứu thị trường (Market Research)',
            content: 'Các từ vựng về nghiên cứu:',
            bulletPoints: [
              'survey (n): khảo sát',
              'focus group (n): nhóm tập trung',
              'target audience (n): đối tượng mục tiêu',
              'demographic (n): nhân khẩu học',
              'consumer behavior (n): hành vi tiêu dùng',
              'trend (n): xu hướng',
              'competitor analysis (n): phân tích đối thủ',
              'market share (n): thị phần',
            ],
          ),
          LessonSection(
            heading: '3. Digital Marketing',
            content: 'Các từ vựng về marketing số:',
            bulletPoints: [
              'social media (n): mạng xã hội',
              'content (n): nội dung',
              'SEO (Search Engine Optimization): tối ưu hóa công cụ tìm kiếm',
              'website (n): trang web',
              'email marketing (n): marketing qua email',
              'online advertising (n): quảng cáo trực tuyến',
              'analytics (n): phân tích dữ liệu',
              'engagement (n): sự tương tác',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'The marketing campaign was very successful.',
            translation: 'Chiến dịch marketing rất thành công.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'We need to identify our target audience.',
            translation: 'Chúng ta cần xác định đối tượng mục tiêu.',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'vex401',
            question: 'The company launched a new _____ to promote the product.',
            options: ['campaign', 'compaign', 'campain', 'compain'],
            correctAnswer: 0,
            explanation: 'Đánh vần đúng: "campaign"',
          ),
        ],
      ),
    );
  }

  // 6. Từ vựng Nhân sự
  static Lesson getHRVocabulary() {
    return Lesson(
      id: 'v006',
      title: 'Từ vựng nhân sự (HR Vocabulary)',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Từ vựng nhân sự - Human Resources Vocabulary',
        sections: [
          LessonSection(
            heading: '1. Tuyển dụng (Recruitment)',
            content: 'Các từ vựng về tuyển dụng:',
            bulletPoints: [
              'job posting (n): tin tuyển dụng',
              'resume/CV (n): sơ yếu lý lịch',
              'cover letter (n): thư xin việc',
              'application (n): đơn xin việc',
              'interview (n/v): phỏng vấn',
              'candidate (n): ứng viên',
              'qualification (n): bằng cấp, trình độ',
              'experience (n): kinh nghiệm',
              'skill (n): kỹ năng',
              'reference (n): người giới thiệu',
              'background check (n): kiểm tra lý lịch',
            ],
          ),
          LessonSection(
            heading: '2. Việc làm (Employment)',
            content: 'Các từ vựng về công việc:',
            bulletPoints: [
              'full-time (adj): toàn thời gian',
              'part-time (adj): bán thời gian',
              'contract (n): hợp đồng',
              'permanent (adj): cố định, lâu dài',
              'temporary (adj): tạm thời',
              'salary (n): lương (tháng)',
              'wage (n): lương (giờ/ngày)',
              'bonus (n): thưởng',
              'benefit (n): phúc lợi',
              'promotion (n): thăng chức',
              'training (n): đào tạo',
              'performance (n): hiệu suất',
              'evaluation (n): đánh giá',
            ],
          ),
          LessonSection(
            heading: '3. Quản lý nhân sự (HR Management)',
            content: 'Các từ vựng về quản lý:',
            bulletPoints: [
              'policy (n): chính sách',
              'procedure (n): quy trình',
              'attendance (n): điểm danh, sự có mặt',
              'leave (n): nghỉ phép',
              'sick leave (n): nghỉ ốm',
              'resignation (n): từ chức',
              'termination (n): sa thải',
              'retirement (n): nghỉ hưu',
              'payroll (n): bảng lương',
              'overtime (n): làm thêm giờ',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'Please submit your resume and cover letter.',
            translation: 'Vui lòng nộp sơ yếu lý lịch và thư xin việc.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'The company offers excellent benefits to its employees.',
            translation: 'Công ty cung cấp phúc lợi tuyệt vời cho nhân viên.',
            isCorrect: true,
          ),
          LessonExample(
            sentence: 'She got a promotion after two years of hard work.',
            translation: 'Cô ấy được thăng chức sau hai năm làm việc chăm chỉ.',
            isCorrect: true,
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'vex501',
            question: 'I have an _____ with the HR manager tomorrow.',
            options: ['interview', 'interviewing', 'interviewed', 'interviews'],
            correctAnswer: 0,
            explanation: 'Dùng "interview" (danh từ) sau "an"',
          ),
          LessonExercise(
            id: 'vex502',
            question: 'Employees receive a _____ at the end of the year.',
            options: ['bonuses', 'bonus', 'bonusing', 'bonused'],
            correctAnswer: 1,
            explanation: 'Dùng "bonus" (danh từ đếm được số ít) sau "a"',
          ),
        ],
      ),
    );
  }

  // Map để lấy lesson theo ID
  static Map<String, Lesson Function()> lessonMap = {
    'v001': getOfficeVocabulary,
    'v002': getBusinessVocabulary,
    'v003': getTravelVocabulary,
    'v004': getFinanceVocabulary,
    'v005': getMarketingVocabulary,
    'v006': getHRVocabulary,
  };

  static Lesson? getLessonById(String id) {
    final lessonBuilder = lessonMap[id];
    return lessonBuilder?.call();
  }
}
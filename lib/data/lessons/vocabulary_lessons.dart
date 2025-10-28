import '../../models/lesson_model.dart';

class VocabularyLessons {
  // ==================== BEGINNER LESSONS ====================
  // v001: Office Vocabulary
  // v002: Business Vocabulary
  // v003: Travel Vocabulary
  static Lesson getOfficeVocabulary() {
    return Lesson(
      id: 'v001',
      title: 'Từ vựng văn phòng',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Office Vocabulary - Từ vựng văn phòng',
        sections: [
          LessonSection(
            heading: '📋 Office Equipment (Thiết bị văn phòng)',
            content: 'Các thiết bị thường gặp trong văn phòng:',
            bulletPoints: [
              'Desk (n): bàn làm việc',
              'Chair (n): ghế',
              'Computer (n): máy tính',
              'Printer (n): máy in',
              'Scanner (n): máy quét',
              'Fax machine (n): máy fax',
              'Photocopier (n): máy photocopy',
              'Telephone (n): điện thoại',
              'Filing cabinet (n): tủ hồ sơ',
              'Whiteboard (n): bảng trắng',
              'Stapler (n): dập ghim',
              'Folder (n): folder, bìa hồ sơ',
            ],
          ),
          LessonSection(
            heading: '👥 Office Personnel (Nhân viên văn phòng)',
            content: 'Các vị trí công việc phổ biến:',
            bulletPoints: [
              'Manager (n): quản lý',
              'Supervisor (n): giám sát viên',
              'Employee (n): nhân viên',
              'Staff (n): nhân viên (số nhiều)',
              'Colleague (n): đồng nghiệp',
              'Secretary (n): thư ký',
              'Receptionist (n): lễ tân',
              'Assistant (n): trợ lý',
              'Intern (n): thực tập sinh',
              'CEO (Chief Executive Officer): Giám đốc điều hành',
            ],
          ),
          LessonSection(
            heading: '📝 Office Actions (Hành động trong văn phòng)',
            content: 'Các động từ thường dùng:',
            bulletPoints: [
              'File (v): lưu trữ hồ sơ',
              'Schedule (v): lên lịch',
              'Attend (v): tham dự',
              'Submit (v): nộp',
              'Review (v): xem xét',
              'Approve (v): phê duyệt',
              'Forward (v): chuyển tiếp',
              'Reply (v): trả lời',
              'Postpone (v): hoãn lại',
              'Cancel (v): hủy bỏ',
            ],
          ),
          LessonSection(
            heading: '📄 Office Documents (Tài liệu văn phòng)',
            content: 'Các loại tài liệu:',
            bulletPoints: [
              'Document (n): tài liệu',
              'Report (n): báo cáo',
              'Memo (n): bản ghi nhớ',
              'Contract (n): hợp đồng',
              'Invoice (n): hóa đơn',
              'Receipt (n): biên lai',
              'Agenda (n): chương trình họp',
              'Minutes (n): biên bản họp',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'Please file these documents in the cabinet.',
            translation: 'Vui lòng lưu trữ những tài liệu này vào tủ.',
          ),
          LessonExample(
            sentence: 'I need to schedule a meeting with the manager.',
            translation: 'Tôi cần lên lịch cuộc họp với quản lý.',
          ),
          LessonExample(
            sentence: 'All employees must attend the training session.',
            translation: 'Tất cả nhân viên phải tham dự buổi đào tạo.',
          ),
          LessonExample(
            sentence: 'The receptionist will greet visitors at the front desk.',
            translation: 'Lễ tân sẽ chào đón khách ở quầy lễ tân.',
          ),
          LessonExample(
            sentence: 'Please forward this email to the team.',
            translation: 'Vui lòng chuyển tiếp email này cho cả nhóm.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'v001_01',
            question: 'The _____ will greet visitors at the front desk.',
            options: ['manager', 'receptionist', 'intern', 'supervisor'],
            correctAnswer: 1,
            explanation: 'Receptionist (lễ tân) là người chào đón khách ở quầy lễ tân',
          ),
          LessonExercise(
            id: 'v001_02',
            question: 'Please _____ this email to all team members.',
            options: ['schedule', 'file', 'forward', 'attend'],
            correctAnswer: 2,
            explanation: 'Forward = chuyển tiếp (email)',
          ),
          LessonExercise(
            id: 'v001_03',
            question: 'I need to use the _____ to make copies of this report.',
            options: ['scanner', 'fax machine', 'photocopier', 'printer'],
            correctAnswer: 2,
            explanation: 'Photocopier = máy photocopy (make copies)',
          ),
          LessonExercise(
            id: 'v001_04',
            question: 'The _____ is responsible for managing the team.',
            options: ['employee', 'colleague', 'supervisor', 'intern'],
            correctAnswer: 2,
            explanation: 'Supervisor (giám sát viên) quản lý nhóm',
          ),
          LessonExercise(
            id: 'v001_05',
            question: 'Please _____ your report by Friday.',
            options: ['attend', 'submit', 'schedule', 'file'],
            correctAnswer: 1,
            explanation: 'Submit = nộp (báo cáo, tài liệu)',
          ),
          LessonExercise(
            id: 'v001_06',
            question: 'The manager will _____ the budget proposal.',
            options: ['forward', 'reply', 'review', 'schedule'],
            correctAnswer: 2,
            explanation: 'Review = xem xét, đánh giá',
          ),
          LessonExercise(
            id: 'v001_07',
            question: 'Store important documents in the _____ _____.',
            options: ['filing cabinet', 'whiteboard', 'fax machine', 'photocopier'],
            correctAnswer: 0,
            explanation: 'Filing cabinet = tủ hồ sơ (để lưu trữ tài liệu)',
          ),
          LessonExercise(
            id: 'v001_08',
            question: 'My _____ helped me finish the project on time.',
            options: ['desk', 'colleague', 'chair', 'computer'],
            correctAnswer: 1,
            explanation: 'Colleague = đồng nghiệp',
          ),
          LessonExercise(
            id: 'v001_09',
            question: 'The _____ takes care of administrative tasks.',
            options: ['secretary', 'intern', 'receptionist', 'manager'],
            correctAnswer: 0,
            explanation: 'Secretary (thư ký) lo các công việc hành chính',
          ),
          LessonExercise(
            id: 'v001_10',
            question: 'Please _____ the meeting for next Monday.',
            options: ['attend', 'schedule', 'submit', 'forward'],
            correctAnswer: 1,
            explanation: 'Schedule = lên lịch, sắp xếp',
          ),
        ],
      ),
    );
  }

  // ==================== V002: TỪ VỰNG KINH DOANH ====================
  static Lesson getBusinessVocabulary() {
    return Lesson(
      id: 'v002',
      title: 'Từ vựng kinh doanh',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Business Vocabulary - Từ vựng kinh doanh',
        sections: [
          LessonSection(
            heading: '💼 Business Terms (Thuật ngữ kinh doanh)',
            content: 'Các thuật ngữ quan trọng:',
            bulletPoints: [
              'Revenue (n): doanh thu',
              'Profit (n): lợi nhuận',
              'Loss (n): lỗ, thua lỗ',
              'Investment (n): đầu tư',
              'Budget (n): ngân sách',
              'Market (n): thị trường',
              'Customer (n): khách hàng',
              'Client (n): khách hàng (doanh nghiệp)',
              'Competition (n): cạnh tranh, đối thủ',
              'Strategy (n): chiến lược',
              'Goal (n): mục tiêu',
              'Target (n): mục tiêu cụ thể',
            ],
          ),
          LessonSection(
            heading: '📊 Financial Terms (Thuật ngữ tài chính)',
            content: 'Các từ về tài chính:',
            bulletPoints: [
              'Sales (n): doanh số bán hàng',
              'Income (n): thu nhập',
              'Expense (n): chi phí',
              'Cost (n): giá thành',
              'Debt (n): nợ',
              'Asset (n): tài sản',
              'Liability (n): nợ phải trả',
              'Invoice (n): hóa đơn',
              'Receipt (n): biên lai',
              'Transaction (n): giao dịch',
              'Account (n): tài khoản',
              'Payment (n): thanh toán',
            ],
          ),
          LessonSection(
            heading: '🤝 Business Activities (Hoạt động kinh doanh)',
            content: 'Các hoạt động phổ biến:',
            bulletPoints: [
              'Negotiate (v): đàm phán',
              'Purchase (v): mua',
              'Sell (v): bán',
              'Promote (v): quảng bá',
              'Advertise (v): quảng cáo',
              'Manufacture (v): sản xuất',
              'Distribute (v): phân phối',
              'Export (v): xuất khẩu',
              'Import (v): nhập khẩu',
              'Launch (v): tung ra, ra mắt',
            ],
          ),
          LessonSection(
            heading: '📈 Business Success (Thành công kinh doanh)',
            content: 'Từ vựng về tăng trưởng:',
            bulletPoints: [
              'Increase (v/n): tăng',
              'Decrease (v/n): giảm',
              'Expand (v): mở rộng',
              'Grow (v): phát triển',
              'Improve (v): cải thiện',
              'Achieve (v): đạt được',
              'Succeed (v): thành công',
              'Fail (v): thất bại',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'The company\'s revenue increased by 20% this year.',
            translation: 'Doanh thu của công ty tăng 20% năm nay.',
          ),
          LessonExample(
            sentence: 'We need to negotiate a better price with our suppliers.',
            translation: 'Chúng ta cần đàm phán giá tốt hơn với nhà cung cấp.',
          ),
          LessonExample(
            sentence: 'The marketing team will promote the new product.',
            translation: 'Đội marketing sẽ quảng bá sản phẩm mới.',
          ),
          LessonExample(
            sentence: 'They plan to expand into international markets.',
            translation: 'Họ dự định mở rộng ra thị trường quốc tế.',
          ),
          LessonExample(
            sentence: 'The company achieved its sales target this quarter.',
            translation: 'Công ty đã đạt mục tiêu doanh số quý này.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'v002_01',
            question: 'The company\'s _____ exceeded 5 million last quarter.',
            options: ['expense', 'revenue', 'debt', 'loss'],
            correctAnswer: 1,
            explanation: 'Revenue = doanh thu (tiền thu được từ bán hàng)',
          ),
          LessonExercise(
            id: 'v002_02',
            question: 'We need to reduce our _____ to increase profits.',
            options: ['expenses', 'sales', 'income', 'assets'],
            correctAnswer: 0,
            explanation: 'Expenses = chi phí (cần giảm để tăng lợi nhuận)',
          ),
          LessonExercise(
            id: 'v002_03',
            question: 'The sales team successfully _____ with the client.',
            options: ['manufactured', 'negotiated', 'distributed', 'imported'],
            correctAnswer: 1,
            explanation: 'Negotiated = đàm phán (thỏa thuận điều khoản)',
          ),
          LessonExercise(
            id: 'v002_04',
            question: 'Please send the _____ to the accounting department.',
            options: ['market', 'strategy', 'invoice', 'competition'],
            correctAnswer: 2,
            explanation: 'Invoice = hóa đơn (gửi cho bộ phận kế toán)',
          ),
          LessonExercise(
            id: 'v002_05',
            question: 'Our main _____ offers lower prices.',
            options: ['customer', 'budget', 'competition', 'transaction'],
            correctAnswer: 2,
            explanation: 'Competition = đối thủ cạnh tranh',
          ),
          LessonExercise(
            id: 'v002_06',
            question: 'The company plans to _____ its products overseas.',
            options: ['promote', 'export', 'purchase', 'negotiate'],
            correctAnswer: 1,
            explanation: 'Export = xuất khẩu (bán ra nước ngoài)',
          ),
          LessonExercise(
            id: 'v002_07',
            question: 'We made a large _____ in new technology.',
            options: ['debt', 'loss', 'investment', 'liability'],
            correctAnswer: 2,
            explanation: 'Investment = đầu tư (bỏ tiền vào dự án)',
          ),
          LessonExercise(
            id: 'v002_08',
            question: 'The _____ for this project is 100,000.',
            options: ['budget', 'receipt', 'account', 'asset'],
            correctAnswer: 0,
            explanation: 'Budget = ngân sách (số tiền dự kiến cho dự án)',
          ),
          LessonExercise(
            id: 'v002_09',
            question: 'They _____ electronic components from Japan.',
            options: ['advertise', 'sell', 'import', 'manufacture'],
            correctAnswer: 2,
            explanation: 'Import = nhập khẩu (mua từ nước ngoài)',
          ),
          LessonExercise(
            id: 'v002_10',
            question: 'The company\'s _____ increased after the marketing campaign.',
            options: ['debt', 'loss', 'sales', 'expense'],
            correctAnswer: 2,
            explanation: 'Sales = doanh số bán hàng',
          ),
        ],
      ),
    );
  }

  // ==================== V003: TỪ VỰNG DU LỊCH ====================
  static Lesson getTravelVocabulary() {
    return Lesson(
      id: 'v003',
      title: 'Từ vựng du lịch',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Travel Vocabulary - Từ vựng du lịch',
        sections: [
          LessonSection(
            heading: '✈️ Airport & Transportation (Sân bay & Di chuyển)',
            content: 'Từ vựng về sân bay và phương tiện:',
            bulletPoints: [
              'Flight (n): chuyến bay',
              'Departure (n): khởi hành',
              'Arrival (n): đến nơi',
              'Gate (n): cổng lên máy bay',
              'Boarding pass (n): thẻ lên máy bay',
              'Luggage (n): hành lý',
              'Baggage (n): hành lý (US)',
              'Check-in (v/n): làm thủ tục',
              'Customs (n): hải quan',
              'Immigration (n): nhập cảnh',
              'Terminal (n): nhà ga',
              'Runway (n): đường băng',
              'Delay (n/v): trễ, hoãn',
              'Passport (n): hộ chiếu',
              'Visa (n): thị thực',
            ],
          ),
          LessonSection(
            heading: '🏨 Accommodation (Chỗ ở)',
            content: 'Từ vựng về khách sạn:',
            bulletPoints: [
              'Hotel (n): khách sạn',
              'Motel (n): nhà nghỉ ven đường',
              'Hostel (n): nhà trọ',
              'Reservation (n): đặt chỗ',
              'Booking (n): đặt phòng',
              'Check-in (v): nhận phòng',
              'Check-out (v): trả phòng',
              'Single room (n): phòng đơn',
              'Double room (n): phòng đôi',
              'Suite (n): phòng suite',
              'Reception (n): lễ tân',
              'Lobby (n): sảnh',
              'Vacancy (n): phòng trống',
              'Amenities (n): tiện nghi',
              'Room service (n): dịch vụ phòng',
            ],
          ),
          LessonSection(
            heading: '🗺️ Travel Activities (Hoạt động du lịch)',
            content: 'Các hoạt động khi đi du lịch:',
            bulletPoints: [
              'Tour (n): chuyến tham quan',
              'Sightseeing (n): tham quan',
              'Itinerary (n): lịch trình',
              'Destination (n): điểm đến',
              'Guide (n): hướng dẫn viên',
              'Excursion (n): chuyến đi ngắn',
              'Trip (n): chuyến đi',
              'Journey (n): hành trình',
              'Voyage (n): chuyến đi biển',
              'Book (v): đặt trước',
              'Cancel (v): hủy',
              'Confirm (v): xác nhận',
            ],
          ),
          LessonSection(
            heading: '🎫 Travel Services (Dịch vụ du lịch)',
            content: 'Các dịch vụ liên quan:',
            bulletPoints: [
              'Travel agency (n): công ty du lịch',
              'Tourist (n): khách du lịch',
              'Traveler (n): người đi du lịch',
              'Package tour (n): tour trọn gói',
              'Cruise (n): du thuyền',
              'Insurance (n): bảo hiểm',
              'Currency exchange (n): đổi tiền',
              'Souvenir (n): đồ lưu niệm',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'The flight departs at 9:00 AM from Gate 12.',
            translation: 'Chuyến bay khởi hành lúc 9 giờ sáng từ cổng 12.',
          ),
          LessonExample(
            sentence: 'I need to make a reservation for a double room.',
            translation: 'Tôi cần đặt một phòng đôi.',
          ),
          LessonExample(
            sentence: 'The tour guide showed us around the city.',
            translation: 'Hướng dẫn viên dẫn chúng tôi tham quan thành phố.',
          ),
          LessonExample(
            sentence: 'Please confirm your booking before Friday.',
            translation: 'Vui lòng xác nhận đặt phòng trước thứ Sáu.',
          ),
          LessonExample(
            sentence: 'We need to go through customs at the airport.',
            translation: 'Chúng ta cần qua hải quan tại sân bay.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'v003_01',
            question: 'Please proceed to _____ 15 for boarding.',
            options: ['terminal', 'gate', 'customs', 'arrival'],
            correctAnswer: 1,
            explanation: 'Gate = cổng lên máy bay (nơi lên máy bay)',
          ),
          LessonExercise(
            id: 'v003_02',
            question: 'I need to _____ a hotel room for next week.',
            options: ['delay', 'cancel', 'book', 'check-out'],
            correctAnswer: 2,
            explanation: 'Book = đặt trước (phòng khách sạn, vé...)',
          ),
          LessonExercise(
            id: 'v003_03',
            question: 'The flight was _____ due to bad weather.',
            options: ['boarded', 'delayed', 'departed', 'arrived'],
            correctAnswer: 1,
            explanation: 'Delayed = bị trễ, hoãn lại',
          ),
          LessonExercise(
            id: 'v003_04',
            question: 'Don\'t forget to bring your _____ _____ to the airport.',
            options: ['boarding pass', 'single room', 'tour guide', 'check-in'],
            correctAnswer: 0,
            explanation: 'Boarding pass = thẻ lên máy bay (cần để lên máy bay)',
          ),
          LessonExercise(
            id: 'v003_05',
            question: 'We need to go through _____ before leaving the airport.',
            options: ['reception', 'amenities', 'customs', 'vacancy'],
            correctAnswer: 2,
            explanation: 'Customs = hải quan (kiểm tra hành lý khi xuất/nhập cảnh)',
          ),
          LessonExercise(
            id: 'v003_06',
            question: 'The hotel offers excellent _____.',
            options: ['luggage', 'departure', 'amenities', 'terminal'],
            correctAnswer: 2,
            explanation: 'Amenities = tiện nghi (dịch vụ trong khách sạn)',
          ),
          LessonExercise(
            id: 'v003_07',
            question: 'Our _____ includes visits to five cities.',
            options: ['itinerary', 'gate', 'customs', 'suite'],
            correctAnswer: 0,
            explanation: 'Itinerary = lịch trình (kế hoạch du lịch)',
          ),
          LessonExercise(
            id: 'v003_08',
            question: '_____ time is at 10:00 AM.',
            options: ['Departure', 'Check-out', 'Boarding', 'Arrival'],
            correctAnswer: 1,
            explanation: 'Check-out = trả phòng (rời khỏi khách sạn)',
          ),
          LessonExercise(
            id: 'v003_09',
            question: 'The _____ showed us the historical sites.',
            options: ['reception', 'guide', 'terminal', 'reservation'],
            correctAnswer: 1,
            explanation: 'Guide = hướng dẫn viên du lịch',
          ),
          LessonExercise(
            id: 'v003_10',
            question: 'Paris is our final _____.',
            options: ['flight', 'luggage', 'destination', 'delay'],
            correctAnswer: 2,
            explanation: 'Destination = điểm đến (nơi cuối cùng của chuyến đi)',
          ),
        ],
      ),
    );
  }

  // ==================== INTERMEDIATE LESSONS (NGẮN GỌN) ====================
  
  // V101: Từ vựng tài chính
  static Lesson getFinanceVocabulary() {
    return Lesson(
      id: 'v101',
      title: 'Từ vựng tài chính',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Finance Vocabulary - Từ vựng tài chính',
        sections: [
          LessonSection(
            heading: '💰 Financial Terms (Thuật ngữ tài chính)',
            content: 'Các từ vựng quan trọng về tài chính:',
            bulletPoints: [
              'Budget (n): ngân sách',
              'Profit (n): lợi nhuận',
              'Revenue (n): doanh thu',
              'Expense (n): chi phí',
              'Investment (n): đầu tư',
              'Stock (n): cổ phiếu',
              'Dividend (n): cổ tức',
              'Interest rate (n): lãi suất',
              'Loan (n): khoản vay',
              'Debt (n): nợ',
              'Asset (n): tài sản',
              'Liability (n): nợ phải trả',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'The company needs to reduce its expenses.',
            translation: 'Công ty cần giảm chi phí.',
          ),
          LessonExample(
            sentence: 'We made a profit of 50,000 this quarter.',
            translation: 'Chúng tôi có lợi nhuận 50,000 đô la quý này.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'v101_01',
            question: 'The company\'s _____ increased by 20% this year.',
            options: ['expense', 'revenue', 'debt', 'loan'],
            correctAnswer: 1,
            explanation: 'Revenue = doanh thu (tiền thu được)',
          ),
          LessonExercise(
            id: 'v101_02',
            question: 'We need to create a detailed _____ for next year.',
            options: ['profit', 'budget', 'stock', 'dividend'],
            correctAnswer: 1,
            explanation: 'Budget = ngân sách (kế hoạch chi tiêu)',
          ),
          LessonExercise(
            id: 'v101_03',
            question: 'The bank approved our _____ application.',
            options: ['asset', 'loan', 'profit', 'revenue'],
            correctAnswer: 1,
            explanation: 'Loan = khoản vay (vay tiền ngân hàng)',
          ),
          LessonExercise(
            id: 'v101_04',
            question: 'They decided to invest in _____.',
            options: ['expense', 'debt', 'stocks', 'liabilities'],
            correctAnswer: 2,
            explanation: 'Stocks = cổ phiếu (đầu tư chứng khoán)',
          ),
          LessonExercise(
            id: 'v101_05',
            question: 'The _____ rate has decreased to 3%.',
            options: ['interest', 'dividend', 'profit', 'expense'],
            correctAnswer: 0,
            explanation: 'Interest rate = lãi suất',
          ),
        ],
      ),
    );
  }

  // V102: Từ vựng marketing
  static Lesson getMarketingVocabulary() {
    return Lesson(
      id: 'v102',
      title: 'Từ vựng marketing',
      type: 'vocabulary',
      content: LessonContent(
        title: 'Marketing Vocabulary - Từ vựng marketing',
        sections: [
          LessonSection(
            heading: '📢 Marketing Terms (Thuật ngữ marketing)',
            content: 'Các từ vựng về marketing và quảng cáo:',
            bulletPoints: [
              'Campaign (n): chiến dịch',
              'Target audience (n): đối tượng mục tiêu',
              'Brand (n): thương hiệu',
              'Advertisement (n): quảng cáo',
              'Promotion (n): khuyến mãi',
              'Consumer (n): người tiêu dùng',
              'Market share (n): thị phần',
              'Launch (v/n): ra mắt',
              'Survey (n): khảo sát',
              'Feedback (n): phản hồi',
              'Sales pitch (n): bài thuyết trình bán hàng',
              'Logo (n): logo, biểu tượng',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'We launched a new marketing campaign last month.',
            translation: 'Chúng tôi ra mắt chiến dịch marketing mới tháng trước.',
          ),
          LessonExample(
            sentence: 'Our target audience is young professionals.',
            translation: 'Đối tượng mục tiêu của chúng tôi là người trẻ chuyên nghiệp.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'v102_01',
            question: 'The marketing _____ was very successful.',
            options: ['survey', 'campaign', 'feedback', 'logo'],
            correctAnswer: 1,
            explanation: 'Campaign = chiến dịch (marketing campaign)',
          ),
          LessonExercise(
            id: 'v102_02',
            question: 'We need to identify our _____ audience.',
            options: ['brand', 'target', 'consumer', 'launch'],
            correctAnswer: 1,
            explanation: 'Target audience = đối tượng mục tiêu',
          ),
          LessonExercise(
            id: 'v102_03',
            question: 'The company will _____ a new product next week.',
            options: ['promote', 'launch', 'survey', 'advertise'],
            correctAnswer: 1,
            explanation: 'Launch = ra mắt (sản phẩm mới)',
          ),
          LessonExercise(
            id: 'v102_04',
            question: 'Customer _____ is very important for improvement.',
            options: ['brand', 'promotion', 'feedback', 'logo'],
            correctAnswer: 2,
            explanation: 'Feedback = phản hồi (từ khách hàng)',
          ),
          LessonExercise(
            id: 'v102_05',
            question: 'We conducted a _____ to understand customer needs.',
            options: ['campaign', 'brand', 'survey', 'pitch'],
            correctAnswer: 2,
            explanation: 'Survey = khảo sát (nghiên cứu thị trường)',
          ),
        ],
      ),
    );
  }

  // V103: Từ vựng nhân sự
  static Lesson getHRVocabulary() {
    return Lesson(
      id: 'v103',
      title: 'Từ vựng nhân sự',
      type: 'vocabulary',
      content: LessonContent(
        title: 'HR Vocabulary - Từ vựng nhân sự',
        sections: [
          LessonSection(
            heading: '👥 HR Terms (Thuật ngữ nhân sự)',
            content: 'Các từ vựng về quản lý nhân sự:',
            bulletPoints: [
              'Recruit (v): tuyển dụng',
              'Candidate (n): ứng viên',
              'Resume/CV (n): sơ yếu lý lịch',
              'Interview (n/v): phỏng vấn',
              'Salary (n): lương',
              'Benefit (n): phúc lợi',
              'Promotion (n): thăng chức',
              'Training (n): đào tạo',
              'Performance (n): hiệu suất',
              'Resign (v): từ chức',
              'Terminate (v): sa thải',
              'Employee (n): nhân viên',
            ],
          ),
        ],
        examples: [
          LessonExample(
            sentence: 'We are recruiting new employees this month.',
            translation: 'Chúng tôi đang tuyển nhân viên mới tháng này.',
          ),
          LessonExample(
            sentence: 'She received a promotion after 2 years.',
            translation: 'Cô ấy được thăng chức sau 2 năm.',
          ),
        ],
        exercises: [
          LessonExercise(
            id: 'v103_01',
            question: 'Please send your _____ to our HR department.',
            options: ['salary', 'resume', 'benefit', 'training'],
            correctAnswer: 1,
            explanation: 'Resume/CV = sơ yếu lý lịch (khi nộp đơn xin việc)',
          ),
          LessonExercise(
            id: 'v103_02',
            question: 'The company is _____ new staff for the project.',
            options: ['promoting', 'recruiting', 'resigning', 'terminating'],
            correctAnswer: 1,
            explanation: 'Recruiting = tuyển dụng (nhân viên mới)',
          ),
          LessonExercise(
            id: 'v103_03',
            question: 'All _____ must attend the job interview.',
            options: ['employees', 'candidates', 'managers', 'supervisors'],
            correctAnswer: 1,
            explanation: 'Candidates = ứng viên (người xin việc)',
          ),
          LessonExercise(
            id: 'v103_04',
            question: 'The company offers excellent _____ to employees.',
            options: ['interviews', 'resumes', 'benefits', 'performances'],
            correctAnswer: 2,
            explanation: 'Benefits = phúc lợi (bảo hiểm, thưởng...)',
          ),
          LessonExercise(
            id: 'v103_05',
            question: 'She decided to _____ from her position.',
            options: ['recruit', 'promote', 'resign', 'interview'],
            correctAnswer: 2,
            explanation: 'Resign = từ chức, nghỉ việc',
          ),
        ],
      ),
    );
  }

  // ==================== CẬP NHẬT MAP ====================
  static Map<String, Lesson Function()> lessonMap = {
    // Beginner lessons
    'v001': getOfficeVocabulary,
    'v002': getBusinessVocabulary,
    'v003': getTravelVocabulary,
    
    // Intermediate lessons - Module 2 (NGẮN GỌN)
    'v101': getFinanceVocabulary,     // Tài chính (5 câu)
    'v102': getMarketingVocabulary,   // Marketing (5 câu)
    'v103': getHRVocabulary,          // Nhân sự (5 câu)
  };

  static Lesson? getLessonById(String id) {
    final lessonBuilder = lessonMap[id];
    return lessonBuilder?.call();
  }

  // Lấy tất cả lessons (nếu cần)
  static List<Lesson> getAllLessons() {
    return [
      getOfficeVocabulary(),
      getBusinessVocabulary(),
      getTravelVocabulary(),
      getFinanceVocabulary(),
      getMarketingVocabulary(),
      getHRVocabulary(),
    ];
  }
}
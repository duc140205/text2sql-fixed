-- Bảng Role
CREATE TABLE Role (
    RoleID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    RoleName VARCHAR(50) NOT NULL UNIQUE
);

-- Bảng Tài khoản
CREATE TABLE Account (
    AccountID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Password VARCHAR(512) NOT NULL,
    FullName VARCHAR(100) NOT NULL,
    RoleID INT NOT NULL,
    DateOfBirth DATE,
    CreatedAt TIMESTAMP NOT NULL,
    IsDisabled BOOLEAN NOT NULL DEFAULT false,
    ResetToken VARCHAR(255) NULL,
    ResetTokenExpiry TIMESTAMP NULL,
	ProfilePicture VARCHAR(500) NULL,
    FOREIGN KEY (RoleID) REFERENCES Role(RoleID)
);

-- Bảng Danh mục
CREATE TABLE Category (
    CategoryID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    CategoryName VARCHAR(100) NOT NULL
);

-- Bảng Khóa học
CREATE TABLE Course(
    CourseID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY, 
    CourseName VARCHAR(255) NOT NULL,
    Risk VARCHAR(50) NOT NULL,
    Duration INT,
    Description VARCHAR(1000),
    EnrollCount INT NULL CHECK (EnrollCount >= 0),
    ImageUrl VARCHAR(300),
    Status VARCHAR(40) NOT NULL,
    IsDisabled BOOLEAN NOT NULL DEFAULT false
);

-- Bảng Danh mục khóa học
CREATE TABLE CourseCategory (
    CategoryID INT NOT NULL,
    CourseID INT NOT NULL,
    PRIMARY KEY (CategoryID, CourseID),
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Bảng Bài học (chỉ chứa nội dung học, không có câu hỏi)
CREATE TABLE Lesson(
    LessonID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    CourseID INT NOT NULL,
    Title VARCHAR(255) NOT NULL,
    BriefDescription VARCHAR(200),
    Content TEXT,
    Duration INT, 
    VideoUrl VARCHAR(500),
    Status VARCHAR(40),
    IsDisabled BOOLEAN NOT NULL DEFAULT false,
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

CREATE TABLE LessonProgress (
    LessonID INT NOT NULL,
    AccountID INT NOT NULL,
    CompletionPercentage FLOAT DEFAULT 0,
    IsCompleted BOOLEAN DEFAULT false,
    LastUpdatedAt TIMESTAMP,
    LastValidTime TIMESTAMP, -- Đã đổi từ DATETIME sang TIMESTAMP
    PRIMARY KEY (LessonID, AccountID),
    FOREIGN KEY (LessonID) REFERENCES Lesson(LessonID),
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

-- Bảng Bài thi khóa học (mỗi khóa học có 1 bài thi)
CREATE TABLE CourseExam (
    ExamID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    CourseID INT NOT NULL UNIQUE, -- UNIQUE đảm bảo mỗi khóa học chỉ có 1 bài thi
    ExamTitle VARCHAR(255) NOT NULL,
    ExamDescription VARCHAR(500),
    PassingScore INT NOT NULL DEFAULT 80, -- Điểm tối thiểu để đậu
    IsDisabled BOOLEAN NOT NULL DEFAULT false,
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Bảng Câu hỏi thi
CREATE TABLE ExamQuestion (
    QuestionID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    ExamID INT NOT NULL,
    QuestionText VARCHAR(1000) NOT NULL,
    Type VARCHAR(20) NOT NULL DEFAULT 'multiple', -- multiple, single, true_false
    IsDisabled BOOLEAN NOT NULL DEFAULT false,
    FOREIGN KEY (ExamID) REFERENCES CourseExam(ExamID)
);

-- Bảng Đáp án thi
CREATE TABLE ExamAnswer (
    AnswerID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    QuestionID INT NOT NULL,
    AnswerText VARCHAR(1000) NOT NULL,
    IsCorrect BOOLEAN NOT NULL DEFAULT false,
    IsDisabled BOOLEAN NOT NULL DEFAULT false,
    FOREIGN KEY (QuestionID) REFERENCES ExamQuestion(QuestionID)
);

-- Bảng Đăng ký khóa học
CREATE TABLE Enrollment (
    EnrollmentID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    CourseID INT NOT NULL,
    AccountID INT NOT NULL,
    EnrollmentDate TIMESTAMP NOT NULL, -- Đã đổi từ DATETIME sang TIMESTAMP
    CompletedDate TIMESTAMP, -- Đã đổi từ DATETIME sang TIMESTAMP
    Status VARCHAR(20) NOT NULL,
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID),
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

-- Bảng Kết quả thi
CREATE TABLE ExamResult (
    ResultID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    ExamID INT NOT NULL,
    AccountID INT NOT NULL,
    CorrectAnswers INT NOT NULL,
    IsPassed BOOLEAN NOT NULL DEFAULT false,
    AnswerData TEXT, -- JSON chứa chi tiết câu trả lời
    FOREIGN KEY (ExamID) REFERENCES CourseExam(ExamID),
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

-- Bảng Tư vấn viên
CREATE TABLE Consultant (
    AccountID INT NOT NULL UNIQUE,
    Name VARCHAR(100) NOT NULL,
    Bio TEXT,
    Title VARCHAR(100),
    ImageUrl VARCHAR(255),
    IsDisabled BOOLEAN NOT NULL DEFAULT false,
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

-- Bảng Lịch tư vấn
CREATE TABLE ConsultantSchedule (
    ScheduleID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    AccountID INT NOT NULL,
    Date DATE NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    FOREIGN KEY (AccountID) REFERENCES Consultant(AccountID),
    CONSTRAINT UQ_Consultant_Schedule UNIQUE (AccountID, Date, StartTime)
);

-- Bảng Cuộc hẹn
CREATE TABLE Appointment (
    AppointmentID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    ConsultantID INT NOT NULL,
    AccountID INT NOT NULL,
    Time TIME NOT NULL,
    Date DATE NOT NULL,
    MeetingURL VARCHAR(255),
    Status VARCHAR(20) NOT NULL,
    Description TEXT,
    Duration INT NOT NULL,
    RejectedReason VARCHAR(500),
    Rating FLOAT,
    FOREIGN KEY (ConsultantID) REFERENCES Consultant(AccountID),
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID),
    CONSTRAINT UQ_Consultant_Date_Time UNIQUE (AccountID, Date, Time)
);

-- Bảng Bài viết
CREATE TABLE Article (
    BlogID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    AccountID INT NOT NULL,
    ArticleTitle VARCHAR(200),
    PublishedDate DATE NOT NULL,
    ImageUrl VARCHAR(255),
    Author VARCHAR(100) NOT NULL,
    Status VARCHAR(20) NOT NULL,
    Description VARCHAR(255),
    Content TEXT,
    IsDisabled BOOLEAN NOT NULL DEFAULT false,
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

-- Bảng Chương trình cộng đồng
CREATE TABLE CommunityProgram (
    ProgramID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    ProgramName VARCHAR(100) NOT NULL,
    Type VARCHAR(40) NULL DEFAULT 'online',
    Date DATE NOT NULL,
    Description VARCHAR(255),
    Content TEXT,
    Organizer VARCHAR(100),
    Url VARCHAR(300),
	"Platform" VARCHAR(50) NULL DEFAULT 'Zoom', -- Đặt trong dấu "" vì Platform là từ khóa
    ImageUrl VARCHAR(255),
    IsDisabled BOOLEAN NOT NULL DEFAULT false,
    Status VARCHAR(20) NOT NULL DEFAULT 'upcoming',
	ZoomLink VARCHAR(500) NULL,
    MeetingRoomName VARCHAR(255) NULL,
    CONSTRAINT CHK_ProgramStatus CHECK (Status IN ('upcoming', 'ongoing', 'completed')),
	CONSTRAINT CHK_Platform CHECK ("Platform" IN ('Zoom', NULL))
);

-- Bảng Người tham gia chương trình cộng đồng
CREATE TABLE CommunityProgramAttendee (
    ProgramID INT NOT NULL,
    AccountID INT NOT NULL,
    RegistrationDate TIMESTAMP NOT NULL, -- Đã đổi từ DATETIME2 sang TIMESTAMP
    Status VARCHAR(20) NOT NULL,
    SurveyBeforeCompleted BOOLEAN NOT NULL DEFAULT false,
    SurveyAfterCompleted BOOLEAN NOT NULL DEFAULT false,
    FOREIGN KEY (ProgramID) REFERENCES CommunityProgram(ProgramID),
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID),
	CONSTRAINT UQ_ProgramAttendee_ProgramID_AccountID UNIQUE (ProgramID, AccountID)
);

-- Bảng Chuyên môn
CREATE TABLE Specialty (
    SpecialtyID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    Name VARCHAR(100) UNIQUE NOT NULL
);

-- Bảng Chuyên môn của tư vấn viên
CREATE TABLE ConsultantSpecialty (
    AccountID INT,
    SpecialtyID INT,
    PRIMARY KEY (AccountID, SpecialtyID),
    FOREIGN KEY (AccountID) REFERENCES Consultant(AccountID),
    FOREIGN KEY (SpecialtyID) REFERENCES Specialty(SpecialtyID)
);

-- Bảng Bằng cấp
CREATE TABLE Qualification (
    QualificationID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    Name VARCHAR(100) UNIQUE NOT NULL
);

-- Bảng Bằng cấp của tư vấn viên
CREATE TABLE ConsultantQualification (
    AccountID INT,
    QualificationID INT,
    PRIMARY KEY (AccountID, QualificationID),
    FOREIGN KEY (AccountID) REFERENCES Consultant(AccountID),
    FOREIGN KEY (QualificationID) REFERENCES Qualification(QualificationID)
);

-- Bảng Danh mục tư vấn viên
CREATE TABLE ConsultantCategory (
    AccountID INT, 
    CategoryID INT,
    PRIMARY KEY (AccountID, CategoryID),
    FOREIGN KEY (AccountID) REFERENCES Consultant(AccountID),
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

-- Bảng Danh mục khảo sát
CREATE TABLE SurveyCategory(
    SurveyCategoryID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    SurveyCategoryName VARCHAR(200)
);

-- Bảng Khảo sát
CREATE TABLE Survey(
    SurveyID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    Description TEXT NOT NULL,
    Type BOOLEAN NOT NULL, -- Đã đổi từ BIT sang BOOLEAN
    SurveyCategoryID INT,
    FOREIGN KEY (SurveyCategoryID) REFERENCES SurveyCategory(SurveyCategoryID)
);

-- Bảng Khảo sát chương trình cộng đồng
CREATE TABLE CommunityProgramSurvey (
    SurveyID INT NOT NULL,
    ProgramID INT NOT NULL,
    Type VARCHAR(20) NOT NULL,
    SurveyType VARCHAR(20) NOT NULL,
    FOREIGN KEY (SurveyID) REFERENCES Survey(SurveyID),
    FOREIGN KEY (ProgramID) REFERENCES CommunityProgram(ProgramID),
    CONSTRAINT PK_CommunityProgramSurvey PRIMARY KEY (ProgramID, SurveyID)
);

-- Bảng Phản hồi khảo sát
CREATE TABLE SurveyResponse (
    ResponseID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    AccountID INT NOT NULL,
    ProgramID INT NOT NULL,
    SurveyType VARCHAR(10) NOT NULL CHECK (SurveyType IN ('before', 'after')),
    ResponseData TEXT NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Đã đổi từ GETDATE()
    FOREIGN KEY (AccountID) REFERENCES Account(AccountID),
    FOREIGN KEY (ProgramID) REFERENCES CommunityProgram(ProgramID),
    UNIQUE(AccountID, ProgramID, SurveyType)
);

--Bảng Assessment
CREATE TABLE AssessmentResults (
    ResultID INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    AccountID INT NOT NULL,
    AssessmentID INT NOT NULL,
    Score INT NOT NULL, 
    RiskLevel VARCHAR(50),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Đã đổi từ GETDATE()
	FOREIGN KEY (AccountID) REFERENCES Account(AccountID)
);

-- ==================== DỮ LIỆU MẪU ====================

-- Chèn dữ liệu vào bảng Role
INSERT INTO Role (RoleName)
VALUES 
    ('Admin'),
    ('Manager'),
    ('Staff'),
    ('Consultant'),
    ('Member');

-- Chèn dữ liệu vào bảng Account
INSERT INTO Account (Username, Email, Password, FullName, RoleID, DateOfBirth, CreatedAt, IsDisabled)
VALUES 
    ('sarah.johnson', 'consultant1@example.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'Sarah Johnson', 4, '1975-03-15', NOW(), false),
    ('michael.rodriguez', 'consultant2@example.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'Michael Rodriguez', 4, '1980-07-22', NOW(), false),
    ('lisa.chen', 'consultant3@example.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'Lisa Chen', 4, '1978-11-10', NOW(), false),
    ('james.williams', 'consultant4@example.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'James Williams', 4, '1985-04-05', NOW(), false),
    ('aisha.patel', 'consultant5@example.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'Aisha Patel', 4, '1982-09-18', NOW(), false),
    ('robert.thompson', 'consultant6@example.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'Robert Thompson', 4, '1970-12-30', NOW(), false),
    ('Admin', 'admin@gmail.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'Admin', 1, '2000-01-01', NOW(), false),
    ('Staff', 'staff@gmail.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'Staff', 3, '2000-01-01', NOW(), false),
    ('Manager', 'manager@gmail.com', '$2b$10$SUMEhE51GeZI5pHMmGA1h.zon6uPx799CS1ep1ytD6HY/WU2Y.eAq', 'Manager', 2, '2000-01-01', NOW(), false);

-- Chèn dữ liệu vào bảng Category
INSERT INTO Category (CategoryName) 
VALUES 
    ('Học sinh'), 
    ('Sinh viên'), 
    ('Phụ huynh'), 
    ('Giáo viên');

-- Chèn dữ liệu vào bảng Course
INSERT INTO Course (CourseName, Risk, Description, ImageUrl, Status, IsDisabled)
VALUES
    ('Nhận Thức Về Ma Túy Dành Cho Thiếu Niên', 'cao', 'Tìm hiểu về các rủi ro của việc sử dụng ma túy, các chất thường gặp và cách hiệu quả để chống lại áp lực từ bạn bè.', 'https://images.pexels.com/photos/8197525/pexels-photo-8197525.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=2', 'active', false),
    ('Chiến Lược Phòng Ngừa Dành Cho Phụ Huynh', 'thấp', 'Khóa học giúp phụ huynh nhận biết các dấu hiệu cảnh báo và có các cuộc trò chuyện hiệu quả về ma túy với con cái.', 'https://images.pexels.com/photos/7282588/pexels-photo-7282588.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=2', 'active', false),
    ('Kỹ Thuật Phòng Ngừa Trong Lớp Học', 'trung bình', 'Trang bị cho giáo viên các công cụ và phương pháp để giáo dục phòng ngừa và thúc đẩy quyết định lành mạnh trong lớp học.', 'https://images.pexels.com/photos/5212703/pexels-photo-5212703.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=2', 'inactive', false);

-- Chèn dữ liệu vào bảng CourseCategory
INSERT INTO CourseCategory (CategoryID, CourseID) 
VALUES 
    (1, 1), (3, 2), (4, 3);

-- Chèn dữ liệu vào bảng Lesson
INSERT INTO Lesson (CourseID, Title, BriefDescription, Content, Duration, VideoUrl, Status, IsDisabled)
VALUES
    (1, 'Hiểu Về Lạm Dụng Ma Túy', 'Giới thiệu về những nguy hiểm của việc lạm dụng ma túy và tác động của nó đến cá nhân và xã hội.', 'Lạm dụng ma túy là hành vi sử dụng thường xuyên các chất gây nghiện hoặc bất hợp pháp như heroin, cocaine, cần sa hoặc thuốc kê đơn mà không có chỉ định y tế. Hành vi này có thể gây ra các hậu quả nghiêm trọng về sức khỏe thể chất và tinh thần, dẫn đến các bệnh mãn tính, rối loạn tâm thần, và thậm chí là tử vong.', 10, 'https://pub-c80ab61e224247d3844a5ac611beb8f7.r2.dev/lesson_1.mp4', 'active', false),
    (1, 'Tầm Quan Trọng Của Việc Nói Không', 'Học các chiến lược để chống lại áp lực từ bạn bè và nói không với ma túy.', 'Khi đối mặt với áp lực từ bạn bè hoặc môi trường xung quanh, nhiều người – đặc biệt là thanh thiếu niên – cảm thấy khó khăn trong việc từ chối sử dụng ma túy. Việc học cách nói không một cách dứt khoát và tự tin là một kỹ năng thiết yếu trong việc phòng tránh rủi ro liên quan đến ma túy.', 8, 'https://pub-c80ab61e224247d3844a5ac611beb8f7.r2.dev/lesson_2.mp4', 'active', false),
    (1, 'Hoạt Động Thay Thế Lành Mạnh', 'Khám phá các hoạt động tích cực thay thế cho việc sử dụng ma túy.', 'Việc tìm kiếm những hoạt động tích cực và lành mạnh để thay thế cho việc sử dụng ma túy là một chiến lược hiệu quả trong phòng chống nghiện ngập. Khi con người có những mục tiêu, đam mê và niềm vui trong cuộc sống, họ sẽ ít bị cám dỗ bởi các chất gây nghiện.', 9, 'https://pub-c80ab61e224247d3844a5ac611beb8f7.r2.dev/lesson_3.mp4', 'active', false),
    (2, 'Nhận Biết Dấu Hiệu Cảnh Báo', 'Cách phụ huynh có thể nhận biết các dấu hiệu cảnh báo ở con cái.', 'Là phụ huynh, việc nhận biết sớm các dấu hiệu cảnh báo về việc sử dụng ma túy ở con cái là rất quan trọng. Việc can thiệp sớm có thể giúp cứu lấy cuộc đời của một người trước khi tình trạng trở nên nghiêm trọng hơn.', 12, 'https://pub-c80ab61e224247d3844a5ac611beb8f7.r2.dev/lesson_4.mp4', 'active', false),
    (2, 'Giao Tiếp Hiệu Quả Với Con Cái', 'Hướng dẫn cách trò chuyện về ma túy với con cái một cách hiệu quả.', 'Việc tạo ra những cuộc trò chuyện mở và trung thực với con cái về ma túy là một phần quan trọng trong việc phòng ngừa. Phụ huynh cần tìm hiểu cách tiếp cận chủ đề này một cách phù hợp với từng độ tuổi.', 15, 'https://pub-c80ab61e224247d3844a5ac611beb8f7.r2.dev/lesson_5.mp4', 'active', false),
    (3, 'Tâm Lý Học Phát Triển Và Ma Túy', 'Hiểu về tâm lý học phát triển và nguy cơ sử dụng ma túy ở học sinh.', 'Giáo viên cần hiểu rõ về giai đoạn phát triển của học sinh để có thể nhận biết những yếu tố nguy cơ và bảo vệ các em khỏi ma túy. Mỗi độ tuổi có những đặc điểm riêng cần được quan tâm.', 20, 'https://pub-c80ab61e224247d3844a5ac611beb8f7.r2.dev/lesson_6.mp4', 'active', false),
    (3, 'Tạo Môi Trường Lớp Học An Toàn', 'Cách xây dựng môi trường lớp học tích cực và an toàn.', 'Một môi trường lớp học tích cực, hỗ trợ có thể là yếu tố bảo vệ quan trọng giúp học sinh tránh xa ma túy. Giáo viên đóng vai trò quan trọng trong việc tạo ra không gian này.', 18, 'https://pub-c80ab61e224247d3844a5ac611beb8f7.r2.dev/lesson_7.mp4', 'active', false);

-- Chèn dữ liệu vào bảng CourseExam
INSERT INTO CourseExam (CourseID, ExamTitle, ExamDescription, PassingScore, IsDisabled)
VALUES
    (1, 'Bài Thi Nhận Thức Về Ma Túy', 'Bài thi đánh giá hiểu biết về ma túy và các phương pháp phòng ngừa', 70, false),
    (2, 'Bài Thi Chiến Lược Phòng Ngừa', 'Bài thi đánh giá khả năng áp dụng các chiến lược phòng ngừa', 75, false),
    (3, 'Bài Thi Kỹ Thuật Giảng Dạy', 'Bài thi đánh giá kỹ năng giảng dạy về phòng chống ma túy', 80, false);

-- Chèn dữ liệu vào bảng ExamQuestion
INSERT INTO ExamQuestion (ExamID, QuestionText, Type, IsDisabled)
VALUES
    (1, 'Hoạt động nào sau đây được coi là lành mạnh và tích cực?', 'multiple', false),
    (1, 'Hậu quả nào sau đây có thể xảy ra do lạm dụng ma túy?', 'multiple', false),
    (1, 'Chiến lược nào sau đây giúp bạn từ chối sử dụng ma túy hiệu quả?', 'multiple', false),
    (2, 'Dấu hiệu nào sau đây có thể cho thấy một người đang có vấn đề với ma túy?', 'multiple', false),
    (2, 'Phụ huynh nên làm gì khi phát hiện con mình có dấu hiệu sử dụng ma túy?', 'multiple', false),
    (3, 'Phương pháp giảng dạy nào hiệu quả nhất cho giáo dục phòng chống ma túy?', 'multiple', false);

-- Chèn dữ liệu vào bảng ExamAnswer
INSERT INTO ExamAnswer (QuestionID, AnswerText, IsCorrect)
VALUES
    (1, 'Chơi thể thao', true),
    (1, 'Xem TV suốt ngày', false),
    (1, 'Ngủ muộn và dậy trễ', false),
    (1, 'Tham gia vào các hoạt động tình nguyện', true),
    (2, 'Rối loạn tâm thần', true),
    (2, 'Cải thiện trí nhớ', false),
    (2, 'Gia tăng nguy cơ tử vong', true),
    (2, 'Làm cho người dùng khỏe mạnh hơn', false),
    (3, 'Tự tin nói "Không" và rời khỏi tình huống', true),
    (3, 'Giả vờ đồng ý để không bị bạn bè ghét', false),
    (3, 'Sử dụng lý do chính đáng để từ chối', true),
    (3, 'Im lặng và làm theo số đông', false),
    (4, 'Sụt cân nhanh và thay đổi hành vi', true),
    (4, 'Tham gia hoạt động tình nguyện thường xuyên', false),
    (4, 'Xa lánh bạn bè và bỏ học', true),
    (4, 'Làm việc hiệu quả và có kỷ luật', false),
    (5, 'Trò chuyện cởi mở và tìm hiểu nguyên nhân', true),
    (5, 'La mắng và phạt nặng ngay lập tức', false),
    (5, 'Tìm kiếm sự hỗ trợ từ chuyên gia', true),
    (5, 'Phớt lờ và hy vọng vấn đề tự giải quyết', false),
    (6, 'Sử dụng các ví dụ thực tế và tương tác', true),
    (6, 'Chỉ đọc thông tin từ sách giáo khoa', false),
    (6, 'Tạo môi trường thảo luận mở và an toàn', true),
    (6, 'Sử dụng phương pháp đe dọa và sợ hãi', false);

-- Chèn dữ liệu vào bảng Consultant
INSERT INTO Consultant (AccountID, Name, Title, Bio, ImageUrl, IsDisabled)
VALUES
    (1, 'Tiến sĩ Sarah Johnson', 'Nhà Tâm Lý Học Lâm Sàng', 'Tiến sĩ Johnson có hơn 15 năm kinh nghiệm làm việc với thanh thiếu niên và gia đình trong lĩnh vực phòng ngừa và can thiệp sử dụng chất.', 'https://images.pexels.com/photos/5214413/pexels-photo-5214413.jpeg', false),
    (2, 'Michael Rodriguez, LCSW', 'Nhân Viên Xã Hội Lâm Sàng', 'Michael mang đến nhiều kinh nghiệm trong việc phòng ngừa sử dụng chất và hỗ trợ hồi phục.', 'https://images.pexels.com/photos/6180568/pexels-photo-6180568.jpeg', false),
    (3, 'Tiến sĩ Lisa Chen', 'Bác sĩ Tâm Thần Trẻ Em', 'Tiến sĩ Chen chuyên về tâm thần trẻ em và vị thành niên với trọng tâm là các phương pháp phòng ngừa.', 'https://images.pexels.com/photos/5726837/pexels-photo-5726837.jpeg', false);

-- Chèn dữ liệu vào bảng ConsultantSchedule
INSERT INTO ConsultantSchedule (AccountID, Date, StartTime, EndTime) 
VALUES 
    (1, '2025-07-31', '08:00', '20:00'),
    (2, '2025-08-01', '08:00', '20:00'),
    (3, '2025-08-01', '08:00', '20:00');

-- Chèn dữ liệu vào bảng Specialty
INSERT INTO Specialty (Name) 
VALUES
    ('Phòng Ngừa Sử Dụng Chất'),
    ('Tư Vấn Vị Thành Niên'),
    ('Trị Liệu Gia Đình'),
    ('Hồi Phục Sử Dụng Chất'),
    ('Sức Khỏe Tâm Thần Thanh Thiếu Niên');

-- Chèn dữ liệu vào bảng Qualification
INSERT INTO Qualification (Name) 
VALUES
    ('Tiến sĩ Tâm lý học lâm sàng'),
    ('Thạc sĩ Công tác Xã hội'),
    ('Bác sĩ Y khoa'),
    ('Nhà tâm lý học lâm sàng được cấp phép'),
    ('Nhân viên xã hội lâm sàng có giấy phép');

-- Chèn dữ liệu vào bảng ConsultantSpecialty
INSERT INTO ConsultantSpecialty (AccountID, SpecialtyID) 
VALUES
    (1, 1), (1, 2), (1, 3),
    (2, 4), (2, 5), (2, 1),
    (3, 5), (3, 2), (3, 3);

-- Chèn dữ liệu vào bảng ConsultantQualification
INSERT INTO ConsultantQualification (AccountID, QualificationID) 
VALUES
    (1, 1), (1, 4),
    (2, 2), (2, 5),
    (3, 3), (3, 1);

-- Chèn dữ liệu vào bảng ConsultantCategory
INSERT INTO ConsultantCategory (AccountID, CategoryID)
VALUES
    (1, 1), (1, 2), (1, 3),
    (2, 1), (2, 2), (2, 3),
    (3, 1), (3, 2), (3, 3);

-- Chèn dữ liệu mẫu vào bảng Article
INSERT INTO Article (AccountID, ArticleTitle, PublishedDate, ImageUrl, Author, Status, Description, Content, IsDisabled)
VALUES 
    (7, 'Chiến Lược Phòng Ngừa Ma Túy Hiệu Quả', '2025-06-09', 
     'https://phuong3.tayninh.gov.vn/uploads/news/2024_05/145242phong-chong-ma-tuy.jpg', 
     'Admin', 'Published', 
     'Cách xây dựng chiến lược phòng ngừa ma túy trong cộng đồng.', 
     'Ma túy là một trong những hiểm họa lớn đối với sức khỏe, an ninh và sự phát triển bền vững của xã hội. Để đối phó với vấn nạn này, các chiến lược phòng ngừa ma túy hiệu quả cần được triển khai đồng bộ, lâu dài và toàn diện ở nhiều cấp độ – từ gia đình, nhà trường đến cộng đồng và chính quyền.', 
     false),
    (7, 'Vai Trò Của Gia Đình Trong Phòng Chống Ma Túy', '2025-06-10', 
     'https://phuong3.tayninh.gov.vn/uploads/news/2024_05/2023_06_09_03_08_232.jpg', 
     'Admin', 'Published', 
     'Hướng dẫn gia đình hỗ trợ con em tránh xa ma túy.', 
     'Ma túy không chỉ là vấn nạn xã hội mà còn là cơn ác mộng đối với mỗi gia đình. Trong cuộc chiến phòng chống ma túy, gia đình đóng vai trò then chốt, vừa là điểm tựa tinh thần, vừa là "lá chắn" đầu tiên giúp con em tránh xa con đường sai lầm.', 
     false),
    (7, 'Giáo Dục Ý Thức Về Ma Túy Ở Trường Học', '2025-06-11', 
     'https://tc.cdnchinhphu.vn/Uploaded/phanthugiang/2015_11_03/article.jpg', 
     'Admin', 'Published', 
     'Vai trò của giáo dục trong phòng chống ma túy.', 
     'Trong bối cảnh ma túy ngày càng len lỏi vào đời sống, đặc biệt ảnh hưởng mạnh đến giới trẻ, trường học không chỉ là nơi truyền đạt tri thức mà còn là "pháo đài" đầu tiên cần xây dựng để ngăn chặn hiểm họa này.', 
     false);

INSERT INTO CommunityProgram (ProgramName, Type, Date, Description, Content, Organizer, ImageUrl, IsDisabled, Status)
VALUES 
    ('Chương trình Phòng Chống Ma Túy', 'online', '2025-08-15', 
     'Chương trình giáo dục nâng cao nhận thức về ma túy cho thanh niên.', 
     'Chương trình này cung cấp các buổi hội thảo trực tuyến nhằm giáo dục thanh thiếu niên về tác hại của ma túy, cách nhận biết các chất gây nghiện phổ biến và kỹ năng từ chối áp lực từ bạn bè. Nội dung bao gồm:

• Hiểu biết về các loại ma túy phổ biến
• Tác hại của ma túy đối với sức khỏe và xã hội  
• Kỹ năng từ chối áp lực nhóm
• Các nguồn hỗ trợ và tư vấn
• Xây dựng lối sống lành mạnh', 
     'Công an tỉnh Nam Định', 
     'https://svhttdl.binhphuoc.gov.vn/uploads/news/2025_06/image-20250608052725-1.png', 
     false, 'completed'),
     
    ('Hội Thảo Kỹ Năng Từ Chối Ma Túy', 'online', '2025-08-20', 
     'Hội thảo thực hành kỹ năng từ chối áp lực sử dụng ma túy.', 
     'Hội thảo trực tuyến này tập trung vào việc trang bị cho người tham gia các kỹ năng thực tế để từ chối ma túy trong các tình huống áp lực xã hội. Chương trình bao gồm:

• Nhận diện các tình huống rủi ro
• Thực hành kỹ năng giao tiếp assertive
• Xây dựng sự tự tin và khả năng tự bảo vệ
• Phương pháp xử lý áp lực từ bạn bè
• Xây dựng mạng lưới hỗ trợ tích cực
• Kỹ thuật quản lý stress và cảm xúc', 
     'Đoàn Trường THPT Nguyễn Du', 
     'https://cdn.pixabay.com/photo/2017/07/31/11/21/people-2557396_1280.jpg', 
     false, 'completed'),
     
    ('Chương trình Tuyên truyền Tác hại Ma túy', 'online', '2025-09-01', 
     'Chương trình tuyên truyền về tác hại của ma túy và các chất gây nghiện.', 
     'Chương trình tuyên truyền toàn diện về tác hại của ma túy, bao gồm các hoạt động giáo dục đa dạng:

• Chia sẻ kinh nghiệm từ những người đã cai nghiện thành công
• Thống kê và số liệu về tình hình ma túy hiện tại
• Các biện pháp phòng ngừa và điều trị
• Vai trò của gia đình và cộng đồng
• Chính sách pháp luật về ma túy
• Hỗ trợ tâm lý cho người nghiện và gia đình', 
     'Sở Y tế Nam Định', 
     'https://cdn.pixabay.com/photo/2016/11/29/03/36/audience-1867754_1280.jpg', 
     false, 'upcoming');

-- Chèn dữ liệu vào bảng SurveyCategory
INSERT INTO SurveyCategory (SurveyCategoryName)
VALUES ('Khảo sát chương trình cộng đồng');

-- Chèn dữ liệu vào bảng Survey
INSERT INTO Survey (Description, Type, SurveyCategoryID)
VALUES 
    ('Khảo sát trước sự kiện: Kỳ vọng và kinh nghiệm', true, 1),
    ('Khảo sát sau sự kiện: Phản hồi và góp ý', true, 1);
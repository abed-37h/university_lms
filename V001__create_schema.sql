
CREATE DATABASE University_LMS;

CREATE TABLE Person (
    person_id INT IDENTITY(1, 1) PRIMARY KEY,
    first_name NVARCHAR(60),
    last_name NVARCHAR(60),
    email NVARCHAR(255) UNIQUE,
    phone NVARCHAR(40),
    dob DATE,
    gender NVARCHAR(20),
    national_id NVARCHAR(50) UNIQUE,
    is_active BIT
);

CREATE TABLE Role (
    role_id INT IDENTITY(1, 1) PRIMARY KEY,
    role_name NVARCHAR(50) UNIQUE
);

CREATE TABLE UserAccount (
    user_id INT IDENTITY(1, 1) PRIMARY KEY,
    person_id INT,
    username NVARCHAR(80) UNIQUE,
    password_hash VARBINARY(256),
    role_id INT,
    last_login_at DATETIME2(0),
    FOREIGN KEY (person_id) REFERENCES Person(person_id),
    FOREIGN KEY (role_id) REFERENCES Role(role_id)
);

CREATE TABLE Department (
    dept_id INT IDENTITY(1, 1) PRIMARY KEY,
    name NVARCHAR(120) UNIQUE,
    code NVARCHAR(20) UNIQUE,
    chair_person_id INT,
    FOREIGN KEY (chair_person_id) REFERENCES Person(person_id)
);

CREATE TABLE Program (
    program_id INT IDENTITY(1, 1) PRIMARY KEY,
    dept_id INT,
    name NVARCHAR(120),
    code NVARCHAR(20) UNIQUE,
    level NVARCHAR(20),
    credits_required INT,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

CREATE TABLE StatusStudent (
    status_id INT IDENTITY(1, 1) PRIMARY KEY,
    status_name NVARCHAR(40) UNIQUE
);

CREATE TABLE StudentProfile (
    student_id INT IDENTITY(1, 1) PRIMARY KEY,
    person_id INT UNIQUE,
    program_id INT,
    student_no NVARCHAR(30) UNIQUE,
    cohort_year INT,
    status_id INT,
    FOREIGN KEY (person_id) REFERENCES Person(person_id),
    FOREIGN KEY (program_id) REFERENCES Program(program_id),
    FOREIGN KEY (status_id) REFERENCES StatusStudent(status_id)
);

CREATE TABLE Instructor_Profile (
    instructor_id INT IDENTITY(1, 1) PRIMARY KEY,
    person_id INT UNIQUE,
    hire_date DATE,
    rank NVARCHAR(30),
);

CREATE TABLE Term (
    term_id INT IDENTITY(1, 1) PRIMARY KEY,
    name NVARCHAR(60),
    code NVARCHAR(20) UNIQUE,
    start_date DATE,
    end_date DATE,
    is_registration_open BIT
);

CREATE TABLE Course (
    course_id INT IDENTITY(1, 1) PRIMARY KEY,
    dept_id INT,
    course_code NVARCHAR(20) UNIQUE,
    title NVARCHAR(200),
    credits DECIMAL(3, 1),
    description NVARCHAR(MAX),
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

CREATE TABLE CoursePrerequisite (
    min_grade NVARCHAR(2),
    course_id INT,
    prereq_course_id INT,
    PRIMARY KEY (course_id, prereq_course_id),
    FOREIGN KEY (course_id) REFERENCES Course(course_id),
    FOREIGN KEY (prereq_course_id) REFERENCES Course(course_id)
);

CREATE TABLE DeliveryMode (
    delivery_mode_id INT IDENTITY(1, 1) PRIMARY KEY,
    mode_name NVARCHAR(30) UNIQUE
);

CREATE TABLE CourseSection (
    section_id INT IDENTITY(1, 1) PRIMARY KEY,
    course_id INT,
    term_id INT,
    section_code NVARCHAR(20),
    capacity INT,
    delivery_mode_id INT,
    FOREIGN KEY (course_id) REFERENCES Course(course_id),
    FOREIGN KEY (term_id) REFERENCES Term(term_id),
    FOREIGN KEY (delivery_mode_id) REFERENCES DeliveryMode(delivery_mode_id)
);

CREATE TABLE SectionInstructorRoom (
    room_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT,
    instructor_id INT,
    role_id INT,
    building NVARCHAR(60),
    room_number NVARCHAR(20),
    capacity INT,
    CONSTRAINT UQ_building_room_number UNIQUE (building, room_number),
    -- PRIMARY KEY (section_id, instructor_id),
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id),
    FOREIGN KEY (instructor_id) REFERENCES Instructor_Profile(instructor_id),
    FOREIGN KEY (role_id) REFERENCES Role(role_id)
);

CREATE TABLE ClassMeeting (
    meeting_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT,
    room_id INT,
    day_of_week TINYINT,
    start_time TIME,
    end_time TIME,
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id),
    FOREIGN KEY (room_id) REFERENCES SectionInstructorRoom(room_id)
);

CREATE TABLE StatusEnroll (
    status_id INT IDENTITY(1, 1) PRIMARY KEY,
    status_name NVARCHAR(30) UNIQUE
);

CREATE TABLE Enrollment (
    enroll_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT,
    student_id INT,
    enrolled_at DATETIME2(0),
    status_id INT,
    CONSTRAINT UQ_section_id_student_id UNIQUE (section_id, student_id),
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id),
    FOREIGN KEY (student_id) REFERENCES StudentProfile(student_id),
    FOREIGN KEY (status_id) REFERENCES StatusEnroll(status_id)
);

CREATE TABLE ContentModule (
    module_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT,
    title NVARCHAR(200),
    order_index INT,
    release_at DATETIME2(0),
    close_at DATETIME2(0),
    is_published BIT,
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id)
);

CREATE TABLE ContentItem (
    item_id INT IDENTITY(1, 1) PRIMARY KEY,
    module_id INT,
    item_type NVARCHAR(20),
    title NVARCHAR(200),
    url_or_path NVARCHAR(400),
    order_index INT,
    is_published BIT,
    FOREIGN KEY (module_id) REFERENCES ContentModule(module_id)
);

CREATE TABLE Assignment (
    assignment_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT,
    title NVARCHAR(200),
    due_at DATETIME2(0),
    max_points DECIMAL(6, 2),
    submission_type NVARCHAR(20),
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id)
);

CREATE TABLE Submission (
    submission_id INT IDENTITY(1, 1) PRIMARY KEY,
    assignment_id INT,
    student_id INT,
    submitted_at DATETIME2(0),
    content_path_or_text NVARCHAR(MAX),
    is_late BIT,
    CONSTRAINT UQ_assignment_id_student_id UNIQUE(assignment_id, student_id),
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id),
    FOREIGN KEY (student_id) REFERENCES StudentProfile(student_id)
);

CREATE TABLE GradeItem (
    grade_item_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT,
    title NVARCHAR(200),
    max_points DECIMAL(6, 2),
    weight_pct DECIMAL(5, 2),
    source_type NVARCHAR(20),
    source_id INT,
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id)
);

CREATE TABLE Grade (
    grade_id INT IDENTITY(1, 1) PRIMARY KEY,
    grade_item_id INT,
    student_id INT,
    points_earned DECIMAL(6, 2),
    graded_at DATETIME2(0),
    grader_instructor_id INT,
    CONSTRAINT UQ_grade_item_id_student_id UNIQUE (grade_item_id, student_id),
    FOREIGN KEY (grade_item_id) REFERENCES GradeItem(grade_item_id),
    FOREIGN KEY (student_id) REFERENCES StudentProfile(student_id),
    FOREIGN KEY (grader_instructor_id) REFERENCES Instructor_Profile(instructor_id)
);

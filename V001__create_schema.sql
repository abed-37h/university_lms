
IF NOT EXISTS (
    SELECT name 
    FROM sys.databases 
    WHERE name = N'University_LMS'
)
BEGIN
    CREATE DATABASE University_LMS;
END
GO

USE University_LMS;
GO

CREATE TABLE Person (
    person_id INT IDENTITY(1, 1) PRIMARY KEY,
    first_name NVARCHAR(60) NOT NULL,
    last_name NVARCHAR(60) NOT NULL,
    email NVARCHAR(255) UNIQUE,
    phone NVARCHAR(40),
    dob DATE NOT NULL,
    gender NVARCHAR(20) NOT NULL,
    national_id NVARCHAR(50) UNIQUE,
    is_active BIT NOT NULL
);

CREATE TABLE Role (
    role_id INT IDENTITY(1, 1) PRIMARY KEY,
    role_name NVARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE UserAccount (
    user_id INT IDENTITY(1, 1) PRIMARY KEY,
    person_id INT NOT NULL,
    username NVARCHAR(80) UNIQUE NOT NULL,
    password_hash VARBINARY(256) NOT NULL,
    role_id INT NOT NULL,
    last_login_at DATETIME2(0),
    FOREIGN KEY (person_id) REFERENCES Person(person_id),
    FOREIGN KEY (role_id) REFERENCES Role(role_id)
);

CREATE TABLE Department (
    dept_id INT IDENTITY(1, 1) PRIMARY KEY,
    name NVARCHAR(120) UNIQUE NOT NULL,
    code NVARCHAR(20) UNIQUE NOT NULL,
    chair_person_id INT,
    FOREIGN KEY (chair_person_id) REFERENCES Person(person_id)
);

CREATE TABLE Program (
    program_id INT IDENTITY(1, 1) PRIMARY KEY,
    dept_id INT NOT NULL,
    name NVARCHAR(120) NOT NULL,
    code NVARCHAR(20) UNIQUE NOT NULL,
    level NVARCHAR(20) NOT NULL,
    credits_required INT NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

CREATE TABLE StatusStudent (
    status_id INT IDENTITY(1, 1) PRIMARY KEY,
    status_name NVARCHAR(40) UNIQUE NOT NULL
);

CREATE TABLE StudentProfile (
    student_id INT IDENTITY(1, 1) PRIMARY KEY,
    person_id INT UNIQUE NOT NULL,
    program_id INT NOT NULL,
    student_no NVARCHAR(30) UNIQUE NOT NULL,
    cohort_year INT,
    status_id INT NOT NULL,
    FOREIGN KEY (person_id) REFERENCES Person(person_id),
    FOREIGN KEY (program_id) REFERENCES Program(program_id),
    FOREIGN KEY (status_id) REFERENCES StatusStudent(status_id)
);

CREATE TABLE InstructorProfile (
    instructor_id INT IDENTITY(1, 1) PRIMARY KEY,
    person_id INT UNIQUE NOT NULL,
    hire_date DATE NOT NULL,
    rank NVARCHAR(30) NOT NULL,
);

CREATE TABLE Term (
    term_id INT IDENTITY(1, 1) PRIMARY KEY,
    name NVARCHAR(60) NOT NULL,
    code NVARCHAR(20) UNIQUE NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_registration_open BIT NOT NULL
);

CREATE TABLE Course (
    course_id INT IDENTITY(1, 1) PRIMARY KEY,
    dept_id INT NOT NULL,
    course_code NVARCHAR(20) UNIQUE NOT NULL,
    title NVARCHAR(200) NOT NULL,
    credits DECIMAL(3, 1) NOT NULL,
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
    mode_name NVARCHAR(30) UNIQUE NOT NULL
);

CREATE TABLE CourseSection (
    section_id INT IDENTITY(1, 1) PRIMARY KEY,
    course_id INT NOT NULL,
    term_id INT NOT NULL,
    section_code NVARCHAR(20) NOT NULL,
    capacity INT,
    delivery_mode_id INT,
    FOREIGN KEY (course_id) REFERENCES Course(course_id),
    FOREIGN KEY (term_id) REFERENCES Term(term_id),
    FOREIGN KEY (delivery_mode_id) REFERENCES DeliveryMode(delivery_mode_id)
);

CREATE TABLE Room (
    section_id INT NOT NULL,
    instructor_id INT NOT NULL,
    role_id INT NOT NULL,
    building NVARCHAR(60) NOT NULL,
    room_number NVARCHAR(20) NOT NULL,
    capacity INT,
    CONSTRAINT UQ_building_room_number UNIQUE (building, room_number),
    PRIMARY KEY (section_id, instructor_id),
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id),
    FOREIGN KEY (instructor_id) REFERENCES InstructorProfile(instructor_id),
    FOREIGN KEY (role_id) REFERENCES Role(role_id)
);

CREATE TABLE ClassMeeting (
    meeting_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT NOT NULL,
    instructor_id INT NOT NULL,
    day_of_week TINYINT NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id),
    FOREIGN KEY (instructor_id) REFERENCES InstructorProfile(instructor_id),
    FOREIGN KEY (section_id, instructor_id) REFERENCES Room(section_id, instructor_id)
);

CREATE TABLE StatusEnroll (
    status_id INT IDENTITY(1, 1) PRIMARY KEY,
    status_name NVARCHAR(30) UNIQUE NOT NULL
);

CREATE TABLE Enrollment (
    enroll_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT NOT NULL,
    student_id INT NOT NULL,
    enrolled_at DATETIME2(0),
    status_id INT NOT NULL,
    CONSTRAINT UQ_section_id_student_id UNIQUE (section_id, student_id),
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id),
    FOREIGN KEY (student_id) REFERENCES StudentProfile(student_id),
    FOREIGN KEY (status_id) REFERENCES StatusEnroll(status_id)
);

CREATE TABLE ContentModule (
    module_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT NOT NULL,
    title NVARCHAR(200) NOT NULL,
    order_index INT,
    release_at DATETIME2(0),
    close_at DATETIME2(0),
    is_published BIT NOT NULL,
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id)
);

CREATE TABLE ContentItem (
    item_id INT IDENTITY(1, 1) PRIMARY KEY,
    module_id INT NOT NULL,
    item_type NVARCHAR(20) NOT NULL,
    title NVARCHAR(200) NOT NULL,
    url_or_path NVARCHAR(400) NOT NULL,
    order_index INT,
    is_published BIT NOT NULL,
    FOREIGN KEY (module_id) REFERENCES ContentModule(module_id)
);

CREATE TABLE Assignment (
    assignment_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT NOT NULL,
    title NVARCHAR(200) NOT NULL,
    due_at DATETIME2(0) NOT NULL,
    max_points DECIMAL(6, 2) NOT NULL,
    submission_type NVARCHAR(20),
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id)
);

CREATE TABLE Submission (
    submission_id INT IDENTITY(1, 1) PRIMARY KEY,
    assignment_id INT NOT NULL,
    student_id INT NOT NULL,
    submitted_at DATETIME2(0) NOT NULL,
    content_path_or_text NVARCHAR(MAX),
    is_late BIT,
    CONSTRAINT UQ_assignment_id_student_id UNIQUE(assignment_id, student_id),
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id),
    FOREIGN KEY (student_id) REFERENCES StudentProfile(student_id)
);

CREATE TABLE GradeItem (
    grade_item_id INT IDENTITY(1, 1) PRIMARY KEY,
    section_id INT NOT NULL,
    title NVARCHAR(200) NOT NULL,
    max_points DECIMAL(6, 2) NOT NULL,
    weight_pct DECIMAL(5, 2),
    source_type NVARCHAR(20) NOT NULL,
    source_id INT,
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id)
);

CREATE TABLE Grade (
    grade_id INT IDENTITY(1, 1) PRIMARY KEY,
    grade_item_id INT NOT NULL,
    student_id INT NOT NULL,
    points_earned DECIMAL(6, 2) NOT NULL,
    graded_at DATETIME2(0),
    grader_instructor_id INT,
    CONSTRAINT UQ_grade_item_id_student_id UNIQUE (grade_item_id, student_id),
    FOREIGN KEY (grade_item_id) REFERENCES GradeItem(grade_item_id),
    FOREIGN KEY (student_id) REFERENCES StudentProfile(student_id),
    FOREIGN KEY (grader_instructor_id) REFERENCES InstructorProfile(instructor_id)
);

-- Add Constraints

ALTER TABLE Person 
ADD CONSTRAINT CHK_email 
    CHECK (email LIKE '%@%.%');

ALTER TABLE StudentProfile
ADD CONSTRAINT CHK_cohort_year
    CHECK (cohort_year BETWEEN 1900 AND YEAR(GETDATE()) + 5);

ALTER TABLE ClassMeeting
ADD CONSTRAINT CHK_day_of_week
    CHECK (day_of_week BETWEEN 1 AND 7),
CONSTRAINT CHK_start_and_end_time
    CHECK (end_time > start_time);

ALTER TABLE GradeItem
ADD CONSTRAINT CHK_weight_pct
    CHECK (weight_pct IS NULL OR weight_pct BETWEEN 0 AND 100);

ALTER TABLE Assignment
ADD CONSTRAINT CHK_max_points
    CHECK (max_points > 0);

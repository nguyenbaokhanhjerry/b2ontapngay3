-- ngay 1
create database edupro;
use edupro;

-- 1. Tạo 4 bảng với các ràng buộc cần thiết.
create table teachers (
    id int auto_increment primary key,
    full_name varchar(100) not null,
    salary decimal(10,2) check (salary >= 0)
);

create table courses (
    id int auto_increment primary key,
    course_name varchar(100) not null,
    teacher_id int,
    credits int check (credits > 0),
    tuition_fee decimal(10,2) check (tuition_fee >= 0),
    foreign key (teacher_id) references teachers(id)
);

create table students (
    id int auto_increment primary key,
    full_name varchar(100) not null,
    date_of_birth date,
    gender tinyint check (gender in (0,1))
);

create table enrollments (
    id int auto_increment primary key,
    student_id int,
    course_id int,
    date date,
    score decimal(4,2),
    foreign key (student_id) references students(id),
    foreign key (course_id) references courses(id)
);

-- 2. Thêm dữ liệu
insert into teachers (full_name, salary)
values
('Nguyen Van A', 1000),
('Tran Thi B', 1200),
('Le Van C', 1500);

insert into courses (course_name, teacher_id, credits, tuition_fee)
values
('IT Python', 1, 3, 500),
('IT SQL', 1, 3, 600),
('Marketing Basics', 2, 2, 400),
('Design UI/UX', 2, 2, 450),
('Business Analysis', 3, 3, 700),
('Soft Skills', null, 2, 300);

insert into students (full_name, date_of_birth, gender)
values
('Student 1', '2000-01-01', 1),
('Student 2', '2000-02-02', 0),
('Student 3', '2000-03-03', 1),
('Student 4', '2000-04-04', 0),
('Student 5', '2000-05-05', 1),
('Student 6', '2000-06-06', 0),
('Student 7', '2000-07-07', 1),
('Student 8', '2000-08-08', 0),
('Student 9', '2000-09-09', 1),
('Student 10', '2000-10-10', 0);

insert into enrollments (student_id, course_id, date, score)
values
(1,1,'2025-01-01',8),
(2,1,'2025-01-02',7),
(3,2,'2025-01-03',9),
(4,2,'2025-01-04',6),
(5,3,'2025-01-05',8.5),
(6,3,'2025-01-06',7.5),
(7,4,'2025-01-07',9),
(8,4,'2025-01-08', null),
(9,5,'2025-01-09', null),
(10,5,'2025-01-10',8),
(1,2,'2025-01-11',7),
(2,3,'2025-01-12',6),
(3,4,'2025-01-13',8),
(4,5,'2025-01-14',7),
(5,1,'2025-01-15',9);

-- 3. Các giảng viên môn 'IT' vừa được duyệt tăng lương cơ bản thêm 10%. Hãy viết lệnh để tăng lương trong hệ thống. 
update teachers
set salary = salary * 1.1
where id in (
    select distinct teacher_id
    from courses
    where course_name like '%IT%'
);

-- ngay 2
-- 1. In ra danh sách tất cả Khóa học kèm theo tên giảng viên dạy khóa đó. Đảm bảo khóa học chưa có giảng viên vẫn phải xuất hiện trong báo cáo. 
select courses.id, courses.course_name, teachers.full_name as teacher_name
from courses
left join teachers on courses.teacher_id = teachers.id;

-- 2. Tìm danh sách sinh viên sinh năm 2005.
select *
from students
where year(students.date_of_birth) = 2005;

-- 3. In ra bảng điểm của riêng môn "Lập trình Web" (Gồm: Tên SV, Mã SV, Điểm thi). Sắp xếp điểm từ cao xuống thấp.
select students.id as student_id, students.full_name, enrollments.score
from enrollments
join students on enrollments.student_id = students.id
join courses on enrollments.course_id = courses.id
where courses.course_name = 'lap trinh web'
order by enrollments.score desc;

-- 4. In ra 1 báo cáo tổng hợp toàn trung tâm gồm: Tên Sinh Viên, Tên Khóa Học, và Tên Giảng Viên phụ trách khóa đó. 
select 
    students.full_name as student_name,
    courses.course_name,
    teachers.full_name as teacher_name
from enrollments
join students on enrollments.student_id = students.id
join courses on enrollments.course_id = courses.id
left join teachers on courses.teacher_id = teachers.id;

-- ngay 3
-- 1. Thống kê xem mỗi giảng viên đang phụ trách bao nhiêu khóa học? (Hiển thị: Tên GV, Số lượng khóa học).
select teachers.full_name, count(courses.id) as total_courses
from teachers
left join courses on teachers.id = courses.teacher_id
group by teachers.id, teachers.full_name;

-- 2. Tính tổng doanh thu của mỗi khóa học mang lại?
select courses.course_name, count(enrollments.id) * courses.tuition_fee as total_revenue
from courses
left join enrollments on courses.id = enrollments.course_id
group by courses.id, courses.course_name, courses.tuition_fee;

-- 3. Tìm những sinh viên đăng ký từ 3 khóa học trở lên trong cùng một kỳ. In ra Tên sinh viên và Số lượng môn học.
select students.full_name, count(enrollments.course_id) as total_courses
from students
join enrollments on students.id = enrollments.student_id
group by students.id, students.full_name
having count(enrollments.course_id) >= 3;

-- 4. Đánh giá chất lượng: Liệt kê các Khóa học có Điểm trung bình của sinh viên < 5.0.
select courses.course_name, avg(enrollments.score) as average_score
from courses
join enrollments on courses.id = enrollments.course_id
where enrollments.score is not null
group by courses.id, courses.course_name
having avg(enrollments.score) < 5.0;
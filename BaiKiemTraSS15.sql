create database StudentManagement;
use StudentManagement;

create table students(
	student_id varchar(5) primary key,
    full_name varchar(50) not null,
    total_debt decimal(10,2) not null default 0
);

create table subjects(
	subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
    credits int check (credits > 0)
);

create table grades(
	student_id varchar(5) not null,
    subject_id varchar(5) not null,
    score decimal(4,2) check(score between 0 and 10),
    foreign key (student_id) references students(student_id),
    foreign key (subject_id) references subjects(subject_id)
);

create table grade_log(
	log_id int primary key auto_increment,
    student_id varchar(5) not null,
    old_score decimal(4,2),
    new_score decimal(4,2),
    change_date datetime default current_timestamp
);

-- Câu 1 (Trigger - 20đ): Nhà trường yêu cầu điểm số (score) nhập vào hệ thống
-- phải luôn hợp lệ (từ 0 đến 10). Hãy viết một Trigger có tên tg_check_score
-- chạy trước khi thêm (BEFORE INSERT) dữ liệu vào bảng grades.
-- Nếu người dùng nhập score <0 thì tự động gán về 0.
-- Nếu người dùng nhập score > 10 thì tự động gán về 10.

delimiter //

create trigger tg_check_score
before insert on grades
for each row
begin

	-- nếu điểm nhỏ hơn 0 thì gán bằng 0
	if new.score < 0 then
		set new.score = 0;
	end if;

	-- nếu điểm lớn hơn 10 thì gán bằng 10
	if new.score > 10 then
		set new.score = 10;
	end if;

end //

delimiter ;


-- câu 2:
-- Them sinh vien moi vao bang students: student_id = 'SV02', full_name
-- ='Ha Bich Ngoc'.
-- Cập nhật nợ học phi (total_debt) cho sinh viên nay là 5,000,000.
-- Xác nhận (COMMIT) Transaction.

start transaction;

-- thêm sinh viên
insert into students(student_id, full_name)
values('SV02', 'Ha Bich Ngoc');

-- cập nhật nợ học phí
update students
set total_debt = 5000000
where student_id = 'SV02';

commit;

-- câu 3: 
delimiter //

create trigger tg_log_grade_update
after update on grades
for each row
begin

	-- ghi lại lịch sử thay đổi điểm
	insert into grade_log(
		student_id,
        old_score,
        new_score,
        change_date
	)
	values(
		old.student_id,
        old.score,
        new.score,
        now()
	);

end //

delimiter ;


-- câu 4: 
delimiter //

create procedure sp_pay_tuition()
begin

	start transaction;

	-- trừ học phí
	update students
	set total_debt = total_debt - 2000000
	where student_id = 'SV01';

	-- kiểm tra nếu nợ âm thì rollback
	if(
		select total_debt
        from students
        where student_id = 'SV01'
	) < 0 then		

		rollback;

	else

		commit;

	end if;

end //

delimiter ;

-- gọi procedure
call sp_pay_tuition();

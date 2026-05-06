-- Tao database
create database btth;
use btth;

-- Tao bang
create table Patients(
	patient_id varchar(5) primary key,
    full_name varchar(100) not null,
    admission_time timestamp default current_timestamp
);

create table Vitals_Logs(
	log_id int primary key auto_increment,
    patient_id varchar(5) not null,
    foreign key(patient_id) references Patients(patient_id),
    heart_rate int not null check(heart_rate >0),
    blood_pressure varchar(10),
    record_time timestamp default current_timestamp
);

-- Tạo một Composite Index
create index idx_patient_recordTime
on Vitals_Logs(patient_id,record_time desc);

-- Xây dựng Dashboard hiển thị
-- 1 Tao 1 bang view luu thoi gian moi nhat
create view Latest_Time_View as(
select patient_id, MAX(record_time) as MaxTime
from Vitals_Logs
group by patient_id);

-- Tao bang dashboard
create view ER_Dashboard_Simple_View as(
	select
		p.full_name,
        -- Neu ko co nhip tim hien thi pending
        -- Dung ifnull ket hop cast de bien so thanh chu
        ifnull(cast(v.heart_rate as char),'Pending') as Heart_rate,
        v.blood_pressure,
        case
			when v.heart_rate > 120 or v.heart_rate <50 then 'CRITICAL'
            else 'STABLE'
            end as Urgency_Level
    from Patients p
    left join Latest_Time_View lt on p.patient_id = lt.patient_id
    left join Vitals_Logs v on p.patient_id = v.patient_id and v.record_time = lt.MaxTime
);

-- B4 
INSERT INTO ER_Dashboard_View (Full_Name, Heart_Rate) 
VALUES ('Bệnh nhân ảo', 80);

-- Co ngan chan hanh vi thay doi du lieu truc tiep tren he thong




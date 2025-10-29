'''Q1. Create a table Student (Stud Id, Stud Name, Year, Regno, Dept, Mark)
(Total Mark Out of 500)
a) Insert 5 Rows
b) Insert a New Student With Studid=S003
c) Add Constraint on Student Table to Check Marks >100
d) Create a Trigger to Ensure that Student Year entered is 2022
The Trigger must insert the details of Rejected Student into Table Student_Rejected
(Studid, Studname)
e) Create a Procedure to ensure that there should not be more than two students of same
Regno.
'''

create table Student(studid varchar(10),studname varchar(20),year number,regno varchar(6),dept varchar(10),mark number);

INSERT INTO Student VALUES ('S001', 'Anu',   2022, 'R101', 'CSE', 450);
INSERT INTO Student VALUES ('S002', 'Binu',  2022, 'R102', 'ECE', 398);
INSERT INTO Student VALUES ('S003', 'Chinu', 2023, 'R103', 'EEE', 412);
INSERT INTO Student VALUES ('S004', 'Dinu',  2022, 'R104', 'MECH', 367);
INSERT INTO Student VALUES ('S005', 'Rinu',  2022, 'R101', 'CSE', 472);

alter table Student add constraint chkmark check (mark>100);

create table student_rejected(studid varchar(10),studname varchar(20));

create or replace trigger t 
before insert on Student
for each row
begin
if :new.year!=2022
then
    insert into student_rejected values(:new.studid,:new.studname);
    raise_application_error(-20001,'Only students from 2022 allowed');
end if;
end;
/

create or replace procedure proc(regno in varchar2,dupli out number)
/*select count(*) into dupli from student where student.regno = regno; can be useed in place of cursor*/
as cursor c1 is select regno from student;
coun number:=0;
begin
for r in c1
loop
if r.regno=regno
then
coun:=coun+1;
end if;
end loop;
if coun>=2
then 
dupli:=1;
else
dupli:=0;
end if;
end;
/

set serveroutput on;
DECLARE
  id    VARCHAR2(5) := 'S006';
  name  VARCHAR2(20) := 'Vinu';
  year  NUMBER := 2022;
  regno VARCHAR2(5) := 'R101';
  dept  VARCHAR2(10) := 'CSE';
  mark  NUMBER := 430;
  dupli NUMBER;
BEGIN
proc(regno,dupli);
if dupli=1
then
dbms_output.put_line('error');
else
insert into student values(id,name,year,regno,dept,mark);
dbms_output.put_line('Successfully inserted');
end if;
end;
/


-- Database: HotelManagmentSystem

-- DROP DATABASE IF EXISTS "HotelManagmentSystem";
/*
CREATE DATABASE "HotelManagmentSystem"
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'Italian_Italy.1252'
    LC_CTYPE = 'Italian_Italy.1252'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1
    IS_TEMPLATE = False;
*/
	
CREATE TABLE Society(
    fc INT PRIMARY KEY,
	name varchar(30) not NULL,
    socCap NUMERIC(15,3) NOT NULL,
	CHECK (socCap >= 0)
);
CREATE TABLE Hotel(
    name VARCHAR(30),
    society INT,
    type VARCHAR(20) NOT NULL,
    FOREIGN KEY (society) REFERENCES Society(fc) ON DELETE CASCADE ON UPDATE RESTRICT DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (name, society)
);

CREATE TABLE Location(
    state VARCHAR(30),
    city VARCHAR(30),
    street VARCHAR(30),
    PRIMARY KEY (state,city,street)
);

CREATE TABLE Settle(
    hotelName VARCHAR(30),
    society INT,
    state VARCHAR(30) NOT NULL,
    city VARCHAR(30) NOT NULL,
    street VARCHAR(30) NOT NULL,
    FOREIGN KEY (hotelName,society) REFERENCES Hotel(name,society) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    FOREIGN KEY (state, city, street) REFERENCES Location(state,city,street) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (hotelName, society)
);
ALTER TABLE HOTEL ADD CONSTRAINT 
fk_Hotel_Settle FOREIGN KEY (name, society) REFERENCES Settle(hotelName,society) ON DELETE CASCADE ON UPDATE RESTRICT  DEFERRABLE INITIALLY deferred;

CREATE TABLE Resides(
    FcPerson INT PRIMARY KEY,
    state VARCHAR(30) NOT NULL,
    city VARCHAR(30) NOT NULL,
    street VARCHAR(30) NOT NULL,
    FOREIGN KEY (state, city, street) REFERENCES Location(state, city, street) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE Person(
    fc INT PRIMARY KEY,
    name VARCHAR(30) NOT NULL,
    surname VARCHAR(30) NOT NULL,
    email VARCHAR(255) NOT NULL,
    FOREIGN KEY (fc) REFERENCES Resides(fcPerson) ON DELETE CASCADE ON UPDATE CASCADE  DEFERRABLE INITIALLY DEFERRED
);

ALTER TABLE RESIDES ADD CONSTRAINT
	fk_Resides_Person FOREIGN KEY (FcPerson) REFERENCES Person(fc) ON DELETE CASCADE ON UPDATE CASCADE  DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE Administrator(
    fcPerson INT PRIMARY KEY,
    salary NUMERIC(15,3) NOT NULL,
    shares DECIMAL NOT NULL,
    fcSociety INT NOT NULL,
    FOREIGN KEY (fcPerson) REFERENCES Person(fc) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    FOREIGN KEY (fcSociety) REFERENCES Society(fc) ON DELETE CASCADE ON UPDATE RESTRICT DEFERRABLE INITIALLY DEFERRED,
	CHECK (salary >= 0 AND shares >= 0)
);

CREATE TABLE Guest(
    fcPerson INT PRIMARY KEY,
    FOREIGN KEY (fcPerson) REFERENCES Person(fc) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE Department(
    name VARCHAR(30),
    hotelName VARCHAR(30),
    society INT,
    fcDirector INT NOT NULL,
	description VARCHAR(100), --Notice that this attribute can be NULL
    FOREIGN KEY (hotelName, society) REFERENCES Hotel(name, society) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (name, hotelName, society)
);

CREATE TABLE Employee(
    fcPerson INT PRIMARY KEY,
    salary NUMERIC(15,3) NOT NULL,
    departmentName VARCHAR(30) NOT NULL,
    hotelName VARCHAR(30) NOT NULL,
    society INT NOT NULL,
    FOREIGN KEY (fcPerson) REFERENCES Person(fc) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED, 
    FOREIGN KEY (departmentName, hotelName, society) REFERENCES Department(name, hotelName, society) ON DELETE CASCADE ON UPDATE CASCADE  DEFERRABLE INITIALLY DEFERRED,
	CHECK (salary >= 0)
);

ALTER TABLE DEPARTMENT ADD CONSTRAINT
fk_department_employee FOREIGN KEY (fcDirector) REFERENCES Employee(fcPerson) ON DELETE CASCADE ON UPDATE CASCADE  DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE Typology(
    type VARCHAR(30) PRIMARY KEY,
    description VARCHAR(255) NOT NULL,
    maxCapacity SMALLINT NOT NULL,
	CHECK (maxCapacity >= 1)
);

CREATE TABLE Room(
    number SMALLINT,
    nameHotel VARCHAR(30),
    societyHotel int,
    petFriendly BOOL NOT NULL,
    typology VARCHAR(30) NOT NULL,
    FOREIGN KEY (nameHotel, societyHotel) REFERENCES Hotel(name, society) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    FOREIGN KEY (typology) REFERENCES Typology(type) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (number, nameHotel, societyHotel)
);

CREATE TABLE Booking(
    bookNr SERIAL PRIMARY KEY, --serial makes so that postgresql applies AUTO_INCREMENT
    checkIn TIMESTAMP NOT NULL,
    checkOut TIMESTAMP NOT NULL,
    totalAmount NUMERIC(9,3) NOT NULL,
    nrGuest SMALLINT NOT NULL,
    fcGuest INT NOT NULL,
    roomNr SMALLINT NOT NULL,
    nameHotel VARCHAR(30) NOT NULL,
    societyHotel INT NOT NULL,
    FOREIGN KEY (fcGuest) REFERENCES Guest(fcPerson) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    FOREIGN KEY (roomNr, nameHotel, societyHotel) REFERENCES Room(number, nameHotel, societyHotel) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    CHECK (checkIn < checkOut)
);

CREATE TABLE Task(
    name VARCHAR(30),
    departmentName VARCHAR(30),
    hotelName VARCHAR(30),
    society INT,
    description VARCHAR(255) NOT NULL,
    timeNeeded INTERVAL NOT NULL,
    FOREIGN KEY (departmentName, hotelName, society) REFERENCES Department(name, hotelName, society) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (name, departmentName, hotelName, society)
);

CREATE TABLE TaskPerformance(
    taskName VARCHAR(30),
    departmentName VARCHAR(30),
    hotelName VARCHAR(30),
    society INT,
    initialTime TIMESTAMP,
    endTime TIMESTAMP NOT NULL,
    fcEmployee INT NOT NULL,
    FOREIGN KEY (taskName, departmentName, hotelName, society) REFERENCES Task(name, departmentName, hotelName, society) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    FOREIGN KEY (fcEmployee) REFERENCES Employee(fcPerson) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (taskName, departmentName, hotelName, society, initialTime),
    CHECK (initialTime < endTime)
);

CREATE TABLE InternalService(
    name VARCHAR(30),
    hotelName VARCHAR(30),
    society INT,
    description VARCHAR(255) NOT NULL,
    availability BOOL NOT NULL,
    FOREIGN KEY (hotelName, society) REFERENCES Hotel(name, society) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (name, hotelName, society)
);

CREATE TABLE Manages(
    nameService VARCHAR(30),
    hotelName VARCHAR(30),
    societyHotel INT,
    societyExternalServ INT NOT NULL,
    --FOREIGN KEY (nameExternalServ, hotelName, societyHotel) REFERENCES ExternalService(nameExternalServ, hotelName, society) ON DELETE CASCADE ON UPDATE CASCADE  DEFERRABLE INITIALLY DEFERRED,
    FOREIGN KEY (societyExternalServ) REFERENCES Society(fc) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (nameService, hotelName, societyHotel)
);

CREATE TABLE ExternalService(
    name VARCHAR(30),
    hotelName VARCHAR(30),
    society INT,
    description VARCHAR(100) NOT NULL,
    availability BOOL NOT NULL,
    additionalPrice NUMERIC(9) NOT NULL,
    FOREIGN KEY (hotelName, society) REFERENCES Hotel(name, society) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    FOREIGN KEY (name, hotelName, society) REFERENCES Manages(nameService, hotelName, societyHotel) ON DELETE CASCADE ON UPDATE CASCADE  DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (name, hotelName, society),
	CHECK (additionalPrice >= 0)
);
ALTER TABLE MANAGES ADD CONSTRAINT
fk_manages_extService FOREIGN KEY (nameService, hotelName, societyHotel) REFERENCES ExternalService(name, hotelName, society) ON DELETE CASCADE ON UPDATE CASCADE  DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE Price(
    roomNumber SMALLINT,
    nameHotel VARCHAR(30),
    societyHotel int,
    seasonName VARCHAR(30),
    startPeriod TIMESTAMP NOT NULL,
    endPeriod TIMESTAMP NOT NULL,
    price NUMERIC(9) NOT NULL,
    FOREIGN KEY (roomNumber, nameHotel, societyHotel) REFERENCES Room(number, nameHotel, societyHotel) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (roomNumber, nameHotel, societyHotel, seasonName),
	CHECK (price >= 0)
);

CREATE TABLE RHasRS(
    number SMALLINT,
    nameHotel VARCHAR(30),
    societyHotel int,
    service VARCHAR(30),
    FOREIGN KEY (number, nameHotel, societyHotel) REFERENCES Room(number, nameHotel, societyHotel) ON DELETE CASCADE ON UPDATE CASCADE DEFERRABLE INITIALLY DEFERRED,
    PRIMARY KEY (number, nameHotel, societyHotel, service)
);

-- External constraint: If the tuple (employee, salary) is in Employee and the tuple (employee, department) is in Works then for the tuple (employee2, department) in direct and (employee2, salary2) is in employee then salary<salary2
CREATE OR REPLACE FUNCTION insertEmployee() 
RETURNS TRIGGER AS $$
DECLARE r record;
BEGIN    
    SELECT d.fcDirector, e.salary into r 
	FROM Department d,Employee e 
	WHERE d.fcDirector = e.fcPerson AND d.name = NEW.departmentName AND d.hotelName=NEW.hotelName AND d.society=NEW.society;
	
	IF NOT (found) then 
		return new; 
	else
		if NEW.salary <= r.salary THEN
			return new; 
		else 
			raise 'Insert/Update employee: salary employee > salary director';
		return null;
		END IF;
	END IF;
END;
$$ LANGUAGE PLPGSQL;
CREATE TRIGGER trigInsertEmployee BEFORE INSERT OR UPDATE ON Employee FOR EACH ROW EXECUTE PROCEDURE insertEmployee();

-- External constraint: If the tuple (bookNr,checkIn,checkOut) is to be inserted or updated in the database and the tuple (bookNr2, checkIn2, checkOut2) is in Booking, then it must either be that checkOut < checkIn2 OR checkIn > checkOut2
CREATE OR REPLACE FUNCTION insertNewBooking() 
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS(
		SELECT bookNr FROM Booking b WHERE (NEW.checkIn <= b.checkOut AND NEW.checkIn >= b.checkIn) OR (NEW.checkOut >= b.checkIn AND NEW.checkOut <= b.checkOut) AND NEW.roomNr = b.roomNr AND NEW.nameHotel = b.nameHotel AND NEW.societyHotel = b.societyHotel
	) THEN
       	return new;
		else return null;
	END IF;
    RETURN NULL;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER trigInsertBooking BEFORE INSERT OR UPDATE ON Booking FOR EACH ROW EXECUTE PROCEDURE insertNewBooking();

-- Trigger for ensuring that salary of administrator and employee is coherent
CREATE OR REPLACE FUNCTION triggerCheckSalaryAdmin()
RETURNS TRIGGER AS $$
DECLARE r RECORD;
BEGIN
	SELECT fcPerson, salary into r from Employee where fcPerson=new.fcPerson;
	if(found) THEN 
		IF r.fcPerson=new.fcPerson and r.salary=new.salary THEN
			RETURN NEW;
		ELSE 
			RAISE 'Insert administrator: salary of employee and administrator not coherent %', NEW.fcPerson;
			RETURN NULL;
		END IF;
	ELSE return NEW;
	END IF;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER TrCheckSalaryAdmin 
BEFORE INSERT OR UPDATE ON Administrator
FOR EACH ROW EXECUTE PROCEDURE triggerCheckSalaryAdmin();

-- Trigger for ensuring that salary of administrator and employee is coherent
CREATE OR REPLACE FUNCTION triggerCheckSalaryEmployee()
RETURNS TRIGGER AS $$
DECLARE r RECORD;
BEGIN
	SELECT fcPerson, salary into r from administrator where fcPerson=new.fcPerson;
	if(found) THEN 
		IF r.fcPerson=new.fcPerson and r.salary=new.salary THEN
			RETURN NEW;
		ELSE 
			RAISE 'Insert employee: salary of employee and administrator not coherent %', NEW.fcPerson;
			RETURN NULL;
		END IF;
	ELSE return NEW;
	END IF;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER TrCheckSalaryEmployee 
BEFORE INSERT OR UPDATE ON Employee
FOR EACH ROW EXECUTE PROCEDURE triggerCheckSalaryEmployee();

--Trigger for ensuring that director of a department works also in that department
CREATE OR REPLACE FUNCTION checkDirectorWorksDepartment()
RETURNS TRIGGER AS $$
DECLARE r RECORD; 
BEGIN
	SELECT fcPerson, salary, departmentName, hotelName, society into r
	FROM employee 
	where fcPerson=new.fcDirector;
	if(found) THEN
		if r.departmentName=new.name and r.hotelName=new.hotelName and r.society=new.society THEN
			return new;
		else raise 'Director % works not in Department %',new.fcDirector,new.name;
		end if;
	end if;
	return null;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER trCheckDirectorWorksDepartment 
before insert or update on department
for each row execute function checkDirectorWorksDepartment();


-- Trigger for ensuring that the task of a department executed by an employee who works in that department
CREATE OR REPLACE FUNCTION checkTaskPerformanceEmployee()
RETURNS TRIGGER AS $$
DECLARE r RECORD;
BEGIN 
	SELECT fcPerson, departmentName, hotelName, society into r
	from employee 
	where fcPerson=new.fcEmployee;
	if (found) THEN
		IF r.departmentName=new.departmentName and r.hotelName=new.hotelName and r.society=new.society then
			return new;
		else raise 'Task performance executed by an employee who does not work in department';
		end if;
		return null;
	end if;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER trCheckTaskPerformanceEmployee before insert or update
on taskPerformance
for each row execute function checkTaskPerformanceEmployee();

-- Trigger for ensuring disjointness between externalService and internalService relations
CREATE OR REPLACE FUNCTION ServiceDisjointness() RETURNS TRIGGER AS $$
DECLARE r RECORD;
BEGIN
	SELECT I.name INTO r FROM InternalService I, ExternalService E
	WHERE NEW.name = I.name AND NEW.hotelName=I.hotelName AND NEW.society=I.society AND
	I.name = E.name AND I.hotelName=E.hotelName AND I.society=E.society;
	IF (found) THEN RAISE 'InternalService and ExternalService contain both %', NEW.name;
	ELSE RETURN NEW;
	END IF;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER TrInternalServiceDisjontWithExternalService
AFTER INSERT OR UPDATE ON InternalService DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION ServiceDisjointness();


CREATE CONSTRAINT TRIGGER TrExternalServiceDisjontWithInternalService
AFTER INSERT OR UPDATE ON ExternalService DEFERRABLE INITIALLY DEFERRED 
FOR EACH ROW EXECUTE FUNCTION ServiceDisjointness();


-- Trigger in order to ensure inclusion constraint between hotel and department
CREATE OR REPLACE FUNCTION HotelDepartmentForInclusion() RETURNS TRIGGER AS $$
DECLARE r RECORD;
BEGIN
	SELECT D.hotelName,D.society INTO r FROM Department D 
	WHERE D.hotelName = NEW.name AND D.society=NEW.society;
	IF (NOT found) THEN RAISE '% % is not in Department', NEW.name,NEW.society;
	ELSE RETURN NEW;
	END IF;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER TrHotelDepartmentForInclusion
AFTER INSERT OR UPDATE ON Hotel DEFERRABLE INITIALLY DEFERRED  
FOR EACH ROW EXECUTE FUNCTION HotelDepartmentForInclusion();

CREATE OR REPLACE FUNCTION HotelDepartmentForMinCardinality() RETURNS TRIGGER AS $$
declare countItem int;
BEGIN
SELECT count (*) into countItem from department where hotelName=OLD.hotelName and society=OLD.society;
IF (countItem<=1) THEN RAISE 'Minimum cardinality constraint departmentHotel not satisfied';
ELSE RETURN NEW;
END IF;
END;
$$ LANGUAGE plpgsql;

CREATE  TRIGGER TrMinCardinalityHotelDepartment
BEFORE DELETE OR UPDATE ON Department 
FOR EACH ROW EXECUTE FUNCTION HotelDepartmentForMinCardinality();

-- Trigger in order to ensure inclusion constraint between Room and RHasRS
CREATE OR REPLACE FUNCTION RoomRHasRSForInclusion() RETURNS TRIGGER AS $$
DECLARE r RECORD;
BEGIN
	SELECT RHasRS.number,RHasRS.nameHotel, RHasRS.societyHotel INTO r FROM RHasRS  
	WHERE RHasRS.number = NEW.number AND RHasRS.nameHotel=NEW.nameHotel and RHasRS.societyHotel=NEW.societyHotel;
	IF (NOT found) THEN RAISE '% % % is not in RHasRS', NEW.number,NEW.nameHotel,NEW.societyHotel;
	ELSE RETURN NEW;
	END IF;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER TrRoomRHasRSForInclusion
after INSERT OR UPDATE ON Room DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION RoomRHasRSForInclusion();

--Trigger minimum cardinality 1 for relationship Room, RHASRS
CREATE OR REPLACE FUNCTION RoomRHasRSForMinCardinality() RETURNS TRIGGER AS $$
declare countItem int;
BEGIN
SELECT count (*) into countItem
from room join RHasRS on room.number=RHasRS.number and room.nameHotel=RHasRS.nameHotel and room.societyHotel=RHasRS.societyHotel;
IF (countItem<=1) THEN RAISE 'Minimum cardinality constraint 1 relationship Room, RHasRS not satisfied';
ELSE RETURN NEW;
END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER TrRoomRHasRSForMinCardinality
BEFORE DELETE OR UPDATE ON RHasRS
FOR EACH ROW EXECUTE FUNCTION RoomRHasRSForMinCardinality();

--Trigger minimum cardinality 1 for relationship employee, department
CREATE OR REPLACE FUNCTION EmployeeDepartmentMinCardinality() RETURNS TRIGGER AS $$
declare countItem int;
BEGIN
SELECT count (*) into countItem
from department D join Employee E on D.name=E.departmentName and D.hotelName=E.hotelName and D.society=E.society;
IF (countItem<=1) THEN RAISE 'Minimum cardinality constraint 1 relationship Employee, Department not satisfied';
ELSE RETURN NEW;
END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER TrEmployeeDepartmentMinCardinality
BEFORE DELETE OR UPDATE ON Department
FOR EACH ROW EXECUTE FUNCTION EmployeeDepartmentMinCardinality();


-- Trigger in order to ensure inclusion constraint between Society and Administrator
CREATE OR REPLACE FUNCTION SocietyAdministratorForInclusion() RETURNS TRIGGER AS $$
DECLARE r RECORD;
BEGIN
	SELECT * INTO r FROM Administrator A
	WHERE fcSociety = NEW.fc;
	IF (NOT found) THEN RAISE '% is not in Administrator', NEW.fc;
	ELSE RETURN NEW;
	END IF;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER TrSocietyAdministratorForInclusion
after INSERT OR UPDATE ON Society DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION SocietyAdministratorForInclusion();

-- Trigger in order to ensure inclusion constraint between Room and Price
CREATE OR REPLACE FUNCTION RoomPriceForInclusion() RETURNS TRIGGER AS $$
DECLARE r RECORD;
BEGIN
	SELECT * INTO r FROM Price P
	WHERE p.roomNumber = NEW.number AND p.nameHotel=NEW.nameHotel and p.societyHotel=NEW.societyHotel;
	IF (NOT found) THEN RAISE '% is not in Price', NEW.number;
	ELSE RETURN NEW;
	END IF;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER TrRoomPriceForInclusion
after INSERT OR UPDATE ON Room DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION RoomPriceForInclusion();

-- Populate the database with mock data
begin  transaction;
	insert into Society values(1,'Florida s.n.c.',100000);
	insert into Society values(2,'Hotel soc s.n.c.',900000);
	insert into Society values(3,'Italy hotels s.n.c.',50000);
	insert into location values('Italy','Bolzano','Pz. Magnago, 1');
	insert into location values('Italy','Trento','via Belenzani, 11');
	insert into location values('Italy','Merano','Via Roma, 1');
	insert into location values('Italy','Merano','Via Bolzano, 22');
	insert into location values('Italy','Bressanone','Via Milano, 2');

	insert into Person values(1,'Mario','Rossi','m.rossi@yahoo.com');
	insert into Person values(2,'Antonio','Rossi','ant.rossi@yahoo.com');
	insert into Person values(3,'Saverio','Rossi','s.rossi@yahoo.com');
	insert into Person values(4,'Paolo','Rossi','p.rossi@yahoo.com');
	insert into Person values(5,'Nicola','Rossi','n.rossi@yahoo.com');
	insert into Person values(6,'Luca','Rossi','l.rossi@yahoo.com');
	insert into Person values(7,'Gianfranco','Neri','l.rossi@yahoo.com');
	insert into Person values(8,'Gianmario','Neri','l.rossi@yahoo.com');
	insert into Administrator values (6, 10000,90,1);
	insert into Administrator values(7,10000,80,2);
	insert into Administrator values (8, 10000,90,3);

	insert into resides values(1,'Italy','Bolzano','Pz. Magnago, 1');
	insert into resides values(2,'Italy','Trento','via Belenzani, 11');
	insert into resides values(3,'Italy','Trento','via Belenzani, 11');
	insert into resides values(4,'Italy','Trento','via Belenzani, 11');
	insert into resides values(5,'Italy','Bressanone','Via Milano, 2');
	insert into resides values(6,'Italy','Bressanone','Via Milano, 2');
	insert into resides values(7,'Italy','Bressanone','Via Milano, 2');
	insert into resides values(8,'Italy','Bressanone','Via Milano, 2');
end transaction;
begin transaction;
	insert into Employee values (1, 100000,'Cucina','Edelweiss',1);
	insert into Employee values (2, 10000,'Reception','Edelweiss',1);
	insert into Employee values (3, 10000,'Reception','Premiere',2);
	insert into Employee values (4, 10000,'Reception','Corso',2);
	insert into Employee values (5, 10000,'Reception','Palace',1);
	insert into Employee values (6, 10000,'Reception','Edelweiss',1);


	insert into department values('Cucina','Edelweiss',1,1);
	insert into department values('Reception','Edelweiss',1,2);
	insert into department values('Reception','Premiere',2,3);
	insert into department values('Reception','Corso',2,4);
	insert into department values('Reception','Palace',1,5);

	insert into settle values ('Edelweiss',1,'Italy','Bolzano','Pz. Magnago, 1');
	insert into settle values ('Palace',1,'Italy','Trento','via Belenzani, 11');
	insert into settle values ('Premiere',2,'Italy','Merano','Via Roma, 1');
	insert into settle values ('Corso',2,'Italy','Trento','via Belenzani, 11');

	insert into hotel values ('Edelweiss',1,'4 Star');
	insert into hotel values ('Palace',1,'4 Star');
	insert into hotel values ('Premiere',2,'3 Star');
	insert into hotel values ('Corso',2,'5 Star');

end transaction;
begin transaction;
	insert into room values(1,'Edelweiss',1,true,'double');
	insert into room values(2,'Edelweiss',1,true,'triple');
	insert into room values(3,'Edelweiss',1,true,'quadruple');
	insert into room values(4,'Edelweiss',1,true,'quadruple');
	insert into RHasRS values(4,'Edelweiss',1,'TV');
	insert into room values(1,'Palace',1,true,'double');
	insert into room values(2,'Palace',1,true,'triple');
	insert into room values(3,'Palace',1,true,'quadruple');
	insert into room values(1,'Premiere',2,true,'double');
	insert into room values(2,'Premiere',2,true,'triple');
	insert into room values(3,'Premiere',2,true,'quadruple');
	insert into room values(1,'Corso',2,true,'double');
	insert into room values(2,'Corso',2,true,'triple');
	insert into room values(3,'Corso',2,true,'single');
	insert into typology values ('double', 'Double room',2);
	insert into typology values ('triple', 'Triple room',3);
	insert into typology values ('single', 'Single room',1);
	insert into typology values ('quadruple', 'Quadruple room',4);
	insert into RHasRS values(1,'Edelweiss',1,'TV');
	insert into RHasRS values(1,'Edelweiss',1,'Wifi');
	insert into RHasRS values(2,'Edelweiss',1,'TV');
	insert into RHasRS values(3,'Edelweiss',1,'TV');
	insert into RHasRS values(1,'Palace',1,'TV');
	insert into RHasRS values(2,'Palace',1,'TV');
	insert into RHasRS values(3,'Palace',1,'TV');
	insert into RHasRS values(1,'Premiere',2,'TV');
	insert into RHasRS values(2,'Premiere',2,'TV');
	insert into RHasRS values(3,'Premiere',2,'TV');
	insert into RHasRS values(1,'Corso',2,'TV');
	insert into RHasRS values(2,'Corso',2,'TV');
	insert into RHasRS values(3,'Corso',2,'TV');
	insert into RHasRS values(3,'Corso',2,'Frigo-bar');
	insert into price values(1,'Edelweiss',1,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',50);
	insert into price values(2,'Edelweiss',1,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',50);
	insert into price values(3,'Edelweiss',1,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',40);
	insert into price values(1,'Palace',1,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',50);
	insert into price values(2,'Palace',1,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',90);
	insert into price values(3,'Palace',1,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',150);
	insert into price values (1,'Palace',1,'High season','2023-01-01 00:00:00','2023-05-01 00:00:00',70);
	insert into price values(1,'Premiere',2,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',50);
	insert into price values(2,'Premiere',2,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',60);
	insert into price values(3,'Premiere',2,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',55);
	insert into price values(1,'Corso',2,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',70);
	insert into price values(2,'Corso',2,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',150);
	insert into price values(3,'Corso',2,'Low season','2023-01-01 00:00:00','2023-05-01 00:00:00',150);
	insert into price values(4,'Edelweiss',1,'Mid season','2023-01-01 00:00:00','2023-05-01 00:00:00',150);
end transaction;

begin ;
	insert into internalService values ('Swimming pool','Edelweiss',1,'Renovated swimming pool of 16m^2',true);
	insert into internalService values ('Swimming pool','Palace',1,'Renovated swimming pool of 20m^2',true);
	insert into externalService values ('Tennis pitch','Palace',1,'With instructor',true,20);
	insert into manages values ('Tennis pitch','Palace',1,2);
end;
begin;
insert into task values('Send email','Reception','Edelweiss',1,'Send notification to guest 1','10 minutes');
insert into taskPerformance values('Send email','Reception','Edelweiss',1,'2023-01-01 10:00:00','2023-01-01 10:50:00',2);
end;
insert into guest VALUES(1);





--Queries
--1. Show the current available internal services offered by an hotel with the name describing the service and the description
SELECT name, description ,availability
FROM InternalService
WHERE hotelName='Edelweiss' and society=1 and availability=true;

--2. Show the current available external services offered by an hotel with the name describing the service, the additional required price and the description
SELECT name, description, additionalPrice
FROM externalService
WHERE hotelName='Palace' and society=1 and availability=true;


--3. Show the typology of room available within an hotel,
-- and for each typology show how many room the hotel offers, with its name,
-- description and the the maximal number of guests that the room of a typology can lodge
select T.type, T.description, T.maxCapacity, RT.numRoomAvailable
from (select typology, count(*) as numRoomAvailable
	  from Room
	  where nameHotel = 'Edelweiss' and societyHotel=1
	  group by typology) as RT
join Typology T on RT.typology=T.type;


--4. We are interested in detailed information about a specific room of which we know the number.
--In particular, we want to know which services the room offers.
select service
from RHasRS
where number = 1 and nameHotel='Edelweiss' and societyHotel=1;

--5 We are interested in detailed information about a specific room of which we know the number. We want to know the prices of the room according to the different periods.
select seasonName, startPeriod, endPeriod, price
from price
where roomNumber = 1 and nameHotel='Palace' and societyHotel=1;

--6. We are interested in the rooms available for the booking of a given period, with a description of the typology and its relative price
select AR.number, type, description, maxCapacity,seasonName, price
                    from (
						select number,nameHotel,societyHotel, typology
                            from room
                            where number not in (select roomNr
                                                 from booking
                                                 where checkIn>='2023-01-01' and checkout<='2023-01-10' and nameHotel='Edelweiss' and societyHotel=1)
                            and nameHotel='Edelweiss' and societyHotel=1) AR
                            join Typology T on AR.typology=T.type
                            join price P on AR.number=P.roomNumber and AR.nameHotel=P.nameHotel and AR.societyHotel=P.societyHotel
                            and P.startPeriod<='2023-01-01' and P.endPeriod >='2023-01-10';


--7. We are interested in the various tasks handled by a department of an hotel, and for each task we are interested in its description of the activity done with the time needed.
select * from Task where departmentName = 'Reception' and hotelName = 'Edelweiss' and society = 1;

--8. Given a hotel, we are interested in the number of employees that work in each department, the average salary and the director.
select COUNT(e.fcPerson) as numberOfEmployees, AVG(e.salary), d.fcDirector
from Department d, Employee e
where d.name = e.departmentName AND d.hotelName = e.hotelName AND d.society = e.society AND
d.hotelName = 'Palace' and e.society = 1
GROUP BY (d.Name, d.fcDirector);

--9. We are interested in the task performed by an employee
select taskName FROM TaskPerformance WHERE fcEmployee = 2;


--10. Insert a booking for a room
insert into Booking(checkIn,checkOut,totalAmount,nrGuest,fcGuest,roomNr,nameHotel,societyHotel) VALUES('2023-02-27 09:00:00-07', '2023-02-28 19:00:00-07', 1530, 4, 1, 2, 'Palace', 1);

--11. Delete a booking
DELETE FROM Booking WHERE bookNr = 1170;

--12. Update price of one arbitrary season of an arbitrary room of an arbitrary hotel
update price SET price = 90 WHERE seasonName = 'High season' AND societyHotel = 1 AND nameHotel = 'Palace';

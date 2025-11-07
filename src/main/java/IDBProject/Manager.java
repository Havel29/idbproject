package IDBProject;

import java.sql.*;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Scanner;

public class Manager {
    static private Connection connection;
    static private final Scanner scanner=new Scanner(System.in);

    private static boolean createConnection(){
        try {
            connection= DriverManager.getConnection("jdbc:postgresql://localhost:5432" +"/"+ConnectionParams.DB+"?user=" + ConnectionParams.USER + "&password=" + ConnectionParams.PASSWORD);
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    public static void menu(){
        if(!createConnection()){
            System.out.println("Connection with DB failed!");
            return;
        }
        int choise;
        do{
            System.out.println("0. Quit");
            System.out.println("1. Show the current available internal services offered by an hotel with the name describing the service and the description");
            System.out.println("2. Show the current available external services offered by an hotel with the name describing the service, the additional required price and the description ");
            System.out.println("3. Show the typology of room available within an hotel,\n" +
                    "\tand for each typology show how many room the hotel offers, with its name, \n" +
                    "\tdescription and the the maximal number of guests that the room of a typology can lodge");
            System.out.println("4. We are interested in detailed information about a specific room of which we know the number");
            System.out.println("5. We are interested in detailed information about a specific room of which we know the number. We want to know the prices of the room according to the different periods.");
            System.out.println("6. We are interested in the rooms available for the booking of a given period, with a description of the typology and its relative price");
            System.out.println("7. We are interested in the various tasks handled by a department of an hotel, and for each task we are interested in its description of the activity done with the time needed.");
            System.out.println("8. Given a hotel, we are interested in the number of employees that work in each department, the average salary and the director.");
            System.out.println("9. We are interested in the task performed by an employee");
            System.out.println("10. Insert a booking for a room");
            System.out.println("11. Delete a booking");
            System.out.println("12. Update price of one arbitrary season of an arbitrary room of an arbitrary hotel");
            choise=scanner.nextInt();
            switch (choise){
                case 1: showInternalService();
                    break;
                case 2: showExternalService();
                    break;
                case 3: showRoomAvailableWithInfo();
                    break;
                case 4: showDetailedInfoRoom();
                    break;
                case 5: showDetailedPriceOfRoom();
                    break;
                case 6: showRoomAvailableForBooking();
                    break;
                case 7: showTaskOfDepartment();
                    break;
                case 8: showHotelEmployeeAndDirector();
                    break;
                case 9: showTaskOfEmplyoee();
                    break;
                case 10: insertBooking();
                    break;
                case 11: deleteBooking();
                    break;
                case 12: updatePrice();
                    break;
            }

        }
        while(choise!=0);
        try {
            connection.close();
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Closure of connection failed!");
        }
    }
    public static void showInternalService(){
        try {
            System.out.println("Insert hotel name");
            String name = scanner.next();
            System.out.println("Insert society fc");
            int fc=scanner.nextInt();
            System.out.println("Availability (true/false)");
            boolean availability=scanner.nextBoolean();
            String query = "SELECT name, description,availability " +
                    "FROM InternalService " +
                    "WHERE hotelName=? and society=? and availability=?";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setString(1, name);
            pstmt.setInt(2, fc);
            pstmt.setBoolean(3, availability);

            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("Service name\tDescription\tAvailability");
                while (rs.next()) {
                    System.out.println(rs.getString("name") + "\t" + rs.getString("description") + "\t" + rs.getBoolean("availability"));
                }
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }
    public static void showExternalService(){
        try {
            System.out.println("Insert hotel name");
            String name = scanner.next();
            System.out.println("Insert society fc");
            int fc=scanner.nextInt();
            System.out.println("Availability (true/false)");
            boolean availability=scanner.nextBoolean();
            String query = "SELECT name, description,additionalPrice, availability " +
                    "FROM ExternalService " +
                    "WHERE hotelName=? and society=? and availability=?";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setString(1, name);
            pstmt.setInt(2, fc);
            pstmt.setBoolean(3, availability);

            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("Service name\tDescription\tAdditional price\tAvailability");
                while (rs.next()) {
                    System.out.println(rs.getString("name") + "\t" +  rs.getString("description") + "\t" +
                            rs.getString("additionalPrice") + "\t"+rs.getBoolean("availability"));
                }
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }
    public static void showRoomAvailableWithInfo(){
        try {
            System.out.println("Insert hotel name");
            String name = scanner.next();
            System.out.println("Insert society fc");
            int fc=scanner.nextInt();
            String query = "select T.type, T.description, T.maxCapacity, RT.numRoomAvailable " +
                    "from (select typology, count(*) as numRoomAvailable " +
                            "from Room " +
                            "where nameHotel=? and societyHotel=? " +
                            "group by typology) as RT " +
                    "join Typology T on RT.typology=T.type ";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setString(1, name);
            pstmt.setInt(2, fc);
            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("Typology\tDescription\tMax capacity\tNr. room available");
                while (rs.next()) {
                    System.out.println(rs.getString("type") + "\t" + rs.getString("description")+ "\t" +
                            rs.getInt("maxCapacity") + "\t"+rs.getInt("numRoomAvailable"));
                }
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }
    public static void showDetailedInfoRoom(){
        try {
            System.out.println("Insert room number");
            int number = scanner.nextInt();
            System.out.println("Insert hotel name");
            String name = scanner.next();
            System.out.println("Insert society fc");
            int fc=scanner.nextInt();
            String query = "select service " +
                    "from RHasRS " +
                    "where number=? and nameHotel=? and societyHotel=?";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setInt(1, number);
            pstmt.setString(2, name);
            pstmt.setInt(3, fc);
            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("Service name");
                while (rs.next())
                    System.out.println(rs.getString("service"));
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }
    public static void showDetailedPriceOfRoom(){
        try {
            System.out.println("Insert room number");
            int number = scanner.nextInt();
            System.out.println("Insert hotel name");
            String name = scanner.next();
            System.out.println("Insert society fc");
            int fc=scanner.nextInt();
            String query = "select seasonName, startPeriod, endPeriod, price " +
                    "from Price " +
                    "where roomNumber=? and nameHotel=? and societyHotel=?";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setInt(1, number);
            pstmt.setString(2, name);
            pstmt.setInt(3, fc);
            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("Season name\tstart period\tEnd period\tPrice");
                while (rs.next())
                    System.out.println(rs.getString("seasonName")+"\t"+
                            rs.getTimestamp("startPeriod")+"\t"+
                            rs.getTimestamp("endPeriod")+"\t"+
                            rs.getDouble("price"));
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }
    public static void showRoomAvailableForBooking(){
        try {
            SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
            System.out.println("Insert check-in date (YYYY-MM-DD)");
            java.sql.Timestamp checkIn = new java.sql.Timestamp(dateFormat.parse(scanner.next()).getTime());
            System.out.println("Insert check-out date (YYYY-MM-DD)");
            java.sql.Timestamp checkOut = new java.sql.Timestamp(dateFormat.parse(scanner.next()).getTime());
            System.out.println("Insert hotel name");
            String name = scanner.next();
            System.out.println("Insert society fc");
            int fc=scanner.nextInt();
            String query ="""
                    select AR.number, type, description, maxCapacity,seasonName, price
                    from (
                            select number,nameHotel,societyHotel, typology
                            from room
                            where number not in (select roomNr
                                                 from booking
                                                 where checkIn>=? and checkout<=? and nameHotel=? and societyHotel=?)
                            and nameHotel=? and societyHotel=?) AR
                            join Typology T on AR.typology=T.type
                            join price P on AR.number=P.roomNumber and AR.nameHotel=P.nameHotel and AR.societyHotel=P.societyHotel
                            and P.startPeriod<=? and P.endPeriod >=?;""";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setTimestamp(1, checkIn);
            pstmt.setTimestamp(2, checkOut);
            pstmt.setString(3,name);
            pstmt.setInt(4, fc);
            pstmt.setString(5,name);
            pstmt.setInt(6, fc);
            pstmt.setTimestamp(7, checkIn);
            pstmt.setTimestamp(8, checkOut);
            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("Number\tType\tDescription\tMax capacity\tSeason Name\tPrice");
                while (rs.next())
                    System.out.println(
                            rs.getInt("number")+"\t"+
                            rs.getString("type")+"\t"+
                            rs.getString("description")+"\t"+
                            rs.getInt("maxCapacity")+"\t"+
                            rs.getString("seasonName")+"\t"+
                            rs.getDouble("price"));
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        } catch (ParseException e) {
            e.printStackTrace();
        }
    }

    public static void showTaskOfDepartment(){
        try {
            System.out.println("Insert department name");
            String name = scanner.next();
            System.out.println("Insert hotel name");
            String hotelName = scanner.next();
            System.out.println("Insert society");
            int society = scanner.nextInt();
            String query ="""
                    select * from Task where departmentName = ? and hotelName = ? and society = ?;""";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setString(1, name);
            pstmt.setString(2, hotelName);
            pstmt.setInt(3, society);
            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("name\tdepartmentName\thotelName\tsociety\tdescription\ttimeneeded");
                while (rs.next())
                    System.out.println(
                            rs.getString("name")+"\t"+
                                    rs.getString("departmentName")+"\t"+
                                    rs.getString("hotelName")+"\t"+
                                    rs.getInt("society")+"\t"+
                                    rs.getString("description")+"\t"+
                                    rs.getTime("timeneeded"));
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }

    public static void showHotelEmployeeAndDirector(){
        try {
            System.out.println("Insert hotel name");
            String name = scanner.next();
            System.out.println("Insert society");
            int society = scanner.nextInt();
            String query ="""
                    select COUNT(e.fcPerson) as numberOfEmployees, AVG(e.salary), d.fcDirector
                                                      from Department d, Employee e
                                                      where d.name = e.departmentName AND d.hotelName = e.hotelName AND d.society = e.society AND
                                                      d.hotelName = ? AND e.society = ?
                                                      GROUP BY (d.Name, d.fcDirector);""";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setString(1, name);
            pstmt.setInt(2, society);
            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("numberofemployees\tavg\tfcDirector");
                while (rs.next())
                    System.out.println(
                            rs.getString("numberofemployees")+"\t"+
                                    rs.getDouble("avg")+"\t"+
                                    rs.getInt("fcDirector"));
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }

    public static void showTaskOfEmplyoee(){
        try {
            System.out.println("Insert employee id");
            int id = scanner.nextInt();
            String query ="""
                    select taskName FROM TaskPerformance WHERE fcEmployee = ?;""";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setInt(1, id);
            ResultSet rs = pstmt.executeQuery();
            if(!rs.isBeforeFirst())
                System.out.println("No data found!\n");
            else {
                System.out.println("taskname");
                while (rs.next())
                    System.out.println(
                            rs.getString("taskname"));
            }
            pstmt.close();
            rs.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }

    public static void insertBooking(){
        try {
            SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
            System.out.println("Insert check-in date (YYYY-MM-DD)");
            java.sql.Timestamp checkIn = new java.sql.Timestamp(dateFormat.parse(scanner.next()).getTime());
            System.out.println("Insert check-out date (YYYY-MM-DD)");
            java.sql.Timestamp checkOut = new java.sql.Timestamp(dateFormat.parse(scanner.next()).getTime());
            System.out.println("Insert total amount of money spent");
            double totalAmount = scanner.nextDouble();
            System.out.println("Insert number of guests");
            int nrGuests = scanner.nextInt();
            System.out.println("Insert guest id");
            int fcGuest = scanner.nextInt();
            System.out.println("Insert room number");
            int roomNr = scanner.nextInt();
            System.out.println("Insert hotel name");
            String name = scanner.next();
            System.out.println("Insert society fc");
            int fc=scanner.nextInt();
            String query ="""
                    insert into Booking(checkIn,checkOut,totalAmount,nrGuest,fcGuest,roomNr,nameHotel,societyHotel) VALUES(?, ?, ?, ?, ?, ?, ?, ?);""";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setTimestamp(1, checkIn);
            pstmt.setTimestamp(2, checkOut);
            pstmt.setDouble(3, totalAmount);
            pstmt.setInt(4, nrGuests);
            pstmt.setInt(5, fcGuest);
            pstmt.setInt(6, roomNr);
            pstmt.setString(7, name);
            pstmt.setInt(8, fc);
            int result = pstmt.executeUpdate();
            if (result > 0) {
                System.out.println("Booking inserted successfully!");
            } else {
                System.out.println("Something went wrong");
            }
            pstmt.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        } catch (ParseException e) {
            throw new RuntimeException(e);
        }
    }

    public static void deleteBooking(){
        try {
            System.out.println("Insert booking number");
            int bookNr = scanner.nextInt();
            String query ="""
                    delete from Booking where bookNr = ?""";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setInt(1, bookNr);
            int result = pstmt.executeUpdate();
            if (result > 0) {
                System.out.println("Booking deleted successfully!");
            } else {
                System.out.println("Something went wrong");
            }
            pstmt.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }

    public static void updatePrice(){
        try {
            System.out.println("Insert hotel name");
            String nameHotel = scanner.next();
            System.out.println("Insert society id");
            int societyHotel = scanner.nextInt();
            System.out.println("Insert season name");
            scanner.nextLine();
            String seasonName = scanner.nextLine();
            System.out.println("Insert new price");
            double price = scanner.nextDouble();
            String query ="""
                    update price SET price = ? WHERE seasonName = ? AND societyHotel = ? AND nameHotel = ?;""";
            PreparedStatement pstmt= connection.prepareStatement(query);
            pstmt.setDouble(1, price);
            pstmt.setString(2, seasonName);
            pstmt.setInt(3, societyHotel);
            pstmt.setString(4, nameHotel);
            int result = pstmt.executeUpdate();
            if (result > 0) {
                System.out.println("Price updated successfully!");
            } else {
                System.out.println("Something went wrong");
            }
            pstmt.close();
        }
        catch (SQLException e){
            e.printStackTrace();
            System.out.println("Something went wrong");
        }
    }




}

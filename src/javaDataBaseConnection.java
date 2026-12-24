import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class javaDataBaseConnection {

	public static void main(String[] args) throws SQLException {
		// TODO Auto-generated method stub
		// 1. Define database server host and MySQL port
		String host = "localhost";
		String port = "3306";

		// 2. Establish connection to the MySQL database
		// Connection URL syntax: "jdbc:mysql://" + host + ":" + port + "/databasename"
		// Here, "/demo" is the database name, followed by MySQL username ("root") and password ("root")
		String dbUser = System.getenv("MYSQL_USER");
		String dbPassword = System.getenv("MYSQL_PASSWORD");
		Connection con = DriverManager.getConnection("jdbc:mysql://" + host + ":" + port + "/demo", dbUser, dbPassword);
		// 3. Create a Statement object to send SQL queries to the database
		Statement s = con.createStatement();

		// 4. Execute the SELECT query and store the returned rows in a ResultSet
		ResultSet rs = s.executeQuery("select * from credentials where scenario ='rewardscard'");

		// -> Error you need to write rs.next() ; first to move from base header
//		System.out.println(rs.getString("username"));
//		System.out.println(rs.getString("password"));
		while(rs.next())
		{
			System.out.println(rs.getString("username"));
			System.out.println(rs.getString("password"));
		}

	}

}

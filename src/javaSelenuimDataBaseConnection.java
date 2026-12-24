
//=========================================================================
//PREREQUISITE IN ECLIPSE:
//Before running this class, add the MySQL Connector JAR file to your project:
//Right-click Project -> Properties -> Java Build Path -> Libraries ->
//Add External JARs... -> Select mysql-connector-java / mysql-connector-j JAR
//=========================================================================

//Standard Java SQL packages required for database connectivity
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

//Selenium WebDriver packages for browser automation
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chromium.ChromiumDriver;
import org.openqa.selenium.firefox.FirefoxDriver;

public class javaSelenuimDataBaseConnection {

	public static void main(String[] args) throws SQLException, ClassNotFoundException {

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

		// 5. Move the cursor from the default header row to the first matching data row
		// (Use while(rs.next()) to iterate through every row returned by the query)
		while (rs.next()) {

			// Launch a new chrome browser instance
			WebDriver driver = new ChromeDriver();

			// Navigate to the target login page
			driver.get("https://rahulshettyacademy.com/locatorspractice");
			driver.findElement(By.id("inputUsername")).sendKeys(rs.getString("username"));
			driver.findElement(By.name("inputPassword")).sendKeys(rs.getString("password"));
			
		}

		// Optional best practice: close database resources after execution
		rs.close();
		s.close();
		con.close();
	}
}
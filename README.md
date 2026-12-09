# JobShare – Job Sharing Platform

JobShare is a Java-based web application that connects employers and job seekers through a simple online platform. Employers can post job opportunities and manage applications, while job seekers can browse available jobs and apply for positions.

This project was developed as an academic project to demonstrate Java programming, web development, and Database Management System (DBMS) concepts.

## Features

### Employer
- Register and log in as an employer.
- Create and manage job postings.
- View applications received for posted jobs.
- Accept or reject job applications.

### Job Seeker
- Register and log in as a job seeker.
- Browse available job opportunities.
- Apply for jobs.
- Track application status.

### Additional Features
- Separate dashboards for employers and job seekers.
- Prevention of duplicate job applications.
- Application status tracking.
- Shift preference-based job recommendations.
- Input validation and access control.
- Application status history tracking.

## Technologies Used

| Technology | Purpose |
|---|---|
| Java | Backend programming |
| JSP | Dynamic web pages |
| HTML | Page structure |
| CSS | Styling |
| JavaScript | Client-side interactions |
| MySQL | Database management |
| JDBC | Database connectivity |
| Maven | Project build management |
| Apache Tomcat 10 | Web application server |
| Git & GitHub | Version control |

## Database

**Database Name:** `jobshare_db`

The project uses MySQL to store and manage application data.

Main tables:
- `users`
- `employer_profiles`
- `job_seeker_profiles`
- `jobs`
- `applications`
- `application_status_history`

The database also uses foreign keys, constraints, and a trigger to maintain application status history.

## Project Structure

```text
JobShare/
│
├── src/
│   └── main/
│       ├── java/
│       │   └── com/jobshare/
│       │       ├── dao/
│       │       ├── model/
│       │       ├── servlet/
│       │       ├── util/
│       │       ├── exception/
│       │       └── service/
│       │
│       ├── resources/
│       │   └── db.properties
│       │
│       └── webapp/
│           ├── css/
│           ├── js/
│           ├── images/
│           └── JSP pages
│
├── pom.xml
└── README.md
```

## How to Run the Project Locally

### Prerequisites
- Java JDK 21
- Apache Maven
- MySQL Server 8.0
- Apache Tomcat 10.1
- MySQL Workbench (optional)

### Steps

1. Clone the repository:

   ```bash
   git clone https://github.com/nithyashree94486-code/JobShare.git
   ```

2. Open the project in VS Code or another Java IDE.

3. Create the MySQL database and import the project database schema.

4. Configure your database connection using the local `db.properties` file.

5. Build the project using Maven:

   ```bash
   mvn clean package
   ```

6. Deploy the generated `JobShare.war` file to the Apache Tomcat `webapps` directory.

7. Start the Tomcat server.

8. Open the application in your browser:

   ```text
   http://localhost:8080/JobShare/
   ```

## Academic Project

**Project Name:** JobShare – Job Sharing Platform

**Project Type:** Java Web Application / DBMS Project

This project demonstrates the practical implementation of Java, JDBC, JSP, MySQL, database relationships, SQL operations, and web application development.

---

**Developed for academic learning and demonstration purposes.**

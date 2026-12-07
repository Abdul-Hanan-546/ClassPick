# ClassPick – Random Student Selector
**ClassPick** is a Flutter-based mobile application designed to help teachers manage classroom records and randomly select students for academic activities. The application provides a simple and efficient way to organize multiple classes, maintain student information, and select students fairly without manual effort.
ClassPick aims to make classroom participation more organized, reduce the time spent on student selection, and provide teachers with a convenient tool for managing student records.

## 🎯 Project Objectives
- Simplify the process of randomly selecting students in classrooms.
- Reduce manual effort and time spent on student selection.
- Provide equal opportunities for students through random selection.
- Allow teachers to manage multiple classes independently.
- Maintain organized student records with names and roll numbers.
- Ensure fair and unbiased student selection.
- Provide a simple, user-friendly, and efficient mobile experience.

## ✨ Features
### 1. Class Management
- Create and manage multiple classes.
- View all available classes.
- Edit existing class names.
- Delete classes when no longer needed.
- Maintain separate student records for each class.
### 2. Student Management
- Add students to individual classes.
- Store student names and roll numbers.
- Edit student information.
- Delete student records.
- View complete student lists.
- Support up to 200 students per class.
- Prevent duplicate roll numbers within the same class.
### 3. Random Student Selection
- Select students randomly from a chosen class.
- Specify the required number of students.
- Use increment and decrement controls to adjust selection quantity.
- Enter the required quantity directly.
- Display the total number of registered students.
- Generate unique student selections without duplication in a single selection.
- Display selected students with their names and roll numbers.
- Generate a fresh random selection whenever requested.
### 4. Student Search
- Search students by name or roll number.
- Quickly verify whether a student exists in a class.
- Find student records without manually browsing the entire list.
### 5. Data Management
- Maintain separate records for different classes.
- Store student information locally.
- Preserve saved data between application sessions.
- Support offline access without requiring an internet connection.
### 6. Input Validation
- Prevent selection when a class has no registered students.
- Ensure the requested selection quantity is valid.
- Prevent selecting more students than the available class size.
- Prevent duplicate roll numbers within the same class.
- Maintain accurate student records.

## ⚙️ How It Works
ClassPick follows a straightforward workflow:
1. Open the application and access the available management options.
2. Create and manage classes.
3. Add students with their names and roll numbers.
4. Select the class from which students are required.
5. Specify the desired number of students.
6. Generate the random selection.
7. View the selected students and their corresponding roll numbers.
The selection process is designed to provide quick, unique, and unbiased results.

## 🎲 Random Selection Algorithm
ClassPick uses Dart's random number generation capabilities to select students.
The Fisher-Yates Shuffle algorithm can be used to randomize the student list efficiently.
The selection logic follows these conditions:
- Every selection is performed from the currently selected class.
- Duplicate students are not allowed within a single selection.
- The number of selected students matches the requested quantity.
- The selection quantity cannot exceed the available number of students.
- Each new selection generates a fresh randomized result.
- No student receives manual preference during the selection process.
  
## 🛠️ Technology Stack
| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Application programming language |
| SQLite | Local database management |
| sqflite | SQLite database integration |
| path | Database file path management |
| UUID | Optional unique identifier generation |

## 🗄️ Database Structure
ClassPick uses a relational database structure to maintain class and student records.
### Classes Table
Stores information about individual classes.
| Field | Description |
|---|---|
| id | Primary key |
| class_name | Name of the class |
### Students Table
Stores student information associated with their respective classes.
| Field | Description |
|---|---|
| id | Primary key |
| class_id | Foreign key referencing the Classes table |
| student_name | Student's full name |
| roll_number | Student's roll number |
The relationship between these tables ensures that student records remain associated with their respective classes.

## 📱 Application Type
- **Platform:** Android
- **Framework:** Flutter
- **Architecture:** Local, offline-based mobile application
- **Database:** SQLite
- **Internet Requirement:** Not required for core functionality

## 🚀 Future Enhancements
The following features are planned for future development:
- Selection history to track previously selected students.
- Temporarily exclude previously selected students.
- Import student records through Excel and CSV files.
- Export student lists into Excel and CSV formats.
- Allow teachers to select previously selected students again.
- Animated random student picker.
- Multiple selection modes, including selection with and without repetition.
- Additional classroom management capabilities.

## 💡 Project Purpose
ClassPick is developed to address a common classroom management challenge: selecting students fairly and efficiently.
Teachers frequently need to select students for oral assessments, classroom questions, academic activities, and other learning tasks. Manual selection can consume valuable classroom time and may unintentionally favor certain students.
ClassPick provides a structured and randomized approach to this process while keeping class and student records organized in one place.

## 👨‍💻 Development
ClassPick is developed using Flutter and Dart, with a focus on simplicity, usability, efficient local data management, and reliable random selection.
The project demonstrates the practical use of mobile application development, database integration, CRUD operations, input validation, and randomization algorithms.
---
**ClassPick – Making Classroom Student Selection Simple, Fair, and Efficient.**

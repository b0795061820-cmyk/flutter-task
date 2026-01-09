import 'dart:core';

// ------------------------------------------------------------
// 1) Abstract Class + Inheritance
// ------------------------------------------------------------
abstract class User {
  final String name;
  final String email;

  User(this.name, this.email);

  // Polymorphism: implemented differently by Student & Professor
  void displayInfo();
}

// ------------------------------------------------------------
// 4) Interface: Schedulable
// ------------------------------------------------------------
abstract class Schedulable {
  void scheduleSession(DateTime dateTime);
}

// ------------------------------------------------------------
// 3) Course Class + Static member
// ------------------------------------------------------------
class Course implements Schedulable {
  final String courseCode;
  final String title;

  Professor? assignedProfessor;
  final List<Student> enrolledStudents = [];

  // Static field to count Course instances
  static int totalCoursesCreated = 0;

  Course(this.courseCode, this.title) {
    totalCoursesCreated++;
  }

  void assignProfessor(Professor prof) {
    assignedProfessor = prof;
    if (!prof.assignedCourses.contains(this)) {
      prof.assignedCourses.add(this);
    }
  }

  void enrollStudent(Student student) {
    // Safe handling: prevent duplicates
    if (!enrolledStudents.contains(student)) {
      enrolledStudents.add(student);
    }
    if (!student.registeredCourses.contains(this)) {
      student.registeredCourses.add(this);
    }
    print("${student.name} enrolled in $courseCode");
  }

  @override
  void scheduleSession(DateTime dateTime) {
    final profName = assignedProfessor?.name ?? "TBA";
    print("Scheduled $courseCode at $dateTime for Prof. $profName");
  }

  @override
  String toString() {
    final profName = assignedProfessor?.name ?? "Not assigned";
    return "$courseCode: $title (Professor: $profName)";
  }
}

// ------------------------------------------------------------
// Student Class (Inheritance + Encapsulation)
// ------------------------------------------------------------
class Student extends User {
  final String studentId;

  // 2) Encapsulation: private GPA field + getter only
  double _gpa = 0.0;
  double get gpa => _gpa;

  // Student includes a list of registered courses
  final List<Course> registeredCourses = [];

  // 2) Encapsulation: hidden grades list/map (private)
  // courseCode -> grade (0..100)
  final Map<String, double> _grades = {};

  Student(String name, String email, this.studentId) : super(name, email);

  // Only expose a safe read-only view (optional)
  Map<String, double> get gradesSnapshot => Map.unmodifiable(_grades);

  // This method is PRIVATE: grades can only be modified via a method (from mixin)
  void _setGrade(String courseCode, double grade) {
    _grades[courseCode] = grade;
    _recalculateGpa4Scale();
  }

  // GPA on 4.0 scale mapping
  double _gradeToPoints(double g) {
    if (g >= 90) return 4.0;
    if (g >= 85) return 3.7;
    if (g >= 80) return 3.3;
    if (g >= 75) return 3.0;
    if (g >= 70) return 2.7;
    if (g >= 65) return 2.3;
    if (g >= 60) return 2.0;
    if (g >= 55) return 1.7;
    if (g >= 50) return 1.0;
    return 0.0;
  }

  void _recalculateGpa4Scale() {
    if (_grades.isEmpty) {
      _gpa = 0.0;
      return;
    }
    final points = _grades.values.map(_gradeToPoints).toList();
    final sum = points.reduce((a, b) => a + b);
    _gpa = sum / points.length;
  }

  // (Optional) percentage average, not GPA. Helpful because sample output shows 95.0
  double get averagePercentage {
    if (_grades.isEmpty) return 0.0;
    final sum = _grades.values.reduce((a, b) => a + b);
    return sum / _grades.length;
  }

  @override
  void displayInfo() {
    print(
        "Student: $name, Email: $email, ID: $studentId, GPA: ${gpa.toStringAsFixed(1)}");
  }
}

// ------------------------------------------------------------
// Professor Class (Inheritance)
// ------------------------------------------------------------
class Professor extends User {
  final String professorId;
  final String specialty;
  final List<Course> assignedCourses = [];

  Professor(String name, String email, this.professorId, this.specialty)
      : super(name, email);

  @override
  void displayInfo() {
    print(
        "Professor: $name, Email: $email, ID: $professorId, Specialty: $specialty");
  }
}

// ------------------------------------------------------------
// 4) Mixin: Evaluatable
// Assign grade + update GPA (safe handling)
// ------------------------------------------------------------
mixin Evaluatable {
  void assignGrade(Student student, Course course, double grade) {
    // Safe handling: grade range
    if (grade < 0 || grade > 100) {
      print("Invalid grade. Must be between 0 and 100.");
      return;
    }

    // Safe handling: must be enrolled in course
    if (!student.registeredCourses.contains(course)) {
      print("${student.name} is not enrolled in ${course.courseCode}.");
      return;
    }

    // Encapsulation: update grade only through student private method
    student._setGrade(course.courseCode, grade);

    print("Grade $grade assigned to ${student.name} for ${course.courseCode}");
  }
}

// ------------------------------------------------------------
// 5) Department Class (Lists + Maps + add/search)
// ------------------------------------------------------------
class Department with Evaluatable {
  final String name;

  // 6) Collections: Lists
  final List<Student> students = [];
  final List<Professor> professors = [];
  final List<Course> courses = [];

  // 6) Collections: Maps for searching
  final Map<String, Student> _studentsById = {};
  final Map<String, Professor> _professorsById = {};
  final Map<String, Course> _coursesByCode = {};

  Department(this.name);

  // Add methods
  void addStudent(Student s) {
    students.add(s);
    _studentsById[s.studentId] = s;
  }

  void addProfessor(Professor p) {
    professors.add(p);
    _professorsById[p.professorId] = p;
  }

  void addCourse(Course c) {
    courses.add(c);
    _coursesByCode[c.courseCode] = c;
  }

  // Search methods
  Student? findStudentById(String id) => _studentsById[id];
  Professor? findProfessorById(String id) => _professorsById[id];
  Course? findCourseByCode(String code) => _coursesByCode[code];

  // Polymorphism: treat Students & Professors as Users
  void printAllUsers() {
    final List<User> allUsers = [...students, ...professors];
    for (final u in allUsers) {
      u.displayInfo();
    }
  }
}

// ------------------------------------------------------------
// 7) Demonstration: main()
// ------------------------------------------------------------
void main() {
  // Create and set up one department
  final csDept = Department("Computer Science");

  // Add at least two professors
  final prof1 = Professor("Dr. Smith", "smith@uni.edu", "P001", "AI");
  final prof2 = Professor("Dr. Jones", "jones@uni.edu", "P002", "Networks");
  csDept.addProfessor(prof1);
  csDept.addProfessor(prof2);

  // Add at least two students
  final alice = Student("Alice", "alice@student.edu", "S001");
  final bob = Student("Bob", "bob@student.edu", "S002");
  csDept.addStudent(alice);
  csDept.addStudent(bob);

  // Add at least two courses
  final cs101 = Course("CS101", "Intro to Programming");
  final cs201 = Course("CS201", "Computer Networks");
  csDept.addCourse(cs101);
  csDept.addCourse(cs201);

  // Assign professors to courses
  cs101.assignProfessor(prof1);
  cs201.assignProfessor(prof2);

  // Enroll students in courses
  cs101.enrollStudent(alice);
  cs101.enrollStudent(bob);
  cs201.enrollStudent(alice);

  // Schedule courses
  cs101.scheduleSession(DateTime(2024, 7, 2, 9, 0));
  cs201.scheduleSession(DateTime(2024, 7, 3, 10, 0));

  // Assign grades to students (mixin Evaluatable)
  csDept.assignGrade(alice, cs101, 95);
  csDept.assignGrade(alice, cs201, 90);

  // Print info for all users (polymorphism)
  print("\n--- Polymorphism: Print all users ---");
  csDept.printAllUsers();

  // Search for a student and a course by ID
  print("\nSearching for student S001:");
  final s = csDept.findStudentById("S001");
  if (s != null) {
    print("Found student: ${s.name}");
  }

  print("\nSearching for course CS201:");
  final c = csDept.findCourseByCode("CS201");
  if (c != null) {
    print(c.toString());
  }

  // Print total courses offered (static member)
  print("\nTotal courses offered: ${Course.totalCoursesCreated}");

  // Show GPA and grades are encapsulated/private
  print("Alice's GPA (4.0 scale): ${alice.gpa.toStringAsFixed(2)}");
  print("Alice's average % (for reference): ${alice.averagePercentage.toStringAsFixed(1)}");

  // NOTE:
  // You cannot access alice._gpa or alice._grades from outside (private).
  // Only getter gpa + gradesSnapshot are accessible.
  print("Alice grades snapshot (read-only): ${alice.gradesSnapshot}");
}

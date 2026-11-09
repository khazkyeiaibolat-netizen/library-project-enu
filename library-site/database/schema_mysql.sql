-- MySQL 8.0 version of the schema, exactly as in the coursework (section 3.2, query 2),
-- plus the app_user table used by the website for logins.
-- NOTE: the website itself runs on SQLite (zero setup). This file is for the report / for
-- running the same design on MySQL; it was not executed against a MySQL server here.
CREATE DATABASE IF NOT EXISTS library_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library_db;

CREATE TABLE branch (
  branch_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  address VARCHAR(255) NOT NULL,
  phone VARCHAR(20)
) ENGINE=InnoDB;

CREATE TABLE book (
  book_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  author VARCHAR(150) NOT NULL,
  genre VARCHAR(50),
  publish_year SMALLINT,
  INDEX idx_book_title (title),
  INDEX idx_book_author (author)
) ENGINE=InnoDB;

CREATE TABLE reader (
  reader_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(150) NOT NULL,
  phone VARCHAR(20),
  INDEX idx_reader_name (full_name)
) ENGINE=InnoDB;

CREATE TABLE inventory (
  inventory_id INT AUTO_INCREMENT PRIMARY KEY,
  book_id INT NOT NULL,
  branch_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 0,
  CONSTRAINT chk_quantity CHECK (quantity >= 0),
  CONSTRAINT uq_book_branch UNIQUE (book_id, branch_id),
  FOREIGN KEY (book_id) REFERENCES book(book_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE loan (
  loan_id INT AUTO_INCREMENT PRIMARY KEY,
  reader_id INT NOT NULL,
  book_id INT NOT NULL,
  branch_id INT NOT NULL,
  loan_date DATE NOT NULL,
  due_date DATE NOT NULL,
  FOREIGN KEY (reader_id) REFERENCES reader(reader_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (book_id) REFERENCES book(book_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE book_return (
  return_id INT AUTO_INCREMENT PRIMARY KEY,
  loan_id INT NOT NULL UNIQUE,
  return_date DATE NOT NULL,
  status VARCHAR(30) NOT NULL,
  FOREIGN KEY (loan_id) REFERENCES loan(loan_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- website accounts (added for the web application)
CREATE TABLE app_user (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  iin CHAR(12) NOT NULL UNIQUE,            -- login name: 12-digit IIN
  username VARCHAR(30) NOT NULL UNIQUE,    -- display label only
  CONSTRAINT chk_iin CHECK (iin REGEXP '^[0-9]{12}$'),
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('reader','branch_staff','librarian','admin') NOT NULL,
  reader_id INT UNIQUE,
  branch_id INT,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_login TIMESTAMP NULL,
  FOREIGN KEY (reader_id) REFERENCES reader(reader_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (branch_id) REFERENCES branch(branch_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

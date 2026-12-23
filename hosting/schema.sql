-- Khedut Hisab MySQL Schema for cPanel

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    createdAt DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS season_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    userId INT NOT NULL,
    year INT NOT NULL,
    season VARCHAR(50) NOT NULL,
    labourName VARCHAR(255) NOT NULL,
    labourBhag DECIMAL(10,2) NOT NULL DEFAULT 0,
    totalBhag DECIMAL(10,2) NOT NULL DEFAULT 0,
    cropType VARCHAR(50) DEFAULT 'general',
    createdAt DATETIME NOT NULL,
    FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS rokad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    seasonRecordId INT NOT NULL,
    date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    note TEXT,
    FOREIGN KEY (seasonRecordId) REFERENCES season_records(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS majoor_upad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    seasonRecordId INT NOT NULL,
    date DATE NOT NULL,
    labourCount DECIMAL(10,2) NOT NULL,
    perDayAmount DECIMAL(10,2) NOT NULL,
    total DECIMAL(10,2) NOT NULL DEFAULT 0,
    isLumpsum TINYINT(1) DEFAULT 0,
    wageType VARCHAR(50) DEFAULT 'daily',
    subLabourName VARCHAR(255) NULL,
    note TEXT,
    FOREIGN KEY (seasonRecordId) REFERENCES season_records(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS anaj_upad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    seasonRecordId INT NOT NULL,
    cropName VARCHAR(255) NOT NULL,
    productionMann DECIMAL(10,2) NOT NULL,
    pricePerMann DECIMAL(10,2) NOT NULL,
    unit VARCHAR(10) DEFAULT 'mann',
    isLabourWithdrawal TINYINT(1) DEFAULT 0,
    isLumpsum TINYINT(1) DEFAULT 0,
    FOREIGN KEY (seasonRecordId) REFERENCES season_records(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS general_kharcha (
    id INT AUTO_INCREMENT PRIMARY KEY,
    seasonRecordId INT NOT NULL,
    date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    category VARCHAR(100) NOT NULL,
    note TEXT,
    FOREIGN KEY (seasonRecordId) REFERENCES season_records(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS product_sales (
    id INT AUTO_INCREMENT PRIMARY KEY,
    seasonRecordId INT NOT NULL,
    saleDate DATE NOT NULL,
    productName VARCHAR(255) NOT NULL,
    quantity DECIMAL(10,2) NOT NULL,
    pricePerMann DECIMAL(10,2) NOT NULL,
    buyerName VARCHAR(255),
    note TEXT,
    unit VARCHAR(10) DEFAULT 'mann',
    isLumpsum TINYINT(1) DEFAULT 0,
    FOREIGN KEY (seasonRecordId) REFERENCES season_records(id) ON DELETE CASCADE
);

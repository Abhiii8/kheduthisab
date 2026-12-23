-- Khedut Hisab Database Schema
-- Optimized for SQLite (SQFlite)

-- Create Database (Optional for SQLite, required for MySQL/PostgreSQL)
-- CREATE DATABASE IF NOT EXISTS kheduthisab;
-- USE kheduthisab;


-- 1. Season Records table (Main)
CREATE TABLE IF NOT EXISTS season_records (
    id INT NOT NULL AUTO_INCREMENT,
    year INTEGER NOT NULL,
    season VARCHAR(50) NOT NULL,
    labourName VARCHAR(255) NOT NULL,
    labourBhag REAL NOT NULL DEFAULT 0,
    totalBhag REAL NOT NULL DEFAULT 0,
    createdAt VARCHAR(50) NOT NULL,
    PRIMARY KEY (id)
);

-- 2. Rokad table (Cash Advances)
CREATE TABLE IF NOT EXISTS rokad (
    id INT NOT NULL AUTO_INCREMENT,
    seasonRecordId INT NOT NULL,
    date VARCHAR(50) NOT NULL,
    amount REAL NOT NULL,
    note TEXT,
    PRIMARY KEY (id),
    FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
);

-- 3. Majoor Upad table (Labour Costs)
CREATE TABLE IF NOT EXISTS majoor_upad (
    id INT NOT NULL AUTO_INCREMENT,
    seasonRecordId INT NOT NULL,
    date VARCHAR(50) NOT NULL,
    labourCount INTEGER NOT NULL,
    perDayAmount REAL NOT NULL,
    total REAL NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
);

-- 4. Anaj Upad table (Crop Production)
CREATE TABLE IF NOT EXISTS anaj_upad (
    id INT NOT NULL AUTO_INCREMENT,
    seasonRecordId INT NOT NULL,
    cropName VARCHAR(255) NOT NULL,
    productionMann REAL NOT NULL,
    pricePerMann REAL NOT NULL,
    totalIncome REAL NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
);

-- 5. General Kharcha table (Expenses)
CREATE TABLE IF NOT EXISTS general_kharcha (
    id INT NOT NULL AUTO_INCREMENT,
    seasonRecordId INT NOT NULL,
    date VARCHAR(50) NOT NULL,
    amount REAL NOT NULL,
    category VARCHAR(100) NOT NULL,
    note TEXT,
    PRIMARY KEY (id),
    FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
);

-- 6. Product Sales table
CREATE TABLE IF NOT EXISTS product_sales (
    id INT NOT NULL AUTO_INCREMENT,
    seasonRecordId INT NOT NULL,
    saleDate VARCHAR(50) NOT NULL,
    productName VARCHAR(255) NOT NULL,
    quantity REAL NOT NULL,
    pricePerMann REAL NOT NULL,
    totalAmount REAL NOT NULL,
    buyerName VARCHAR(255),
    note TEXT,
    PRIMARY KEY (id),
    FOREIGN KEY (seasonRecordId) REFERENCES season_records (id) ON DELETE CASCADE
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_rokad_season ON rokad(seasonRecordId);
CREATE INDEX IF NOT EXISTS idx_majoor_season ON majoor_upad(seasonRecordId);
CREATE INDEX IF NOT EXISTS idx_anaj_season ON anaj_upad(seasonRecordId);
CREATE INDEX IF NOT EXISTS idx_kharcha_season ON general_kharcha(seasonRecordId);
CREATE INDEX IF NOT EXISTS idx_product_sales_season ON product_sales(seasonRecordId);

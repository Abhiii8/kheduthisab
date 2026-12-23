# Khedut Hisab - cPanel Hosting Guide

This guide explains how to host your Khedut Hisab database and API on a cPanel-based web hosting.

## Prerequisites
1. A cPanel web hosting account.
2. A MySQL database created via cPanel.
3. Database Username and Password.

## Step 1: Database Setup
1. Log in to your **cPanel**.
2. Go to **phpMyAdmin**.
3. Select your database from the left sidebar.
4. Click on the **Import** tab.
5. Choose the `schema.sql` file provided in this folder.
6. Click **Go** to create the tables.

## Step 2: API Setup
1. Open `api.php` in a text editor.
2. Update the following lines with your actual database details:
   ```php
   $db_name = "YOUR_DB_NAME";
   $username = "YOUR_DB_USER";
   $password = "YOUR_DB_PASSWORD";
   ```
3. Use cPanel **File Manager** to upload `api.php` to your `public_html` folder (or a subfolder like `public_html/kheduthisab/`).
4. Note down the URL of the uploaded file (e.g., `https://yourdomain.com/kheduthisab/api.php`).

## Step 3: Flutter App Configuration
1. In the Flutter app, open `lib/services/api_service.dart`.
2. Update the `baseUrl` with your noted URL:
   ```dart
   static const String baseUrl = 'https://yourdomain.com/kheduthisab/api.php';
   ```

## Security Note
For production use, consider adding an `API_KEY` check in `api.php` to prevent unauthorized access to your data.

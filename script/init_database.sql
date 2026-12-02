/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'pharmacy_dwh' after checking if it already exists. 
    If the database exists, it is dropped and recreated. Additionally, the script sets up three schemas 
    within the database: 'bronze', 'silver', and 'gold'.
	
WARNING:
    Running this script will drop the entire 'pharmacy_dwh' database if it exists. 
    All data in the database will be permanently deleted. Proceed with caution 
    and ensure you have proper backups before running this script.
*/

USE master;
GO

-- Drop and recreate the 'pharmacy_dwh' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'pharmacy_dwh')
BEGIN
    ALTER DATABASE pharmacy_dwh SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE pharmacy_dwh;
END;
GO

-- Create the 'pharmacy_dwh' database
CREATE DATABASE pharmacy_dwh;
GO

USE pharmacy_dwh;
GO

-- Create Schemas
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO

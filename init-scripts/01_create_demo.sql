-- -----------------------------------------------------
-- Schema directus_demo
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `directus_demo` DEFAULT CHARACTER SET utf8mb4;

-- Create the user for Directus
CREATE USER IF NOT EXISTS 'directus'@'%' IDENTIFIED BY 'directus_pass';
GRANT ALL PRIVILEGES ON `directus_demo`.* TO 'directus'@'%';
FLUSH PRIVILEGES;

USE `directus_demo`;

-- Disable foreign key checks to allow dropping tables in any order
SET FOREIGN_KEY_CHECKS = 0;

--
-- Table structure for table `authors`
-- This will be the "One" side of the 1-M relationship (one author writes many posts)
--

DROP TABLE IF EXISTS `authors`;
CREATE TABLE `authors` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) UNIQUE NOT NULL,
  `bio` TEXT NULL,
  `status` ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
  PRIMARY KEY (`id`)
) ENGINE = InnoDB;

--
-- Table structure for table `posts`
-- This will be the "Many" side of the 1-M relationship (many posts belong to one author)
-- It also demonstrates the M-1 relationship to the `authors` table.
--

DROP TABLE IF EXISTS `posts`;
CREATE TABLE `posts` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(255) NOT NULL,
  `content` LONGTEXT NULL,
  `published_on` DATETIME NULL,
  `author_id` INT UNSIGNED NULL, -- Foreign key linking to the `authors` table
  `status` ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_posts_authors`
    FOREIGN KEY (`author_id`)
    REFERENCES `authors` (`id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE = InnoDB;

-- -----------------------------------------------------
-- Data Insertion (Optional but helpful for testing)
-- -----------------------------------------------------

-- Insert dummy authors
INSERT INTO `authors` (`name`, `email`, `bio`, `status`) VALUES
('Alice Smith', 'alice@example.com', 'A seasoned tech writer with a focus on databases.', 'published'),
('Bob Johnson', 'bob@example.com', 'Enjoys open-source projects and headless CMS solutions.', 'published'),
('Charlie Brown', 'charlie@example.com', 'New writer, still finding his voice.', 'draft');

-- Insert dummy posts
INSERT INTO `posts` (`title`, `content`, `published_on`, `author_id`, `status`) VALUES
('Getting Started with Directus', 'This post explains the basics of Directus setup...', NOW(), 1, 'published'),
('Deep Dive into MySQL Relationships', 'A detailed look at 1-M and M-M database modeling...', NOW(), 1, 'published'),
('Why Headless CMS is the Future', 'Exploring the flexibility and power of modern content management.', NOW(), 2, 'published'),
('Draft Post Idea 1', 'Just a quick draft to show the status feature.', NULL, 3, 'draft'),
('Another Great Post', 'Content for a second published post by Alice.', NOW(), 1, 'published');

-- -----------------------------------------------------
-- Materialized Summary Table (Alternative to View)
-- -----------------------------------------------------

-- Drop the old view if it exists (cleanup)
DROP VIEW IF EXISTS `published_posts_view`;

-- Create a real table to hold the summary data
-- This ensures Directus can manage it easily with a proper Primary Key.
DROP TABLE IF EXISTS `published_posts_summary`;
CREATE TABLE `published_posts_summary` (
  `post_id` INT UNSIGNED NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `published_on` DATETIME NULL,
  `author_name` VARCHAR(255) NOT NULL,
  `author_email` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`post_id`)
) ENGINE = InnoDB DEFAULT CHARSET=utf8mb4;

-- Populate the table with current data
INSERT INTO `published_posts_summary`
SELECT
    p.id AS post_id,
    p.title,
    p.published_on,
    a.name AS author_name,
    a.email AS author_email
FROM
    `posts` p
JOIN
    `authors` a ON p.author_id = a.id
WHERE
    p.status = 'published';

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
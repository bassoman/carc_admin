-- -----------------------------------------------------
-- Schema directus_demo
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `directus_demo` DEFAULT CHARACTER SET utf8mb4;
USE `directus_demo`;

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
-- View Definition
-- -----------------------------------------------------

-- Create a view to show only published posts, including the author's name
-- This demonstrates a simple JOIN operation visible in Directus as a read-only collection.
-- 
DROP VIEW IF EXISTS `published_posts_view`;
CREATE VIEW `published_posts_view` AS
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
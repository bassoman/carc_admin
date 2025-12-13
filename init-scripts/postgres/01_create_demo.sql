-- Connect to the database defined in POSTGRES_DB (directus_demo)
-- The entrypoint script executes this against the default DB.

-- Create the ENUM type if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'content_status') THEN
        CREATE TYPE content_status AS ENUM ('draft', 'published', 'archived');
    END IF;
END$$;

-- Table structure for table authors
CREATE TABLE IF NOT EXISTS authors (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  bio TEXT NULL,
  status content_status NOT NULL DEFAULT 'draft'
);

-- Table structure for table posts
CREATE TABLE IF NOT EXISTS posts (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  content TEXT NULL,
  published_on TIMESTAMP NULL,
  author_id INTEGER NULL,
  status content_status NOT NULL DEFAULT 'draft',
  CONSTRAINT fk_posts_authors
    FOREIGN KEY (author_id)
    REFERENCES authors (id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
);

-- Data Insertion
INSERT INTO authors (name, email, bio, status) VALUES
('Alice Smith', 'alice@example.com', 'A seasoned tech writer with a focus on databases.', 'published'),
('Bob Johnson', 'bob@example.com', 'Enjoys open-source projects and headless CMS solutions.', 'published'),
('Charlie Brown', 'charlie@example.com', 'New writer, still finding his voice.', 'draft');

INSERT INTO posts (title, content, published_on, author_id, status) VALUES
('Getting Started with Directus', 'This post explains the basics of Directus setup...', NOW(), 1, 'published'),
('Deep Dive into MySQL Relationships', 'A detailed look at 1-M and M-M database modeling...', NOW(), 1, 'published'),
('Why Headless CMS is the Future', 'Exploring the flexibility and power of modern content management.', NOW(), 2, 'published'),
('Draft Post Idea 1', 'Just a quick draft to show the status feature.', NULL, 3, 'draft'),
('Another Great Post', 'Content for a second published post by Alice.', NOW(), 1, 'published');

-- Materialized Summary Table (Real Table with Triggers)
-- Directus works best with real tables that have Primary Keys.
DROP VIEW IF EXISTS published_posts_summary;
DROP TABLE IF EXISTS published_posts_summary;

CREATE TABLE published_posts_summary (
  post_id INTEGER NOT NULL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  published_on TIMESTAMP NULL,
  author_name VARCHAR(255) NOT NULL,
  author_email VARCHAR(255) NOT NULL
);

-- Function to refresh the summary table
CREATE OR REPLACE FUNCTION refresh_published_posts_summary()
RETURNS TRIGGER AS $$
BEGIN
    -- We'll just truncate and re-populate for simplicity in this demo.
    -- For production with large data, you'd want targeted updates.
    DELETE FROM published_posts_summary;
    
    INSERT INTO published_posts_summary
    SELECT
        p.id AS post_id,
        p.title,
        p.published_on,
        a.name AS author_name,
        a.email AS author_email
    FROM
        posts p
    JOIN
        authors a ON p.author_id = a.id
    WHERE
        p.status = 'published';
        
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Triggers to keep summary up to date
CREATE TRIGGER refresh_summary_on_post_change
AFTER INSERT OR UPDATE OR DELETE ON posts
FOR EACH STATEMENT
EXECUTE FUNCTION refresh_published_posts_summary();

CREATE TRIGGER refresh_summary_on_author_change
AFTER INSERT OR UPDATE OR DELETE ON authors
FOR EACH STATEMENT
EXECUTE FUNCTION refresh_published_posts_summary();

-- Initial Population
INSERT INTO published_posts_summary
SELECT
    p.id AS post_id,
    p.title,
    p.published_on,
    a.name AS author_name,
    a.email AS author_email
FROM
    posts p
JOIN
    authors a ON p.author_id = a.id
WHERE
    p.status = 'published';

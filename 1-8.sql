DROP DATABASE IF EXISTS social_network_pro;
CREATE DATABASE social_network_pro
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE social_network_pro;

CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  gender ENUM('Nam','Nữ') NOT NULL DEFAULT 'Nam',
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(100) NOT NULL,
  birthdate DATE,
  hometown VARCHAR(100),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE posts (
  post_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE comments (
  comment_id INT AUTO_INCREMENT PRIMARY KEY,
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE likes (
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id),
  FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE friends (
  user_id INT NOT NULL,
  friend_id INT NOT NULL,
  status ENUM('pending','accepted','blocked') DEFAULT 'pending',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, friend_id),
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (friend_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE messages (
  message_id INT AUTO_INCREMENT PRIMARY KEY,
  sender_id INT NOT NULL,
  receiver_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (sender_id) REFERENCES users(user_id),
  FOREIGN KEY (receiver_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE notifications (
  notification_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type VARCHAR(50),
  content VARCHAR(255),
  is_read BOOLEAN DEFAULT FALSE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE INDEX idx_posts_user_created ON posts(user_id, created_at);
CREATE INDEX idx_messages_created ON messages(created_at);

CREATE OR REPLACE VIEW view_users_nguyen AS
SELECT user_id, username, full_name, email, created_at
FROM users
WHERE full_name LIKE 'Nguyễn%';

CREATE OR REPLACE VIEW view_user_post_count AS
SELECT u.user_id, COUNT(p.post_id) AS total_posts
FROM users u
LEFT JOIN posts p ON p.user_id = u.user_id
GROUP BY u.user_id;

CREATE OR REPLACE VIEW view_user_summary AS
SELECT u.user_id, u.username, COUNT(p.post_id) AS total_posts
FROM users u
LEFT JOIN posts p ON p.user_id = u.user_id
GROUP BY u.user_id, u.username;

CREATE OR REPLACE VIEW view_user_activity_status AS
SELECT
  u.user_id,
  u.username,
  u.gender,
  u.created_at,
  CASE
    WHEN EXISTS (SELECT 1 FROM posts p WHERE p.user_id = u.user_id)
      OR EXISTS (SELECT 1 FROM comments c WHERE c.user_id = u.user_id)
    THEN 'Active'
    ELSE 'Inactive'
  END AS status
FROM users u;

CREATE OR REPLACE VIEW view_popular_posts AS
SELECT
  p.post_id,
  u.username,
  p.content,
  COUNT(DISTINCT l.user_id) AS like_count,
  COUNT(DISTINCT c.comment_id) AS comment_count
FROM posts p
JOIN users u ON u.user_id = p.user_id
LEFT JOIN likes l ON l.post_id = p.post_id
LEFT JOIN comments c ON c.post_id = p.post_id
GROUP BY p.post_id, u.username, p.content;

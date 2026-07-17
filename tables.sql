CREATE DATABASE IF NOT EXISTS cfc_helpDesk; 
USE cfc_helpDesk;

CREATE TABLE IF NOT EXISTS users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(100)  NOT NULL,
    email         VARCHAR(150)  NOT NULL UNIQUE,
    password_hash TEXT          NOT NULL,
    department    VARCHAR(100),
    role          VARCHAR(20)   NOT NULL DEFAULT 'staff',
    is_active     BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categories (
    id    INT AUTO_INCREMENT PRIMARY KEY,
    name  VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS tickets (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    title        VARCHAR(255) NOT NULL,
    description  TEXT         NOT NULL,
    status       VARCHAR(20)  NOT NULL DEFAULT 'open',
    priority     VARCHAR(20)  NOT NULL DEFAULT 'medium',
    category_id  INT,
    submitter_id INT          NOT NULL,
    assignee_id  INT,
    resolved_at  DATETIME,
    created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id)  REFERENCES categories(id) ON DELETE SET NULL,
    FOREIGN KEY (submitter_id) REFERENCES users(id)      ON DELETE CASCADE,
    FOREIGN KEY (assignee_id)  REFERENCES users(id)      ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS comments (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    ticket_id   INT     NOT NULL,
    author_id   INT     NOT NULL,
    body        TEXT    NOT NULL,
    is_internal BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ticket_id) REFERENCES tickets(id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES users(id)   ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS attachments (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    ticket_id   INT          NOT NULL,
    uploaded_by INT          NOT NULL,
    file_name   VARCHAR(255) NOT NULL,
    file_url    TEXT         NOT NULL,
    file_size   INT,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ticket_id)   REFERENCES tickets(id) ON DELETE CASCADE,
    FOREIGN KEY (uploaded_by) REFERENCES users(id)   ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS ticket_history (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    ticket_id   INT         NOT NULL,
    changed_by  INT         NOT NULL,
    field_name  VARCHAR(50) NOT NULL,
    old_value   TEXT,
    new_value   TEXT,
    changed_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ticket_id)  REFERENCES tickets(id) ON DELETE CASCADE,
    FOREIGN KEY (changed_by) REFERENCES users(id)   ON DELETE CASCADE
);

CREATE INDEX idx_tickets_status    ON tickets(status);
CREATE INDEX idx_tickets_submitter ON tickets(submitter_id);
CREATE INDEX idx_tickets_assignee  ON tickets(assignee_id);
CREATE INDEX idx_comments_ticket   ON comments(ticket_id);
CREATE INDEX idx_history_ticket    ON ticket_history(ticket_id);

INSERT IGNORE INTO categories (name) VALUES
    ('Hardware'),
    ('Software'),
    ('Network / Connectivity'),
    ('Access & Permissions'),
    ('Email & Calendar'),
    ('Printer / Peripherals'),
    ('Other');
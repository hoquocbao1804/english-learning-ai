CREATE TABLE IF NOT EXISTS document_chunks (
    id BIGINT NOT NULL AUTO_INCREMENT,
    user_document_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    chunk_index INT NOT NULL,
    page_number INT NULL,
    content LONGTEXT NOT NULL,
    embedding LONGTEXT NOT NULL,
    embedding_model VARCHAR(100) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_document_chunks_user_doc (user_id, user_document_id, chunk_index),
    CONSTRAINT fk_document_chunks_user_document FOREIGN KEY (user_document_id) REFERENCES user_documents(id) ON DELETE CASCADE,
    CONSTRAINT fk_document_chunks_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- =============================================================================
-- Project 7: Database Schema (PostgreSQL DDL)
-- Kuvaka Business Hub | Master Project Portfolio
-- Created by Fadzai
-- =============================================================================

-- Enable UUID extension if supported
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- -----------------------------------------------------------------------------
-- 1. Table: users
-- Description: Stores platform users including merchants, clients, and administrators.
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    phone_number VARCHAR(30),
    role VARCHAR(20) DEFAULT 'USER' CHECK (role IN ('USER', 'MERCHANT', 'ADMIN')),
    credit_score INTEGER DEFAULT 600,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE users IS 'Registered platform users, authentication credentials, and roles.';
COMMENT ON COLUMN users.email IS 'Unique user email address for login.';
COMMENT ON COLUMN users.password_hash IS 'Bcrypt salted password hash.';

-- -----------------------------------------------------------------------------
-- 2. Table: categories
-- Description: Classifications for merchant posts, marketplace items, and services.
-- -----------------------------------------------------------------------------
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) UNIQUE NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE categories IS 'Categories for tagging and filtering marketplace items and posts.';

-- -----------------------------------------------------------------------------
-- 3. Table: posts
-- Description: Merchant listings, product offerings, announcements, and order requests.
-- Relationship: Many-to-One with users (One user has Many posts).
-- -----------------------------------------------------------------------------
CREATE TABLE posts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    price DECIMAL(12, 2) DEFAULT 0.00,
    status VARCHAR(30) DEFAULT 'PUBLISHED' CHECK (status IN ('DRAFT', 'PUBLISHED', 'ARCHIVED')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE posts IS 'Merchant product listings, updates, and community posts.';
COMMENT ON COLUMN posts.user_id IS 'Foreign key reference to author in users table.';

-- -----------------------------------------------------------------------------
-- 4. Table: post_categories (Junction Table)
-- Description: Implements Many-to-Many relationship between posts and categories.
-- -----------------------------------------------------------------------------
CREATE TABLE post_categories (
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (post_id, category_id)
);

COMMENT ON TABLE post_categories IS 'Junction table creating Many-to-Many mapping between Posts and Categories.';

-- -----------------------------------------------------------------------------
-- 5. Table: conversations
-- Description: AI Chat and customer support threads.
-- Relationship: Many-to-One with users (One user has Many conversations).
-- -----------------------------------------------------------------------------
CREATE TABLE conversations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) DEFAULT 'New Conversation',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE conversations IS 'Chat sessions between users and the AI assistant.';

-- -----------------------------------------------------------------------------
-- 6. Table: messages
-- Description: Individual chat turns inside a conversation thread.
-- Relationship: Many-to-One with conversations.
-- -----------------------------------------------------------------------------
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL CHECK (role IN ('system', 'user', 'assistant')),
    content TEXT NOT NULL,
    tokens_used INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE messages IS 'Sequential messages in an AI conversation thread.';

-- -----------------------------------------------------------------------------
-- Indexes for query optimization
-- -----------------------------------------------------------------------------
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_posts_created_at ON posts(created_at DESC);
CREATE INDEX idx_conversations_user_id ON conversations(user_id);
CREATE INDEX idx_messages_conversation_id ON messages(conversation_id);

-- 001_init.sql
-- Initialize database schema for DeFiVault

CREATE TABLE IF NOT EXISTS vaults (
    id TEXT PRIMARY KEY,
    chain_id INTEGER NOT NULL,
    address TEXT NOT NULL,
    name TEXT NOT NULL,
    symbol TEXT NOT NULL,
    strategy_address TEXT NOT NULL,
    want_token TEXT NOT NULL,
    tvl TEXT NOT NULL DEFAULT '0', -- Stored as string to handle uint256
    apy REAL NOT NULL DEFAULT 0.0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS user_positions (
    id TEXT PRIMARY KEY,
    user_address TEXT NOT NULL,
    vault_id TEXT NOT NULL,
    shares TEXT NOT NULL DEFAULT '0',
    deposited_amount TEXT NOT NULL DEFAULT '0',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(vault_id) REFERENCES vaults(id)
);

CREATE INDEX idx_vaults_chain ON vaults(chain_id);
CREATE INDEX idx_positions_user ON user_positions(user_address);
CREATE INDEX idx_positions_vault ON user_positions(vault_id);

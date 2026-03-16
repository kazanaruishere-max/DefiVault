use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;

#[derive(Debug, Serialize, Deserialize, FromRow)]
pub struct Vault {
    pub id: String,
    pub chain_id: i64,
    pub address: String,
    pub name: String,
    pub symbol: String,
    pub strategy_address: String,
    pub want_token: String,
    pub tvl: String,
    pub apy: f64,
    pub created_at: Option<DateTime<Utc>>,
    pub updated_at: Option<DateTime<Utc>>,
}

impl Vault {
    pub async fn get_all(pool: &sqlx::SqlitePool) -> Result<Vec<Vault>, sqlx::Error> {
        let vaults = sqlx::query_as::<_, Vault>(
            r#"
            SELECT 
                id, chain_id, address, name, symbol, strategy_address, 
                want_token, tvl, apy, created_at, updated_at
            FROM vaults
            "#
        )
        .fetch_all(pool)
        .await?;

        Ok(vaults)
    }

    pub async fn get_by_id(pool: &sqlx::SqlitePool, vault_id: &str) -> Result<Vault, sqlx::Error> {
        let vault = sqlx::query_as::<_, Vault>(
            r#"
            SELECT 
                id, chain_id, address, name, symbol, strategy_address, 
                want_token, tvl, apy, created_at, updated_at
            FROM vaults
            WHERE id = ?
            "#
        )
        .bind(vault_id)
        .fetch_one(pool)
        .await?;

        Ok(vault)
    }
}

use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::FromRow;

#[derive(Debug, Serialize, Deserialize, FromRow)]
pub struct UserPosition {
    pub id: String,
    pub user_address: String,
    pub vault_id: String,
    pub shares: String,
    pub deposited_amount: String,
    pub created_at: Option<DateTime<Utc>>,
    pub updated_at: Option<DateTime<Utc>>,
}

// Data Transfer Object for creating/updating a position
#[derive(Debug, Deserialize)]
pub struct PositionDto {
    pub shares: String,
    pub deposited_amount: String,
}

impl UserPosition {
    pub async fn get_by_user(
        pool: &sqlx::SqlitePool,
        user_address: &str,
    ) -> Result<Vec<UserPosition>, sqlx::Error> {
        let positions = sqlx::query_as::<_, UserPosition>(
            r#"
            SELECT 
                id, user_address, vault_id, shares, deposited_amount, 
                created_at, updated_at
            FROM user_positions
            WHERE user_address = ?
            "#
        )
        .bind(user_address)
        .fetch_all(pool)
        .await?;

        Ok(positions)
    }

    pub async fn get_by_user_and_vault(
        pool: &sqlx::SqlitePool,
        user_address: &str,
        vault_id: &str,
    ) -> Result<Option<UserPosition>, sqlx::Error> {
        let position = sqlx::query_as::<_, UserPosition>(
            r#"
            SELECT 
                id, user_address, vault_id, shares, deposited_amount, 
                created_at, updated_at
            FROM user_positions
            WHERE user_address = ? AND vault_id = ?
            "#
        )
        .bind(user_address)
        .bind(vault_id)
        .fetch_optional(pool)
        .await?;

        Ok(position)
    }
}

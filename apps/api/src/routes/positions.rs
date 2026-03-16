use actix_web::{get, web, HttpResponse};
use sqlx::SqlitePool;
use serde_json::json;

use crate::errors::ApiError;
use crate::models::position::UserPosition;

#[get("/positions/{address}")]
async fn get_user_positions(
    pool: web::Data<SqlitePool>,
    path: web::Path<String>,
) -> Result<HttpResponse, ApiError> {
    let user_address = path.into_inner();
    let positions = UserPosition::get_by_user(&pool, &user_address).await?;
    Ok(HttpResponse::Ok().json(positions))
}

#[get("/positions/{address}/{vault_id}")]
async fn get_user_vault_position(
    pool: web::Data<SqlitePool>,
    path: web::Path<(String, String)>,
) -> Result<HttpResponse, ApiError> {
    let (user_address, vault_id) = path.into_inner();
    let position = UserPosition::get_by_user_and_vault(&pool, &user_address, &vault_id).await?;
    
    match position {
        Some(pos) => Ok(HttpResponse::Ok().json(pos)),
        None => Ok(HttpResponse::Ok().json(json!({
            "shares": "0",
            "deposited_amount": "0",
            "exists": false
        })))
    }
}

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.service(get_user_positions)
       .service(get_user_vault_position);
}

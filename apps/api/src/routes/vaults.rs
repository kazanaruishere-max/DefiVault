use actix_web::{get, web, HttpResponse};
use sqlx::SqlitePool;

use crate::errors::ApiError;
use crate::models::vault::Vault;

#[get("/vaults")]
async fn list_vaults(pool: web::Data<SqlitePool>) -> Result<HttpResponse, ApiError> {
    let vaults = Vault::get_all(&pool).await?;
    Ok(HttpResponse::Ok().json(vaults))
}

#[get("/vaults/{id}")]
async fn get_vault(
    pool: web::Data<SqlitePool>,
    path: web::Path<String>,
) -> Result<HttpResponse, ApiError> {
    let vault_id = path.into_inner();
    let vault = Vault::get_by_id(&pool, &vault_id).await?;
    Ok(HttpResponse::Ok().json(vault))
}

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.service(list_vaults).service(get_vault);
}

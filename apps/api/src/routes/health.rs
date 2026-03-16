use actix_web::{get, web, HttpResponse};
use serde_json::json;

#[get("/health")]
async fn health_check() -> HttpResponse {
    HttpResponse::Ok().json(json!({
        "status": "ok",
        "service": "defivault-api",
        "timestamp": chrono::Utc::now().to_rfc3339()
    }))
}

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.service(health_check);
}

mod config;
mod errors;
mod models;
mod routes;

use actix_cors::Cors;
use actix_web::{middleware::Logger, web, App, HttpServer};
use dotenvy::dotenv;
use sqlx::sqlite::SqlitePoolOptions;
use std::io;

#[actix_web::main]
async fn main() -> io::Result<()> {
    // Load environment variables
    dotenv().ok();
    
    // Initialize logger
    env_logger::init_from_env(env_logger::Env::new().default_filter_or("info"));
    
    // Load config
    let cfg = config::Config::from_env();
    log::info!("Starting DeFiVault API on port {}", cfg.port);

    // Ensure database file exists for SQLite
    if cfg.database_url.starts_with("sqlite://") {
        let db_path = cfg.database_url.strip_prefix("sqlite://").unwrap();
        
        // We need to create the directory if it doesn't exist
        if let Some(parent) = std::path::Path::new(db_path).parent() {
            if !parent.exists() {
                std::fs::create_dir_all(parent)?;
                log::info!("Created database directory at {:?}", parent);
            }
        }
        
        // Create the file if it doesn't exist
        if !std::path::Path::new(db_path).exists() {
            std::fs::File::create(db_path)?;
            log::info!("Created SQLite database file at {}", db_path);
        }
    }

    // Connect to database
    log::info!("Connecting to database: {}", cfg.database_url);
    let pool = SqlitePoolOptions::new()
        .max_connections(5)
        .connect(&cfg.database_url)
        .await
        .expect("Failed to connect to SQLite database");

    // Run migrations automatically on startup
    log::info!("Running database migrations...");
    sqlx::migrate!("../../packages/database/migrations")
        .run(&pool)
        .await
        .expect("Failed to run database migrations");
    log::info!("Migrations successful");

    // Start Actix-Web Server
    let state = web::Data::new(pool);
    
    HttpServer::new(move || {
        // Setup permissive CORS for local development
         let cors = Cors::default()
            .allow_any_origin()
            .allow_any_method()
            .allow_any_header()
            .max_age(3600);

        App::new()
            .wrap(Logger::default())
            .wrap(cors)
            .app_data(state.clone())
            // Register API routes
            .service(
                web::scope("/api/v1")
                    .configure(routes::health::configure)
                    .configure(routes::vaults::configure)
                    .configure(routes::positions::configure)
            )
    })
    .bind(("0.0.0.0", cfg.port))?
    .run()
    .await
}
